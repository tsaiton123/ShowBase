import Foundation
import SwiftUI

struct LightConfig: Codable, Sendable {
    var intensity: Float
    var positionX: Float
    var positionY: Float
    var positionZ: Float
    var color: String // Hex color
    
    init(intensity: Float, position: SIMD3<Float>, color: String) {
        self.intensity = intensity
        self.positionX = position.x
        self.positionY = position.y
        self.positionZ = position.z
        self.color = color
    }
}

struct ShadowConfig: Codable, Sendable {
    var enabled: Bool
    var softness: Float
    var mapSize: Int
}

struct GroundConfig: Codable, Sendable {
    var visible: Bool
    var style: GroundStyle
    var color: String // Hex color
}

struct PostProcessingConfig: Codable, Sendable {
    var exposure: Float
    var toneMapping: String
}

struct Template: Identifiable, Codable, Sendable {
    let id: String
    var name: String
    var description: String
    var hdriFileName: String
    var keyLight: LightConfig
    var fillLight: LightConfig
    var rimLight: LightConfig
    var shadows: ShadowConfig
    var ground: GroundConfig
    var postProcessing: PostProcessingConfig
    var previewImageName: String
    
    static let allTemplates: [Template] = [
        Template(
            id: "T1_studio_softbox",
            name: "Studio Softbox",
            description: "Clean white cyclorama with soft, even lighting",
            hdriFileName: "studio_softbox.hdr",
            keyLight: LightConfig(intensity: 1.0, position: SIMD3(2, 3, 2), color: "#FFFFFF"),
            fillLight: LightConfig(intensity: 0.4, position: SIMD3(-2, 2, 1), color: "#E8E8FF"),
            rimLight: LightConfig(intensity: 0.3, position: SIMD3(0, 2, -3), color: "#FFFFE8"),
            shadows: ShadowConfig(enabled: true, softness: 0.5, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .matte, color: "#F5F5F5"),
            postProcessing: PostProcessingConfig(exposure: 1.0, toneMapping: "ACES"),
            previewImageName: "template_studio_softbox"
        ),
        Template(
            id: "T2_dark_dramatic",
            name: "Dark Dramatic",
            description: "High contrast with rim lighting and low key",
            hdriFileName: "dark_dramatic.hdr",
            keyLight: LightConfig(intensity: 0.6, position: SIMD3(3, 2, 1), color: "#FFE4D6"),
            fillLight: LightConfig(intensity: 0.1, position: SIMD3(-2, 1, 2), color: "#D6E4FF"),
            rimLight: LightConfig(intensity: 0.8, position: SIMD3(-1, 3, -2), color: "#FFFFFF"),
            shadows: ShadowConfig(enabled: true, softness: 0.3, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .matte, color: "#1A1A1A"),
            postProcessing: PostProcessingConfig(exposure: 0.8, toneMapping: "ACES"),
            previewImageName: "template_dark_dramatic"
        ),
        Template(
            id: "T3_outdoor_daylight",
            name: "Outdoor Daylight",
            description: "Natural sunlight with sky HDRI",
            hdriFileName: "outdoor_daylight.hdr",
            keyLight: LightConfig(intensity: 1.2, position: SIMD3(5, 8, 3), color: "#FFF5E6"),
            fillLight: LightConfig(intensity: 0.5, position: SIMD3(-3, 4, 2), color: "#E6F0FF"),
            rimLight: LightConfig(intensity: 0.2, position: SIMD3(0, 2, -4), color: "#FFFFFF"),
            shadows: ShadowConfig(enabled: true, softness: 0.4, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .matte, color: "#E8E8E8"),
            postProcessing: PostProcessingConfig(exposure: 1.1, toneMapping: "ACES"),
            previewImageName: "template_outdoor_daylight"
        ),
        Template(
            id: "T4_neon_cyber",
            name: "Neon/Cyber",
            description: "Futuristic with colored emissive accents",
            hdriFileName: "neon_cyber.hdr",
            keyLight: LightConfig(intensity: 0.7, position: SIMD3(2, 2, 2), color: "#FF00FF"),
            fillLight: LightConfig(intensity: 0.5, position: SIMD3(-2, 1, 1), color: "#00FFFF"),
            rimLight: LightConfig(intensity: 0.6, position: SIMD3(0, 3, -2), color: "#FF6600"),
            shadows: ShadowConfig(enabled: true, softness: 0.6, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .semiGloss, color: "#0A0A0A"),
            postProcessing: PostProcessingConfig(exposure: 0.9, toneMapping: "ACES"),
            previewImageName: "template_neon_cyber"
        ),
        Template(
            id: "T5_minimal_warm",
            name: "Minimal Warm",
            description: "Cozy, inviting warm studio lighting",
            hdriFileName: "minimal_warm.hdr",
            keyLight: LightConfig(intensity: 0.9, position: SIMD3(2, 3, 2), color: "#FFE8D6"),
            fillLight: LightConfig(intensity: 0.4, position: SIMD3(-2, 2, 1), color: "#FFF0E6"),
            rimLight: LightConfig(intensity: 0.2, position: SIMD3(0, 2, -3), color: "#FFFFFF"),
            shadows: ShadowConfig(enabled: true, softness: 0.6, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .matte, color: "#FAF5F0"),
            postProcessing: PostProcessingConfig(exposure: 1.0, toneMapping: "ACES"),
            previewImageName: "template_minimal_warm"
        ),
        Template(
            id: "T6_pedestal_spotlight",
            name: "Pedestal Spotlight",
            description: "Product stand with focused spotlight",
            hdriFileName: "pedestal_spotlight.hdr",
            keyLight: LightConfig(intensity: 1.5, position: SIMD3(0, 5, 0), color: "#FFFFFF"),
            fillLight: LightConfig(intensity: 0.2, position: SIMD3(-3, 2, 2), color: "#E6E6FF"),
            rimLight: LightConfig(intensity: 0.3, position: SIMD3(2, 2, -2), color: "#FFE6E6"),
            shadows: ShadowConfig(enabled: true, softness: 0.4, mapSize: 2048),
            ground: GroundConfig(visible: true, style: .semiGloss, color: "#2A2A2A"),
            postProcessing: PostProcessingConfig(exposure: 1.0, toneMapping: "ACES"),
            previewImageName: "template_pedestal_spotlight"
        )
    ]
    
    static func template(withId id: String) -> Template? {
        allTemplates.first { $0.id == id }
    }
}
