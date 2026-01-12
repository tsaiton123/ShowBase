import SwiftUI

struct ProjectListView: View {
    @EnvironmentObject var projectsManager: ProjectsManager
    @State private var showCreateProject = false
    @State private var searchText = ""
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var filteredProjects: [Project] {
        if searchText.isEmpty {
            return projectsManager.projects
        }
        return projectsManager.projects.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.brandName.localizedCaseInsensitiveContains(searchText) ||
            $0.productName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(hex: "#0f0f1a")
                    .ignoresSafeArea()
                
                if projectsManager.projects.isEmpty && !projectsManager.isLoading {
                    EmptyProjectsView(onCreateTapped: { showCreateProject = true })
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredProjects) { project in
                                NavigationLink(destination: ProjectDetailView(project: project)) {
                                    ProjectCardView(project: project)
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                if projectsManager.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(Color(hex: "#e94560"))
                }
            }
            .navigationTitle("Projects")
            .searchable(text: $searchText, prompt: "Search projects")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showCreateProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color(hex: "#e94560"))
                    }
                }
            }
            .sheet(isPresented: $showCreateProject) {
                CreateProjectView()
            }
            .task {
                await projectsManager.loadProjects()
            }
        }
    }
}

struct EmptyProjectsView: View {
    let onCreateTapped: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "cube.transparent")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#e94560").opacity(0.5), Color(hex: "#ff6b6b").opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 8) {
                Text("No Projects Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Create your first 3D showcase")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Button {
                onCreateTapped()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Create Project")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#e94560"), Color(hex: "#ff6b6b")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color(hex: "#e94560").opacity(0.4), radius: 12, x: 0, y: 6)
            }
        }
    }
}

struct ProjectCardView: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Thumbnail
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(1, contentMode: .fit)
                
                if let thumbnailURL = project.thumbnailURL {
                    AsyncImage(url: URL(string: thumbnailURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color(hex: "#e94560").opacity(0.5))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Image(systemName: "cube.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color(hex: "#e94560").opacity(0.5))
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                if !project.brandName.isEmpty {
                    Text(project.brandName)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(1)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ProjectListView()
        .environmentObject(ProjectsManager())
}
