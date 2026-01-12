import SwiftUI

struct ProjectDetailView: View {
    let project: Project
    @State private var showUpload = false
    @State private var showSceneEditor = false
    
    var body: some View {
        ZStack {
            Color(hex: "#0f0f1a")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Preview/Thumbnail
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .aspectRatio(4/3, contentMode: .fit)
                        
                        if let thumbnailURL = project.thumbnailURL {
                            AsyncImage(url: URL(string: thumbnailURL)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                ProgressView()
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        } else {
                            VStack(spacing: 16) {
                                Image(systemName: "cube.transparent")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(hex: "#e94560").opacity(0.5))
                                
                                Text("No model uploaded")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Project Info
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            if !project.brandName.isEmpty || !project.productName.isEmpty {
                                Text([project.brandName, project.productName].filter { !$0.isEmpty }.joined(separator: " • "))
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        if let description = project.description, !description.isEmpty {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        if let ctaURL = project.ctaURL, !ctaURL.isEmpty {
                            Link(destination: URL(string: ctaURL) ?? URL(string: "https://example.com")!) {
                                HStack {
                                    Image(systemName: "link")
                                    Text(ctaURL)
                                        .lineLimit(1)
                                }
                                .font(.caption)
                                .foregroundColor(Color(hex: "#e94560"))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Actions
                    VStack(spacing: 12) {
                        ActionButton(
                            title: "Upload 3D Model",
                            subtitle: "GLB format supported",
                            icon: "arrow.up.doc.fill",
                            color: Color(hex: "#e94560")
                        ) {
                            showUpload = true
                        }
                        
                        ActionButton(
                            title: "Edit Scene",
                            subtitle: "Templates, lighting, camera",
                            icon: "slider.horizontal.3",
                            color: Color(hex: "#0f3460")
                        ) {
                            showSceneEditor = true
                        }
                        
                        ActionButton(
                            title: "Publish",
                            subtitle: "Generate share link",
                            icon: "paperplane.fill",
                            color: Color(hex: "#16213e")
                        ) {
                            // TODO: Publish flow
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
                .padding(.top)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showUpload) {
            UploadView(projectId: project.id)
        }
        .fullScreenCover(isPresented: $showSceneEditor) {
            SceneEditorView(project: project)
        }
    }
}

struct ActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(color)
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding()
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
}

#Preview {
    NavigationStack {
        ProjectDetailView(project: Project(
            name: "iPhone Case",
            brandName: "Acme Inc",
            productName: "Clear Case Pro",
            description: "Premium clear case for iPhone 15 Pro Max with MagSafe support",
            ctaURL: "https://example.com/case"
        ))
    }
    .environmentObject(ProjectsManager())
}
