import Foundation

@MainActor
class ProjectsManager: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadProjects() async {
        isLoading = true
        defer { isLoading = false }
        
        // TODO: Fetch from API
        // projects = try await APIClient.shared.getProjects()
    }
    
    func createProject(name: String, brandName: String, productName: String, description: String?, ctaURL: String?) async -> Project? {
        isLoading = true
        defer { isLoading = false }
        
        let project = Project(
            name: name,
            brandName: brandName,
            productName: productName,
            description: description,
            ctaURL: ctaURL
        )
        projects.insert(project, at: 0)
        return project
    }
    
    func updateProject(_ project: Project) async {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        projects[index] = project
    }
    
    func deleteProject(_ project: Project) async {
        isLoading = true
        defer { isLoading = false }
        
        projects.removeAll { $0.id == project.id }
    }
}
