import SwiftUI
import ARKit
import SceneKit
import CoreMotion
import simd

struct ARViewContainer: View {
    @Binding var directionHint: String
    var onObjectFound: (() -> Void)?
    var onStepCountChanged: ((Int) -> Void)?
    var onMilestone: ((String) -> Void)?
    var hasLiDAR: Bool = false
    
    var body: some View {
        ARViewRepresentable(
            directionHint: $directionHint,
            onObjectFound: onObjectFound,
            onStepCountChanged: onStepCountChanged,
            onMilestone: onMilestone,
            hasLiDAR: hasLiDAR
        )
    }
}

struct ARViewRepresentable: UIViewRepresentable {
    @Binding var directionHint: String
    var onObjectFound: (() -> Void)?
    var onStepCountChanged: ((Int) -> Void)?
    var onMilestone: ((String) -> Void)?
    var hasLiDAR: Bool = false
    
    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView(frame: .zero)
        arView.delegate = context.coordinator
        arView.session.delegate = context.coordinator
        
        if ARWorldTrackingConfiguration.isSupported {
            let config = ARWorldTrackingConfiguration()
            config.planeDetection = [.horizontal]
            arView.session.run(config)
        }
        
        context.coordinator.setup(arView: arView, onObjectFound: onObjectFound, onStepCountChanged: onStepCountChanged, onMilestone: onMilestone)
        
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tapGesture)
        
        return arView
    }
    
    func updateUIView(_ uiView: ARSCNView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(directionHint: $directionHint, onObjectFound: onObjectFound, onStepCountChanged: onStepCountChanged, onMilestone: onMilestone, hasLiDAR: hasLiDAR)
    }
    
class Coordinator: NSObject, ARSCNViewDelegate, ARSessionDelegate {
        var directionHint: Binding<String>
        var onObjectFound: (() -> Void)?
        var onStepCountChanged: ((Int) -> Void)?
        var onMilestone: ((String) -> Void)?
        var hasLiDAR: Bool = false
        
        private weak var sceneView: ARSCNView?
        private var objectNodes: [String: SCNNode] = [:]
        private var objectPositions: [String: simd_float3] = [:]
        private var pedometer: CMPedometer?
        private var stepCount: Int = 0
        private var objectsSpawned = false
        private var lastDirectionUpdate: TimeInterval = 0
        private var totalFound: Int = 0
        private var currentObjectIndex: Int = 0
        private var cameraEulerAngle: Float = 0
        private let milestoneGoal: Int = 10
        private var milestonesShown: Set<Int> = []
        
        init(directionHint: Binding<String>, onObjectFound: (() -> Void)?, onStepCountChanged: ((Int) -> Void)?, onMilestone: ((String) -> Void)?, hasLiDAR: Bool = false) {
            self.directionHint = directionHint
            self.onObjectFound = onObjectFound
            self.onStepCountChanged = onStepCountChanged
            self.onMilestone = onMilestone
            self.hasLiDAR = hasLiDAR
            super.init()
        }
        
        func setup(arView: ARSCNView, onObjectFound: (() -> Void)?, onStepCountChanged: ((Int) -> Void)?, onMilestone: ((String) -> Void)?) {
            self.sceneView = arView
            startPedometer()
        }
        
