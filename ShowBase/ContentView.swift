import SwiftUI
import RealityKit
import Combine
import UIKit

// MARK: - ViewModel

class GridEditorViewModel: ObservableObject {
    @Published var objects: [SceneObject] = []
    @Published var cursorPosition: SIMD3<Float> = .zero
    @Published var selectedObjectId: UUID?
    
    enum ObjectType {
        case light
        case sphere
    }
    
    struct SceneObject: Identifiable {
        let id = UUID()
        var name: String
        var position: SIMD3<Float>
        var type: ObjectType
        
        // Physics Properties (Light specific)
        var color: UIColor
        var intensity: Float = 5000 // Lumens
        var temperature: Float = 6500 // Kelvin
        var radius: Float = 5.0 // Attenuation Radius
    }
    
    func addObject(type: ObjectType) {
        let name = type == .light ? "Light \(objects.filter{$0.type == .light}.count + 1)" : "Sphere \(objects.filter{$0.type == .sphere}.count + 1)"
        
        let newObject = SceneObject(
            name: name,
            position: cursorPosition,
            type: type,
            color: type == .light ? LightPhysics.kelvinToUIColor(6500) : .white,
            intensity: 5000,
            temperature: 6500,
            radius: 5.0
        )
        objects.append(newObject)
        selectedObjectId = newObject.id
    }
    
    func updateSelectedObject(intensity: Float? = nil, temperature: Float? = nil, radius: Float? = nil, height: Float? = nil) {
        guard let id = selectedObjectId, let index = objects.firstIndex(where: { $0.id == id }) else { return }
        
        var obj = objects[index]
        
        // Update common properties
        if let h = height { obj.position.y = h }
        
        // Update Light properties if applicable
        if obj.type == .light {
            if let i = intensity { obj.intensity = i }
            if let t = temperature {
                obj.temperature = t
                obj.color = LightPhysics.kelvinToUIColor(t)
            }
            if let r = radius { obj.radius = r }
        }
        
        objects[index] = obj
    }
}

// MARK: - Physics Helper

struct LightPhysics {
    static func kelvinToUIColor(_ kelvin: Float) -> UIColor {
        let temp = kelvin / 100.0
        var red: Float
        var green: Float
        var blue: Float
        
        // Red
        if temp <= 66 {
            red = 255
        } else {
            red = temp - 60
            red = 329.698727446 * pow(red, -0.1332047592)
            red = min(255, max(0, red))
        }
        
        // Green
        if temp <= 66 {
            green = temp
            green = 99.4708025861 * log(green) - 161.1195681661
        } else {
            green = temp - 60
            green = 288.1221695283 * pow(green, -0.0755148492)
        }
        green = min(255, max(0, green))
        
        // Blue
        if temp >= 66 {
            blue = 255
        } else {
            if temp <= 19 {
                blue = 0
            } else {
                blue = temp - 10
                blue = 138.5177312231 * log(blue) - 305.0447927307
            }
        }
        blue = min(255, max(0, blue))
        
        return UIColor(red: CGFloat(red / 255.0), green: CGFloat(green / 255.0), blue: CGFloat(blue / 255.0), alpha: 1.0)
    }
}

// MARK: - Scenario Helper

class GridScenario {
    static func createGrid() -> ModelEntity {
        // Create a large plane
        let mesh = MeshResource.generatePlane(width: 100, depth: 100)
        
        // Material: PBR on Device, Simple on Simulator
        var material: RealityKit.Material
        #if targetEnvironment(simulator)
        var simple = SimpleMaterial()
        simple.color = .init(tint: .darkGray) // Dark gray to show light falloff
        simple.roughness = 0.5
        // simple.isMetallic = false // Not supported or default is fine
        material = simple
        #else
        var pbr = PhysicallyBasedMaterial()
        pbr.baseColor = .init(tint: .darkGray)
        pbr.roughness = 0.8
        pbr.metallic = 0.1
        material = pbr
        #endif
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        
        // Create grid lines using thin boxes
        createGridLines(parent: entity)
        
        return entity
    }
    
    private static func createGridLines(parent: Entity) {
        let size: Int = 20
        let spacing: Float = 1.0
        let offset = Float(size) * spacing / 2.0
        let thickness: Float = 0.02
        
        let lineMesh = MeshResource.generateBox(size: [thickness, thickness, Float(size) * spacing])
        var material = UnlitMaterial()
        material.color = .init(tint: .init(white: 0.3, alpha: 1.0))
        
        // Z lines (along Z axis)
        for x in 0...size {
            let xPos = Float(x) * spacing - offset
            let line = ModelEntity(mesh: lineMesh, materials: [material])
            line.position = SIMD3(xPos, 0.01, 0)
            parent.addChild(line)
        }
        
        // X lines (along X axis)
        let lineMeshX = MeshResource.generateBox(size: [Float(size) * spacing, thickness, thickness])
        for z in 0...size {
            let zPos = Float(z) * spacing - offset
            let line = ModelEntity(mesh: lineMeshX, materials: [material])
            line.position = SIMD3(0, 0.01, zPos)
            parent.addChild(line)
        }
    }
}


