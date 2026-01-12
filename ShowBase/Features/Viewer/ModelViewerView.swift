import SwiftUI
import RealityKit

struct ModelViewerView: View {
    @ObservedObject var viewModel: ModelViewerViewModel
    @State private var cameraDistance: Float = 3.0
    @State private var cameraAngleX: Float = 0.0
    @State private var cameraAngleY: Float = 0.3
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // RealityKit View
                RealityKitContainerView(
                    config: viewModel.config,
                    modelURL: viewModel.modelURL,
                    isLoading: $viewModel.isLoading,
                    errorMessage: $viewModel.errorMessage
                )
                .gesture(dragGesture)
                .gesture(magnificationGesture)
                
                // Loading overlay
                if viewModel.isLoading {
                    Color.black.opacity(0.5)
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                }
                
                // Error overlay
                if let error = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        
                        Text(error)
                            .font(.body)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
        }
    }
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                let sensitivity: Float = 0.01
                cameraAngleX += Float(value.translation.width) * sensitivity
                cameraAngleY -= Float(value.translation.height) * sensitivity
                cameraAngleY = max(-Float.pi / 2 + 0.1, min(Float.pi / 2 - 0.1, cameraAngleY))
            }
    }
    
    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                let newDistance = cameraDistance / Float(value)
                cameraDistance = max(1.0, min(10.0, newDistance))
            }
    }
}

struct RealityKitContainerView: UIViewRepresentable {
    let config: SceneConfig
    let modelURL: URL?
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.cameraMode = .nonAR
        arView.environment.background = .color(.black)
        
        // Setup scene on main actor
        context.coordinator.setupScene(arView: arView, config: config, modelURL: modelURL)
        
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        context.coordinator.updateLighting(config: config)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, errorMessage: $errorMessage)
    }
    
    @MainActor
    class Coordinator {
        private var mainAnchor: AnchorEntity?
        private var modelEntity: Entity?
        private var groundEntity: ModelEntity?
        private var lightEntity: Entity?
        @Binding var isLoading: Bool
        @Binding var errorMessage: String?
        
        init(isLoading: Binding<Bool>, errorMessage: Binding<String?>) {
            _isLoading = isLoading
            _errorMessage = errorMessage
        }
        
        func setupScene(arView: ARView, config: SceneConfig, modelURL: URL?) {
            // Disable AR rendering features that might cause issues on Simulator
            #if targetEnvironment(simulator)
            arView.renderOptions = [.disableHDR, .disableMotionBlur, .disableCameraGrain, .disableDepthOfField, .disableFaceOcclusions, .disablePersonOcclusion, .disableGroundingShadows]
            #endif

            // Create anchor
            let anchor = AnchorEntity(world: .zero)
            mainAnchor = anchor
            arView.scene.anchors.append(anchor)
            
            // Load model if URL provided
            if let url = modelURL {
                loadModel(url: url, anchor: anchor)
            } else {
                DispatchQueue.main.async {
                    self.isLoading = false
                }
            }
            
            // Setup ground plane
            setupGround(anchor: anchor, config: config, modelURL: nil)
            
            // Setup lighting
            setupLighting(anchor: anchor, config: config)
            
            // Setup environment
            setupEnvironment(arView: arView, config: config)
        }
        
        func loadModel(url: URL, anchor: AnchorEntity) {
            // Load asynchronously to avoid blocking main thread and view update warnings
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                do {
                    let entity = try Entity.load(contentsOf: url)
                    
                    // Center and scale model
                    let bounds = entity.visualBounds(relativeTo: nil)
                    let size = bounds.extents
                    let maxDimension = max(size.x, max(size.y, size.z))
                    let scale = maxDimension > 0 ? 1.0 / maxDimension : 1.0
                    entity.scale = SIMD3<Float>(repeating: scale)
                    
                    // Center on origin
                    let center = bounds.center
                    entity.position = SIMD3<Float>(-center.x * scale, -bounds.min.y * scale, -center.z * scale)
                    
                    DispatchQueue.main.async {
                        anchor.addChild(entity)
                        self?.modelEntity = entity
                        self?.isLoading = false
                    }
                } catch {
                    DispatchQueue.main.async {
                        self?.errorMessage = "Failed to load model: \(error.localizedDescription)"
                        self?.isLoading = false
                    }
                }
            }
        }
        
        func setupGround(anchor: AnchorEntity, config: SceneConfig, modelURL: URL?) {
            guard config.groundEnabled else { return }
            
            let groundMesh = MeshResource.generatePlane(width: 10, depth: 10)
            
            // Simulator workaround: Use SimpleMaterial to avoid metal pipeline errors with PBR
            #if targetEnvironment(simulator)
            var material = SimpleMaterial()
            let groundColorHex = config.groundColor == .light ? "#F5F5F5" : "#1A1A1A"
            if let uiColor = UIColor(hexString: groundColorHex) {
                material.color = .init(tint: uiColor)
            }
            material.roughness = MaterialScalarParameter(floatLiteral: config.groundStyle == .semiGloss ? 0.3 : 0.9)
            #else
            // Device: Use full PhysicallyBasedMaterial
            var material = PhysicallyBasedMaterial()
            let groundColorHex = config.groundColor == .light ? "#F5F5F5" : "#1A1A1A"
            if let uiColor = UIColor(hexString: groundColorHex) {
                material.baseColor = .init(tint: uiColor)
            }
            if config.groundStyle == .semiGloss {
                material.roughness = .init(floatLiteral: 0.3)
            } else {
                material.roughness = .init(floatLiteral: 0.9)
            }
            #endif
            
            let ground = ModelEntity(mesh: groundMesh, materials: [material])
            ground.position = SIMD3<Float>(0, 0, 0)
            
            // Disable receiving shadows on Simulator
            #if targetEnvironment(simulator)
            ground.components.set(CollisionComponent(shapes: [])) // Ensure no physics issues
            #else
            // Allow shadows on device
            // ground.components.set(ShadowReceiverComponent etc if available/needed)
            #endif
            
            anchor.addChild(ground)
            groundEntity = ground
        }
        
        func setupLighting(anchor: AnchorEntity, config: SceneConfig) {
            let light = Entity()
            
            var directionalLight = DirectionalLightComponent()
            directionalLight.intensity = 10000 * config.keyLightIntensity
            directionalLight.color = .white
            
            // Disable shadows on Simulator to prevent pipeline errors
            #if !targetEnvironment(simulator)
            directionalLight.isShadowEnabled = true
            #endif
            
            light.components.set(directionalLight)
            light.position = SIMD3<Float>(2, 3, 2)
            light.look(at: .zero, from: light.position, relativeTo: nil)
            
            anchor.addChild(light)
            lightEntity = light
        }
        
        func setupEnvironment(arView: ARView, config: SceneConfig) {
            if let template = Template.template(withId: config.templateId) {
                let bgColor = template.ground.color
                if let uiColor = UIColor(hexString: bgColor) {
                    arView.environment.background = .color(uiColor)
                }
            }
        }
        
        @MainActor
        func updateLighting(config: SceneConfig) {
            groundEntity?.isEnabled = config.groundEnabled
            
            if var directionalLight = lightEntity?.components[DirectionalLightComponent.self] {
                directionalLight.intensity = 10000 * config.keyLightIntensity
                lightEntity?.components.set(directionalLight)
            }
        }
    }
}

// UIColor hex extension
extension UIColor {
    convenience init?(hexString: String) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

#Preview {
    ModelViewerView(viewModel: ModelViewerViewModel())
}