        private func spawnInitialObjects() {
            guard let arView = sceneView, !objectsSpawned else { return }
            objectsSpawned = true
            
            guard let currentFrame = arView.session.currentFrame else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.spawnInitialObjects()
                }
                return
            }
            
            let cameraPos = simd_float3(
                currentFrame.camera.transform.columns.3.x,
                currentFrame.camera.transform.columns.3.y,
                currentFrame.camera.transform.columns.3.z
            )
            
            spawnSingleObject(at: cameraPos, index: currentObjectIndex, in: arView)
            
            updateDirectionHint(from: cameraPos)
        }
        
        private func spawnSingleObject(at cameraPos: simd_float3, index: Int, in arView: ARSCNView) {
            let angle = Float.random(in: 0...(2 * .pi))
            let distance = Float.random(in: 1.0...3.0)
            
            let x = cos(angle) * distance
            let z = sin(angle) * distance
            let y: Float = 0
            
            let position = SCNVector3(x, y, z)
            
            let targetPos = simd_float3(Float(position.x), Float(position.y), Float(position.z))
            
            let geometry: SCNGeometry
            switch index % 4 {
            case 0: geometry = SCNBox(width: 0.08, height: 0.08, length: 0.08, chamferRadius: 0.005)
            case 1: geometry = SCNSphere(radius: 0.05)
            case 2: geometry = SCNCylinder(radius: 0.04, height: 0.1)
            default: geometry = SCNBox(width: 0.08, height: 0.08, length: 0.08, chamferRadius: 0.005)
            }
            
            let material = SCNMaterial()
            material.diffuse.contents = UIColor.systemOrange
            material.lightingModel = .constant
            geometry.materials = [material]
            
            let node = SCNNode(geometry: geometry)
            node.position = position
            node.name = "object_\(index)"
            
            arView.scene.rootNode.addChildNode(node)
            
            let id = "object_\(index)"
            objectNodes[id] = node
            objectPositions[id] = targetPos
        }
        
        private func startPedometer() {
            guard CMPedometer.isStepCountingAvailable() else { return }
            
            pedometer = CMPedometer()
            pedometer?.startUpdates(from: Date()) { [weak self] data, error in
                guard let self = self, let data = data, error == nil else { return }
                
                let steps = data.numberOfSteps.intValue
                if steps != self.stepCount {
                    self.stepCount = steps
                    DispatchQueue.main.async {
                        self.onStepCountChanged?(steps)
                    }
                }
            }
        }
        
        private func stopServices() {
            pedometer?.stopUpdates()
            pedometer = nil
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
            guard sceneView != nil else { return }
            
            let currentTime = CACurrentMediaTime()
            guard currentTime - lastDirectionUpdate > 0.2 else { return }
            lastDirectionUpdate = currentTime
            
            let cameraTransform = frame.camera.transform
            let cameraPosition = simd_float3(
                cameraTransform.columns.3.x,
                cameraTransform.columns.3.y,
                cameraTransform.columns.3.z
            )
            
            cameraEulerAngle = atan2(cameraTransform.columns.2.x, cameraTransform.columns.2.z)
            
            if !objectsSpawned {
                DispatchQueue.main.async { [weak self] in
                    self?.spawnInitialObjects()
                }
                return
            }
            
            DispatchQueue.main.async { [weak self] in
                self?.updateDirectionHint(from: cameraPosition)
            }
        }
        
        private func updateDirectionHint(from cameraPosition: simd_float3) {
            guard let (_, pos) = objectPositions.first(where: { objectNodes[$0.key]?.parent != nil }) else {
                directionHint.wrappedValue = "Look around..."
                return
            }
            
            let distance = simd_distance(pos, cameraPosition)
            
            if distance < 1.0 {
                directionHint.wrappedValue = "Too close! Step back"
                return
            }
            
            if distance < 1.5 {
                directionHint.wrappedValue = "Tap now!"
                return
            }
            
            let direction = pos - cameraPosition
            let angleToObject = atan2(direction.x, direction.z)
            
            var relativeAngle = (angleToObject - cameraEulerAngle) * 180 / .pi
            while relativeAngle > 180 { relativeAngle -= 360 }
            while relativeAngle < -180 { relativeAngle += 360 }
            
            let distanceCategory: String
            if distance < 2.0 {
                distanceCategory = "near"
            } else if distance < 2.5 {
                distanceCategory = "medium"
            } else {
                distanceCategory = "far"
            }
            
            let directionText: String
            if abs(relativeAngle) < 20 {
                directionText = "ahead"
            } else if abs(relativeAngle) < 50 {
                directionText = relativeAngle > 0 ? "right" : "left"
            } else if abs(relativeAngle) < 90 {
                directionText = relativeAngle > 0 ? "far right" : "far left"
            } else if relativeAngle > 0 {
                directionText = "behind right"
            } else {
                directionText = "behind left"
            }
            
            directionHint.wrappedValue = "\(distanceCategory) \(directionText)"
        }
        
        private func checkMilestones() {
            let halfGoal = milestoneGoal / 2
            let threeQuartersGoal = Int(Double(milestoneGoal) * 0.75)
            
            if totalFound == halfGoal && !milestonesShown.contains(halfGoal) {
                milestonesShown.insert(halfGoal)
                onMilestone?("Halfway there! 🎉")
            } else if totalFound == threeQuartersGoal && !milestonesShown.contains(threeQuartersGoal) {
                milestonesShown.insert(threeQuartersGoal)
                onMilestone?("Almost done! 🚀")
            } else if totalFound == milestoneGoal && !milestonesShown.contains(milestoneGoal) {
                milestonesShown.insert(milestoneGoal)
                onMilestone?("Goal reached! 🏆")
            }
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = gesture.view as? ARSCNView else { return }
            
            let location = gesture.location(in: arView)
            let hitResults = arView.hitTest(location, options: nil)
            
            guard let hit = hitResults.first,
                  let nodeName = hit.node.name,
                  let node = objectNodes[nodeName],
                  node.parent != nil else { return }
            
            guard let currentFrame = arView.session.currentFrame else { return }
            
            let cameraPosition = simd_float3(
                currentFrame.camera.transform.columns.3.x,
                currentFrame.camera.transform.columns.3.y,
                currentFrame.camera.transform.columns.3.z
            )
            
            guard let objectPos = objectPositions[nodeName] else { return }
            
            let distance = simd_distance(cameraPosition, objectPos)
            let maxTapDistance: Float = 1.5
            
            if distance < maxTapDistance {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                
                node.removeFromParentNode()
                totalFound += 1
                onObjectFound?()
                
                checkMilestones()
                
                currentObjectIndex += 1
                
                if totalFound >= milestoneGoal {
                    resetGame()
                } else {
                    respawnObject(in: arView)
                }
            } else {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.error)
            }
        }
        
        private func respawnObject(in arView: ARSCNView) {
            guard let currentFrame = arView.session.currentFrame else { return }
            
            let cameraPos = simd_float3(
                currentFrame.camera.transform.columns.3.x,
                currentFrame.camera.transform.columns.3.y,
                currentFrame.camera.transform.columns.3.z
            )
            
            let angle = Float.random(in: 0...(2 * .pi))
            let distance = Float.random(in: 1.0...3.0)
            
            let x = cos(angle) * distance
            let z = sin(angle) * distance
            let y: Float = 0
            
            let position = SCNVector3(x, y, z)
            
            let targetPos = simd_float3(Float(position.x), Float(position.y), Float(position.z))
            
            let geometry: SCNGeometry
            switch currentObjectIndex % 4 {
            case 0: geometry = SCNBox(width: 0.08, height: 0.08, length: 0.08, chamferRadius: 0.005)
            case 1: geometry = SCNSphere(radius: 0.05)
            case 2: geometry = SCNCylinder(radius: 0.04, height: 0.1)
            default: geometry = SCNBox(width: 0.08, height: 0.08, length: 0.08, chamferRadius: 0.005)
            }
            
            let material = SCNMaterial()
            material.diffuse.contents = UIColor.systemOrange
            material.lightingModel = .constant
            geometry.materials = [material]
            
            let newNode = SCNNode(geometry: geometry)
            newNode.position = position
            newNode.name = "object_\(currentObjectIndex)"
            
            arView.scene.rootNode.addChildNode(newNode)
            objectNodes["object_\(currentObjectIndex)"] = newNode
            objectPositions["object_\(currentObjectIndex)"] = targetPos
            
            updateDirectionHint(from: cameraPos)
        }
        
        private func resetGame() {
            stopServices()
            
            objectNodes.removeAll()
            objectPositions.removeAll()
            currentObjectIndex = 0
            totalFound = 0
            milestonesShown.removeAll()
            objectsSpawned = false
            stepCount = 0
            
            if let arView = sceneView {
                for node in arView.scene.rootNode.childNodes {
                    node.removeFromParentNode()
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.startPedometer()
                self?.spawnInitialObjects()
            }
        }
        
        deinit {
            stopServices()
        }
    }
}
