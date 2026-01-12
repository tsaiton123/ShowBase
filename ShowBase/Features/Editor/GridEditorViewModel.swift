import Foundation
import RealityKit
import Combine

class GridEditorViewModel: ObservableObject {
    @Published var lights: [LightModel] = []
    
    struct LightModel: Identifiable {
        let id = UUID()
        var name: String
        var position: SIMD3<Float>
        var color: UIColor
        var intensity: Float
    }
    
    func addLight(type: String) {
        let newLight = LightModel(
            name: "\(type) Light \(lights.count + 1)",
            position: SIMD3<Float>(0, 2, 0),
            color: .white,
            intensity: 1000
        )
        lights.append(newLight)
    }
}
