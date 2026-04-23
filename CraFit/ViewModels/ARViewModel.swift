import SwiftUI
import RealityKit
import ARKit
import CoreMotion
import simd
import Combine

class ARViewModel: ObservableObject {
    @Published var steps: Int = 0
    @Published var objectsFound: Int = 0
    @Published var objectsGoal: Int = 10
    @Published var stepsGoal: Int = 500
    @Published var isRunning: Bool = false
    @Published var directionHint: String = "Look around..."
    
    private(set) var spawnedObjects: [ARObject] = []
    private var currentAnchorEntities: [AnchorEntity] = []
    private let pedometer = CMPedometer()
    private var stepCount: Int = 0
    
    var stepsProgress: Double {
        min(Double(steps) / Double(stepsGoal), 1.0)
    }
    
    var objectsProgress: Double {
        min(Double(objectsFound) / Double(objectsGoal), 1.0)
    }
    
    var isSucceeded: Bool {
        steps >= stepsGoal || objectsFound >= objectsGoal
    }
    
    init() {
        isRunning = true
    }
    
    func spawnObjects(in arView: ARView, count: Int = 5) {
        spawnedObjects.removeAll()
        
        var usedAngles: [Float] = []
        
        for i in 0..<count {
            var angle: Float
            repeat {
                angle = Float.random(in: 0...(2 * .pi))
            } while usedAngles.contains(where: { abs($0 - angle) < 0.5 })
            usedAngles.append(angle)
            
            let distance = Float.random(in: 1.0...3.0)
            
            let position = SIMD3<Float>(
                cos(angle) * distance,
                Float.random(in: -0.2...0.2),
                sin(angle) * distance
            )
            
            let arObject = ARObject(
                id: i,
                position: position,
                isFound: false
            )
            spawnedObjects.append(arObject)
            
            createEntity(at: position, in: arView, index: i)
        }
    }
    
    private func createEntity(at position: SIMD3<Float>, in arView: ARView, index: Int) {
        let mesh: MeshResource
        switch index % 4 {
        case 0: mesh = .generateBox(size: 0.1)
        case 1: mesh = .generateSphere(radius: 0.06)
        case 2: mesh = .generateCylinder(height: 0.12, radius: 0.05)
        default: mesh = .generateBox(width: 0.1, height: 0.1, depth: 0.1)
        }
        
        var material = SimpleMaterial()
        material.color = .init(tint: .orange)
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.position = position
        entity.name = "object_\(index)"
        
        let anchor = AnchorEntity(world: .zero)
        anchor.addChild(entity)
        
        arView.scene.addAnchor(anchor)
        currentAnchorEntities.append(anchor)
    }
    
    func findNearbyObject(from cameraPosition: SIMD3<Float>) -> ARObject? {
        for object in spawnedObjects where !object.isFound {
            let distanceToObject = simd_distance(object.position, cameraPosition)
            
            if distanceToObject < 0.2 {
                return object
            }
        }
        return nil
    }
    
    func getDirectionHint(toNearestObjectFrom cameraPosition: SIMD3<Float>) -> String {
        var nearestObject: ARObject?
        var nearestDistance: Float = .greatestFiniteMagnitude
        
        for object in spawnedObjects where !object.isFound {
            let distance = simd_distance(object.position, cameraPosition)
            if distance < nearestDistance {
                nearestDistance = distance
                nearestObject = object
            }
        }
        
        guard let target = nearestObject else {
            return "No objects"
        }
        
        let direction = target.position - cameraPosition
        
        let horizontalDistance = sqrt(direction.x * direction.x + direction.z * direction.z)
        
        if horizontalDistance < 0.3 {
            return "Very Close!"
        } else if horizontalDistance < 1.0 {
            return "Almost there!"
        } else if horizontalDistance < 2.0 {
            if abs(direction.x) > abs(direction.z) {
                return direction.x > 0 ? "Turn Right ->" : "Turn Left <-"
            } else {
                return direction.z > 0 ? "Turn Back" : "Walk Forward"
            }
        } else {
            if abs(direction.x) > abs(direction.z) {
                return direction.x > 0 ? "Far Right ->" : "Far Left <-"
            } else {
                return direction.z > 0 ? "Behind You" : "Keep Walking"
            }
        }
    }
    
    func distanceToNearestObject(from position: SIMD3<Float>) -> Float {
        var minDistance: Float = .greatestFiniteMagnitude
        
        for object in spawnedObjects where !object.isFound {
            let distance = simd_distance(object.position, position)
            if distance < minDistance {
                minDistance = distance
            }
        }
        
        return minDistance
    }
    
    func markObjectFound(_ objectId: Int) {
        if let index = spawnedObjects.firstIndex(where: { $0.id == objectId }) {
            spawnedObjects[index].isFound = true
            objectsFound += 1
            
            removeEntity(at: index)
        }
    }
    
    func findObjectIdByEntityName(_ name: String) -> Int? {
        let objectIndex = name.replacingOccurrences(of: "object_", with: "")
        return Int(objectIndex)
    }
    
    private func removeEntity(at index: Int) {
        guard index < currentAnchorEntities.count else { return }
        
        let anchor = currentAnchorEntities[index]
        anchor.removeFromParent()
        currentAnchorEntities.remove(at: index)
    }
    
    func startPedometer() {
        guard CMPedometer.isStepCountingAvailable() else { return }
        
        pedometer.startUpdates(from: Date()) { [weak self] data, error in
            guard let self = self,
                  let data = data,
                  error == nil else { return }
            
            let steps = data.numberOfSteps.intValue
            if steps != self.stepCount {
                self.stepCount = steps
                DispatchQueue.main.async {
                    self.steps = steps
                }
            }
        }
    }
    
    func reset() {
        steps = 0
        objectsFound = 0
        stepCount = 0
        spawnedObjects.removeAll()
        
        for anchor in currentAnchorEntities {
            anchor.removeFromParent()
        }
        currentAnchorEntities.removeAll()
    }
    
    func getUnfoundObjectsCount() -> Int {
        spawnedObjects.filter { !$0.isFound }.count
    }
    
    func updateDirectionHint(from cameraPosition: SIMD3<Float>) {
        directionHint = getDirectionHint(toNearestObjectFrom: cameraPosition)
    }
}

struct ARObject {
    let id: Int
    let position: SIMD3<Float>
    var isFound: Bool
}
