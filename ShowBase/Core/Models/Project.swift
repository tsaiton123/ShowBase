import Foundation

struct Project: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var brandName: String
    var productName: String
    var description: String?
    var ctaURL: String?
    var thumbnailURL: String?
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        brandName: String = "",
        productName: String = "",
        description: String? = nil,
        ctaURL: String? = nil,
        thumbnailURL: String? = nil
    ) {
        self.id = id
        self.name = name
        self.brandName = brandName
        self.productName = productName
        self.description = description
        self.ctaURL = ctaURL
        self.thumbnailURL = thumbnailURL
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
