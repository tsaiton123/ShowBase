import Foundation
import Combine

@MainActor
class ModelViewerViewModel: ObservableObject {
    @Published var modelURL: URL?
    @Published var config: SceneConfig
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init(modelURL: URL? = nil, templateId: String = "T1_studio_softbox") {
        self.modelURL = modelURL
        self.config = SceneConfig(templateId: templateId)
    }
    
    func loadModel(from url: URL) {
        isLoading = true
        errorMessage = nil
        modelURL = url
    }
    
    func setTemplate(_ templateId: String) {
        config.templateId = templateId
    }
    
    func setExposure(_ value: Float) {
        config.exposure = max(0, min(3, value))
    }
    
    func setEnvironmentIntensity(_ value: Float) {
        config.environmentIntensity = max(0, min(2, value))
    }
    
    func setKeyLightIntensity(_ value: Float) {
        config.keyLightIntensity = max(0, min(2, value))
    }
    
    func setShadowSoftness(_ value: Float) {
        config.shadowSoftness = max(0, min(1, value))
    }
    
    func setGroundEnabled(_ enabled: Bool) {
        config.groundEnabled = enabled
    }
    
    func setGroundStyle(_ style: GroundStyle) {
        config.groundStyle = style
    }
    
    func setGroundColor(_ color: GroundColor) {
        config.groundColor = color
    }
    
    func setRoughnessMultiplier(_ value: Float) {
        config.roughnessMultiplier = max(0.5, min(2, value))
    }
    
    func setMetalnessMultiplier(_ value: Float) {
        config.metalnessMultiplier = max(0.5, min(2, value))
    }
    
    func saveCameraPreset(name: String, position: SIMD3<Float>, target: SIMD3<Float>, fov: Float) {
        guard config.cameraPresets.count < 3 else { return }
        
        let preset = CameraPreset(
            name: name,
            position: position,
            target: target,
            fov: fov
        )
        config.cameraPresets.append(preset)
    }
    
    func deleteCameraPreset(_ id: UUID) {
        config.cameraPresets.removeAll { $0.id == id }
    }
    
    func resetToDefaults() {
        config.exposure = 1.0
        config.environmentIntensity = 1.0
        config.keyLightIntensity = 1.0
        config.shadowSoftness = 0.5
        config.roughnessMultiplier = 1.0
        config.metalnessMultiplier = 1.0
    }
}
