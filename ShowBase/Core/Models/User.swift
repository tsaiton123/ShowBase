import Foundation

struct User: Codable, Identifiable, Sendable {
    let id: String
    let email: String?
    let fullName: String?
    var createdAt: Date?
    
    init(id: String, email: String? = nil, fullName: String? = nil) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.createdAt = Date()
    }
}
