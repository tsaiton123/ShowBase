import Foundation

enum AssetStatus: String, Codable, Sendable {
    case uploading
    case processing
    case ready
    case failed
}

struct AssetMetadata: Codable, Sendable {
    var polycount: Int?
    var textureInfo: [TextureInfo]?
    var boundingBox: BoundingBox?
}

struct TextureInfo: Codable, Sendable {
    var name: String
    var width: Int
    var height: Int
    var format: String
}

struct BoundingBox: Codable, Sendable {
    var minX: Float
    var minY: Float
    var minZ: Float
    var maxX: Float
    var maxY: Float
    var maxZ: Float
}

struct Asset: Codable, Identifiable, Sendable {
    let id: UUID
    let projectId: UUID
    var originalURL: String?
    var iosAssetURL: String?
    var webAssetURL: String?
    var thumbnailURL: String?
    var status: AssetStatus
    var metadata: AssetMetadata?
    var errorMessage: String?
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        projectId: UUID,
        status: AssetStatus = .uploading
    ) {
        self.id = id
        self.projectId = projectId
        self.status = status
        self.createdAt = Date()
    }
}
