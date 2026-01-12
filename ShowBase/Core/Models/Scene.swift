import Foundation

enum PublishStatus: String, Codable, Sendable {
    case draft
    case published
}

enum GroundStyle: String, Codable, CaseIterable, Sendable {
    case matte
    case semiGloss = "semi-gloss"
}

enum GroundColor: String, Codable, CaseIterable, Sendable {
    case light
    case dark
}

struct CameraPreset: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var positionX: Float
    var positionY: Float
    var positionZ: Float
    var targetX: Float
    var targetY: Float
    var targetZ: Float
    var fov: Float
    
    init(
        id: UUID = UUID(),
        name: String = "Preset",
        position: SIMD3<Float> = SIMD3(0, 1, 3),
        target: SIMD3<Float> = .zero,
        fov: Float = 60
    ) {
        self.id = id
        self.name = name
        self.positionX = position.x
        self.positionY = position.y
        self.positionZ = position.z
        self.targetX = target.x
        self.targetY = target.y
        self.targetZ = target.z
        self.fov = fov
    }
}

struct SceneConfig: Codable, Sendable {
    var templateId: String
    
    // Lighting controls
    var exposure: Float = 1.0
    var environmentIntensity: Float = 1.0
    var keyLightIntensity: Float = 1.0
    var shadowSoftness: Float = 0.5
    
    // Ground controls
    var groundEnabled: Bool = true
    var groundStyle: GroundStyle = .matte
    var groundColor: GroundColor = .light
    
    // Material overrides
    var roughnessMultiplier: Float = 1.0
    var metalnessMultiplier: Float = 1.0
    
    // Camera presets (up to 3)
    var cameraPresets: [CameraPreset] = []
}

struct ProductInfo: Codable, Sendable {
    var brandName: String
    var productName: String
    var description: String?
    var ctaURL: String?
}

struct ShowBaseScene: Codable, Identifiable, Sendable {
    let id: UUID
    let projectId: UUID
    let assetId: UUID
    var config: SceneConfig
    var publishStatus: PublishStatus
    var shareSlug: String?
    var productInfo: ProductInfo
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        projectId: UUID,
        assetId: UUID,
        templateId: String,
        productInfo: ProductInfo
    ) {
        self.id = id
        self.projectId = projectId
        self.assetId = assetId
        self.config = SceneConfig(templateId: templateId)
        self.publishStatus = .draft
        self.productInfo = productInfo
        self.updatedAt = Date()
    }
}
