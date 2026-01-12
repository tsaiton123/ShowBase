import SwiftUI
import RealityKit

struct GridEditorView: View {
    @StateObject private var viewModel = GridEditorViewModel()
    @State private var arView: ARView?
    
    var body: some View {
        ZStack {
            GridARViewContainer(arView: $arView, viewModel: viewModel)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Toolbar
                HStack {
                    Button(action: {
                        viewModel.addLight(type: "Point")
                        addLightToScene()
                    }) {
                        Label("Add Point Light", systemImage: "lightbulb.fill")
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
        }
    }
    
    private func addLightToScene() {
        guard let arView = arView, let lastLight = viewModel.lights.last else { return }
        
        let lightAnchor = AnchorEntity(world: lastLight.position)
        
        let pointLight = PointLight()
        pointLight.light.intensity = 1000
        pointLight.light.color = .white
        pointLight.light.attenuationRadius = 10.0
        
        // Add a visual representation for the light
        let bulbMesh = MeshResource.generateSphere(radius: 0.1)
        let bulbMat = UnlitMaterial(color: .yellow)
        let bulbEntity = ModelEntity(mesh: bulbMesh, materials: [bulbMat])
        
        bulbEntity.components.set(pointLight)
        lightAnchor.addChild(bulbEntity)
        
        arView.scene.anchors.append(lightAnchor)
    }
}

struct GridARViewContainer: UIViewRepresentable {
    @Binding var arView: ARView?
    @ObservedObject var viewModel: GridEditorViewModel
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        // Configure for non-AR 3D monitoring
        arView.cameraMode = .nonAR
        arView.environment.background = .color(.black)
        
        #if targetEnvironment(simulator)
        arView.renderOptions = [.disableHDR, .disableMotionBlur, .disableCameraGrain, .disableDepthOfField, .disableFaceOcclusions, .disablePersonOcclusion, .disableGroundingShadows]
        #endif
        
        // Add Grid
        let gridAnchor = AnchorEntity(world: .zero)
        gridAnchor.addChild(GridScenario.createGrid())
        arView.scene.anchors.append(gridAnchor)
        
        // Setup initial camera
        let cameraAnchor = AnchorEntity(world: .zero)
        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 60
        
        let cameraEntity = Entity()
        cameraEntity.components.set(camera)
        cameraEntity.position = SIMD3<Float>(0, 5, 10)
        cameraEntity.look(at: .zero, from: cameraEntity.position, relativeTo: nil)
        
        cameraAnchor.addChild(cameraEntity)
        arView.scene.anchors.append(cameraAnchor)
        
        DispatchQueue.main.async {
            self.arView = arView
        }
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
}
