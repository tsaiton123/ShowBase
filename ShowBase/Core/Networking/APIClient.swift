import Foundation

enum APIError: Error, LocalizedError, Sendable {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int, message: String?)
    case decodingError(Error)
    case networkError(Error)
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message ?? "Unknown error")"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unauthorized:
            return "Unauthorized. Please sign in again."
        }
    }
}

final class APIClient: @unchecked Sendable {
    static let shared = APIClient()
    
    private let baseURL = "https://api.showbase.app/v1"
    private let session = URLSession.shared
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    private var authToken: String? {
        UserDefaults.standard.string(forKey: "auth_token")
    }
    
    init() {
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        
        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
    }
    
    // MARK: - Request Builder
    
    private func buildRequest(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil
    ) throws -> URLRequest {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = body
        return request
    }
    
    private func performRequest<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200...299:
                do {
                    return try decoder.decode(T.self, from: data)
                } catch {
                    throw APIError.decodingError(error)
                }
            case 401:
                throw APIError.unauthorized
            default:
                let message = String(data: data, encoding: .utf8)
                throw APIError.serverError(statusCode: httpResponse.statusCode, message: message)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Auth
    
    struct AuthResponse: Codable, Sendable {
        let token: String
        let user: User
    }
    
    func authenticateWithApple(identityToken: String) async throws -> AuthResponse {
        let body = try encoder.encode(["identity_token": identityToken])
        let request = try buildRequest(endpoint: "/auth/apple", method: "POST", body: body)
        return try await performRequest(request)
    }
    
    // MARK: - Projects
    
    struct ProjectsResponse: Codable, Sendable {
        let projects: [Project]
    }
    
    func getProjects() async throws -> [Project] {
        let request = try buildRequest(endpoint: "/projects")
        let response: ProjectsResponse = try await performRequest(request)
        return response.projects
    }
    
    func createProject(
        name: String,
        brandName: String,
        productName: String,
        description: String?,
        ctaURL: String?
    ) async throws -> Project {
        var params: [String: Any] = [
            "name": name,
            "brand_name": brandName,
            "product_name": productName
        ]
        if let description = description { params["description"] = description }
        if let ctaURL = ctaURL { params["cta_url"] = ctaURL }
        
        let body = try JSONSerialization.data(withJSONObject: params)
        let request = try buildRequest(endpoint: "/projects", method: "POST", body: body)
        return try await performRequest(request)
    }
    
    func updateProject(_ project: Project) async throws -> Project {
        let body = try encoder.encode(project)
        let request = try buildRequest(endpoint: "/projects/\(project.id)", method: "PATCH", body: body)
        return try await performRequest(request)
    }
    
    // MARK: - Assets
    
    struct UploadURLResponse: Codable, Sendable {
        let uploadUrl: String
        let assetId: UUID
    }
    
    func getUploadURL(projectId: UUID) async throws -> UploadURLResponse {
        let request = try buildRequest(endpoint: "/projects/\(projectId)/assets/upload-url", method: "POST")
        return try await performRequest(request)
    }
    
    func completeUpload(assetId: UUID) async throws {
        let request = try buildRequest(endpoint: "/assets/\(assetId)/complete-upload", method: "POST")
        let _: EmptyResponse = try await performRequest(request)
    }
    
    struct AssetStatusResponse: Codable, Sendable {
        let status: AssetStatus
        let errorMessage: String?
    }
    
    func getAssetStatus(assetId: UUID) async throws -> AssetStatusResponse {
        let request = try buildRequest(endpoint: "/assets/\(assetId)/status")
        return try await performRequest(request)
    }
    
    // MARK: - Scenes
    
    func createScene(projectId: UUID, assetId: UUID, templateId: String) async throws -> ShowBaseScene {
        let params: [String: String] = [
            "asset_id": assetId.uuidString,
            "template_id": templateId
        ]
        let body = try encoder.encode(params)
        let request = try buildRequest(endpoint: "/projects/\(projectId)/scenes", method: "POST", body: body)
        return try await performRequest(request)
    }
    
    func updateScene(_ scene: ShowBaseScene) async throws -> ShowBaseScene {
        let body = try encoder.encode(scene)
        let request = try buildRequest(endpoint: "/scenes/\(scene.id)", method: "PATCH", body: body)
        return try await performRequest(request)
    }
    
    struct PublishResponse: Codable, Sendable {
        let shareSlug: String
        let shareUrl: String
        let embedCode: String
    }
    
    func publishScene(sceneId: UUID, visibility: String) async throws -> PublishResponse {
        let params = ["visibility": visibility]
        let body = try encoder.encode(params)
        let request = try buildRequest(endpoint: "/scenes/\(sceneId)/publish", method: "POST", body: body)
        return try await performRequest(request)
    }
    
    // MARK: - Analytics
    
    func trackView(sceneId: UUID, duration: Int, device: String, referrer: String?) async throws {
        var params: [String: Any] = [
            "scene_id": sceneId.uuidString,
            "duration_ms": duration,
            "device_type": device
        ]
        if let referrer = referrer { params["referrer"] = referrer }
        
        let body = try JSONSerialization.data(withJSONObject: params)
        let request = try buildRequest(endpoint: "/events/view", method: "POST", body: body)
        let _: EmptyResponse = try await performRequest(request)
    }
}

struct EmptyResponse: Codable, Sendable {}
