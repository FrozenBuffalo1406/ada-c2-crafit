import SwiftUI
import ARKit
import RealityKit
import CoreMotion
import Combine

struct ARViewContainer: View {
    @StateObject private var arVM = ARViewModel()
    @Binding var directionHint: String
    var onObjectFound: (() -> Void)?
    var onStepCountChanged: ((Int) -> Void)?
    
    var body: some View {
        ARViewRepresentableWrapper(
            arVM: arVM,
            directionHint: $directionHint,
            onObjectFound: {
                arVM.markObjectFound(arVM.spawnedObjects.first { !$0.isFound }?.id ?? -1)
                onObjectFound?()
            },
            onStepCountChanged: { steps in
                arVM.steps = steps
                onStepCountChanged?(steps)
            }
        )
        .onChange(of: arVM.directionHint) { _, newValue in
            directionHint = newValue
        }
    }
}

struct ARViewRepresentableWrapper: UIViewRepresentable {
    @ObservedObject var arVM: ARViewModel
    @Binding var directionHint: String
    var onObjectFound: (() -> Void)?
    var onStepCountChanged: ((Int) -> Void)?
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        if ARWorldTrackingConfiguration.isSupported {
            let config = ARWorldTrackingConfiguration()
            config.planeDetection = [.horizontal]
            arView.session.run(config)
            
            arVM.spawnObjects(in: arView, count: 5)
        }
        
        arVM.startPedometer()
        
        context.coordinator.setup(arView: arView, arVM: arVM, directionHint: $directionHint, onObjectFound: onObjectFound)
        
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(arVM: arVM, onObjectFound: onObjectFound, directionHint: $directionHint)
    }
    
    class Coordinator: NSObject, ARSessionDelegate {
        var arVM: ARViewModel
        var onObjectFound: (() -> Void)?
        var directionHint: Binding<String>
        
        init(arVM: ARViewModel, onObjectFound: (() -> Void)?, directionHint: Binding<String>) {
            self.arVM = arVM
            self.onObjectFound = onObjectFound
            self.directionHint = directionHint
            super.init()
        }
        
        func setup(arView: ARView, arVM: ARViewModel, directionHint: Binding<String>, onObjectFound: (() -> Void)?) {
            arView.session.delegate = self
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
            let cameraTransform = frame.camera.transform
            let cameraPosition = SIMD3<Float>(cameraTransform.columns.3.x, cameraTransform.columns.3.y, cameraTransform.columns.3.z)
            
            DispatchQueue.main.async {
                self.arVM.updateDirectionHint(from: cameraPosition)
            }
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = gesture.view as? ARView else { return }
            
            let location = gesture.location(in: arView)
            
            if let hitEntity = arView.entity(at: location) {
                if let modelEntity = hitEntity as? ModelEntity {
                    let entityName = modelEntity.name
                    if let objectId = self.arVM.findObjectIdByEntityName(entityName),
                       let arObject = self.arVM.spawnedObjects.first(where: { $0.id == objectId && !$0.isFound }) {
                        
                        let cameraTransform = arView.session.currentFrame?.camera.transform
                        let cameraPosition = SIMD3<Float>(
                            cameraTransform?.columns.3.x ?? 0,
                            cameraTransform?.columns.3.y ?? 0,
                            cameraTransform?.columns.3.z ?? 0
                        )
                        
                        let distance = simd_distance(cameraPosition, arObject.position)
                        
                        if distance >= 1.0 {
                            DispatchQueue.main.async {
                                self.arVM.markObjectFound(objectId)
                                self.onObjectFound?()
                            }
                        }
                    }
                }
            }
        }
    }
}

#if DEBUG
struct ARViewContainer_Previews: PreviewProvider {
    static var previews: some View {
        ARViewContainer(
            directionHint: .constant("Look around..."),
            onObjectFound: { print("Found!") },
            onStepCountChanged: { _ in }
        )
    }
}
#endif