struct GridEditorView: View {
    @StateObject private var viewModel = GridEditorViewModel()
    @State private var arView: ARView?
    
    var body: some View {
        ZStack {
            GridARViewContainer(arView: $arView, viewModel: viewModel)
                .ignoresSafeArea()
            
            // Debug Coordinate Panel
            VStack(alignment: .leading, spacing: 4) {
                Text("DEBUG COORDINATES").font(.caption).bold().foregroundColor(.white)
                Text("Cursor: \(String(format: "(%.2f, %.2f, %.2f)", viewModel.cursorPosition.x, viewModel.cursorPosition.y, viewModel.cursorPosition.z))")
                    .font(.caption).monospaced().foregroundColor(.green)
                
                if let selectedId = viewModel.selectedObjectId,
                   let object = viewModel.objects.first(where: { $0.id == selectedId }) {
                    Text("Selected: \(String(format: "(%.2f, %.2f, %.2f)", object.position.x, object.position.y, object.position.z))")
                        .font(.caption).monospaced().foregroundColor(.yellow)
                    Text("Type: \(object.type == .light ? "Light" : "Sphere")")
                        .font(.caption).monospaced().foregroundColor(.yellow)
                } else {
                    Text("Selected: None")
                        .font(.caption).monospaced().foregroundColor(.gray)
                }
            }
            .padding(8)
            .background(Color.black.opacity(0.6))
            .cornerRadius(8)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .allowsHitTesting(false) // Pass touches through to gesture recognizers!
            
            VStack {
                Spacer()
                
                // Object Inspector
                if let selectedId = viewModel.selectedObjectId,
                   let selectedObject = viewModel.objects.first(where: { $0.id == selectedId }) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Inspector: \(selectedObject.name)").font(.headline).foregroundColor(.white)
                        
                        // Height Control (Common)
                        HStack {
                            Text("Height: \(String(format: "%.1f", selectedObject.position.y))m").foregroundColor(.gray).frame(width: 100, alignment: .leading)
                            Slider(value: Binding(
                                get: { selectedObject.position.y },
                                set: { viewModel.updateSelectedObject(height: $0) }
                            ), in: 0.0...10.0, step: 0.1)
                        }
                        
                        // Light Specific Controls
                        if selectedObject.type == .light {
                            // Physics: Temperature
                            HStack {
                                Text("Temp: \(Int(selectedObject.temperature))K").foregroundColor(.gray).frame(width: 100, alignment: .leading)
                                Slider(value: Binding(
                                    get: { selectedObject.temperature },
                                    set: { viewModel.updateSelectedObject(temperature: $0) }
                                ), in: 2000...10000, step: 100)
                            }
                            
                            // Physics: Intensity
                            HStack {
                                Text("Intensity: \(Int(selectedObject.intensity))lm").foregroundColor(.gray).frame(width: 100, alignment: .leading)
                                Slider(value: Binding(
                                    get: { selectedObject.intensity },
                                    set: { viewModel.updateSelectedObject(intensity: $0) }
                                ), in: 0...50000, step: 500)
                            }
                            
                            // Physics: Radius
                            HStack {
                                Text("Radius: \(String(format: "%.1f", selectedObject.radius))m").foregroundColor(.gray).frame(width: 100, alignment: .leading)
                                Slider(value: Binding(
                                    get: { selectedObject.radius },
                                    set: { viewModel.updateSelectedObject(radius: $0) }
                                ), in: 0.1...20.0, step: 0.1)
                            }
                        }
                    }
                    .padding()
                    .background(Color.black.opacity(0.8))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                // Toolbar (Creation Menu)
                HStack {
                    Menu {
                        Button("Add Light", action: { viewModel.addObject(type: .light) })
                        Button("Add Sphere", action: { viewModel.addObject(type: .sphere) })
                    } label: {
                        Label("Add Object", systemImage: "plus.circle.fill")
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
}


struct GridARViewContainer: UIViewRepresentable {
    @Binding var arView: ARView?
    @ObservedObject var viewModel: GridEditorViewModel
    
    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }
    
    // ... makeUIView ... (omitted, assuming no changes needed there if not replacing locally) 
    // This tool call limits me to contiguous edits. I need to be careful not to overwrite makeUIView unless I include it.
    // I will target the GridARViewContainer.updateUIView specifically in a separate block if needed, but here I am in a ReplaceFileContent loop so I can't.
    // I will replace only the ViewModel and UI part first, but wait, I can't do multiple chunks with replace_file_content.
    // I should use multi_replace_file_content if I want to edit ViewModel and updateUIView at the same time.
    // Or I can do it in two steps.
    // Let's stick to ReplaceFileContent for the UI/ViewModel part first.
    // Wait, I need to update ViewModel.updateSelectedLight to accept height.
    
    // ...
    // Let's look at the ViewModel section.
    
    // Changing approach to multi_replace_file_content to do it all at once correctly.

    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.cameraMode = .nonAR
        arView.environment.background = .color(.black)
        
        #if targetEnvironment(simulator)
        arView.renderOptions = [.disableHDR, .disableMotionBlur, .disableCameraGrain, .disableDepthOfField, .disableFaceMesh, .disablePersonOcclusion, .disableGroundingShadows]
        #endif
        
        // Add Grid
        let gridAnchor = AnchorEntity(world: .zero)
        gridAnchor.addChild(GridScenario.createGrid())
        arView.scene.anchors.append(gridAnchor)
        
        // Cursor setup
        let cursorMesh = MeshResource.generateSphere(radius: 0.05)
        var cursorMat = UnlitMaterial()
        cursorMat.color = .init(tint: .green)
        let cursorEntity = ModelEntity(mesh: cursorMesh, materials: [cursorMat])
        cursorEntity.position = .zero
        let cursorAnchor = AnchorEntity(world: .zero)
        cursorAnchor.addChild(cursorEntity)
        arView.scene.anchors.append(cursorAnchor)
        context.coordinator.cursorEntity = cursorEntity
        
        // Camera setup
        let cameraPivot = AnchorEntity(world: .zero)
        let cameraEntity = PerspectiveCamera()
        cameraEntity.camera.fieldOfViewInDegrees = 60
        cameraEntity.position = SIMD3<Float>(0, 5, 10)
        cameraEntity.look(at: .zero, from: cameraEntity.position, relativeTo: nil)
        cameraPivot.addChild(cameraEntity)
        arView.scene.anchors.append(cameraPivot)
        
        context.coordinator.cameraPivot = cameraPivot
        context.coordinator.cameraEntity = cameraEntity
        
        // Gestures
        // Gestures
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        tapGesture.delegate = context.coordinator
        arView.addGestureRecognizer(tapGesture)
        
        arView.addGestureRecognizer(UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:))))
        arView.addGestureRecognizer(UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:))))
        
        DispatchQueue.main.async {
            self.arView = arView
        }
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        // Ensure we have a "Objects Root" anchor
        let objectsRootName = "ObjectsRoot"
        let objectsRoot: AnchorEntity
        
        if let existingRoot = uiView.scene.anchors.first(where: { $0.name == objectsRootName }) as? AnchorEntity {
            objectsRoot = existingRoot
        } else {
            objectsRoot = AnchorEntity(world: .zero)
            objectsRoot.name = objectsRootName
            uiView.scene.anchors.append(objectsRoot)
        }
        
        // Sync ViewModel objects to RealityKit Scene
        // 1. Add new objects
        for object in viewModel.objects {
            if objectsRoot.findEntity(named: object.id.uuidString) == nil {
                // Create new object
                
                let entity: ModelEntity
                
                switch object.type {
                case .light:
                    let pointLight = PointLight()
                    pointLight.light.intensity = 1000 // Initial Base
                    pointLight.light.color = .white
                    pointLight.light.attenuationRadius = 10.0
                    
                    let bulbMesh = MeshResource.generateSphere(radius: 0.1)
                    var bulbMat = UnlitMaterial()
                    bulbMat.color = .init(tint: .yellow)
                    entity = ModelEntity(mesh: bulbMesh, materials: [bulbMat])
                    entity.addChild(pointLight)
                    
                case .sphere:
                    let mesh = MeshResource.generateSphere(radius: 0.5)
                    var mat: RealityKit.Material
                    #if targetEnvironment(simulator)
                    var simple = SimpleMaterial()
                    simple.color = .init(tint: .white)
                    simple.roughness = 0.2
                    mat = simple
                    #else
                    var pbr = PhysicallyBasedMaterial()
                    pbr.baseColor = .init(tint: .white)
                    pbr.roughness = 0.2
                    pbr.metallic = 0.0
                    mat = pbr
                    #endif
                    entity = ModelEntity(mesh: mesh, materials: [mat])
                }
                
                entity.name = object.id.uuidString
                entity.position = object.position
                
                // Enable Interaction
                entity.generateCollisionShapes(recursive: true)
                
                objectsRoot.addChild(entity)
            }
        }
        
        // 2. Update existing objects properties
        for object in viewModel.objects {
            if let entity = objectsRoot.findEntity(named: object.id.uuidString) as? ModelEntity {
                
                // Update Position
                entity.position = object.position
                
                // Update Light properties
                if object.type == .light {
                    if let pointLight = entity.children.first(where: { $0 is PointLight }) as? PointLight {
                        pointLight.light.intensity = Float(object.intensity)
                        pointLight.light.color = object.color
                        pointLight.light.attenuationRadius = object.radius
                        
                        var mat = UnlitMaterial()
                        mat.color = .init(tint: object.color)
                        entity.model?.materials = [mat]
                    }
                }
            }
        }
    }
    
    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var cameraPivot: Entity?
        var cameraEntity: Entity?
        var cursorEntity: Entity?
        var viewModel: GridEditorViewModel
        
        init(viewModel: GridEditorViewModel) {
            self.viewModel = viewModel
        }
        
        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard let camera = cameraEntity else { return }
            
            if gesture.state == .changed {
                let scale = Float(gesture.scale)
                
                // Zoom logic: scale the position vector relative to pivot (0,0,0)
                // Zoom in (scale > 1) -> decrease distance (factor < 1)
                let zoomFactor = 1.0 / scale
                
                let newPos = camera.position * zoomFactor
                
                // Clamp distance
                let distance = length(newPos)
                if distance >= 2.0 && distance <= 50.0 {
                    camera.position = newPos
                }
                
                // Reset gesture scale
                gesture.scale = 1.0
            }
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = gesture.view as? ARView else { return }
            let location = gesture.location(in: arView)
            
            // Note: Safe Zone logic is now handled in gestureRecognizer(_:shouldReceive:) delegate method
            
            // 1. HIT TEST for existing objects (Lights/Spheres)
            let hits = arView.hitTest(location)
            if let firstHit = hits.first {
                // Check if we hit an object (or its child)
                // We named the ModelEntity with the UUID.
                
                if let entity = firstHit.entity as? ModelEntity,
                   let id = UUID(uuidString: entity.name) {
                    
                    print("[DEBUG] Selected Object: \(id)")
                    DispatchQueue.main.async {
                        self.viewModel.selectedObjectId = id
                    }
                    return // Stop here, don't move cursor
                }
            }
            
            // 2. If no object hit, Raycast to find intersection with ground plane (y=0)
            if let ray = arView.ray(through: location) {
                // Plane equation: y = 0
                // Ray: Origin + t * Direction
                // Origin.y + t * Direction.y = 0 => t = -Origin.y / Direction.y
                
                // Avoid division by zero
                guard abs(ray.direction.y) > 0.001 else { return }
                
                let t = -ray.origin.y / ray.direction.y
                
                // Only consider intersections in front of the camera (t > 0)
                if t > 0 {
                    let intersection = ray.origin + t * ray.direction
                    let newPos = SIMD3<Float>(intersection.x, 0, intersection.z)
                    
                    // Update visual cursor
                    cursorEntity?.position = newPos
                    
                    // Update View Model
                    DispatchQueue.main.async {
                        self.viewModel.cursorPosition = newPos
                    }
                }
            }
        }
        
        // MARK: - UIGestureRecognizerDelegate
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard let view = gestureRecognizer.view else { return true }
            let location = touch.location(in: view)
            
            // ROBUST SAFE ZONE:
            // Reject any touches in the bottom 300pt (where UI is).
            // This prevents the gesture from even starting if the user taps the button.
            let bottomSafeZone: CGFloat = 300
            if location.y > view.bounds.height - bottomSafeZone {
                print("[DEBUG] Touch rejected in Safe Zone (Delegate)")
                return false
            }
            return true
        }
        
        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let pivot = cameraPivot, let view = gesture.view else { return }
            
            let translation = gesture.translation(in: view)
            
            if gesture.state == .changed {
                // Sensitivity factors
                let sensitivity: Float = 0.01
                
                // Calculate rotation delta
                let deltaYaw = Float(translation.x) * sensitivity
                let deltaPitch = Float(translation.y) * sensitivity
                
                let currentRotation = pivot.transform.rotation
                
                // Yaw around global Y
                let yaw = simd_quatf(angle: -deltaYaw, axis: [0, 1, 0])
                // Pitch around local X
                let pitch = simd_quatf(angle: -deltaPitch, axis: [1, 0, 0])
                
                // Apply rotation
                pivot.orientation = yaw * currentRotation * pitch
                
                // Reset translation to avoid continuous acceleration
                gesture.setTranslation(.zero, in: view)
            }
        }
    }
}
