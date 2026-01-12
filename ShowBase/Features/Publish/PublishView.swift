import SwiftUI

struct PublishView: View {
    let project: Project
    let config: SceneConfig
    @Environment(\.dismiss) var dismiss
    
    @State private var visibility: Visibility = .unlisted
    @State private var isPublishing = false
    @State private var isPublished = false
    @State private var shareURL: String?
    @State private var embedCode: String?
    @State private var showCopied = false
    
    enum Visibility: String, CaseIterable {
        case unlisted = "Unlisted"
        case publicVisible = "Public"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0f0f1a")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        if isPublished, let url = shareURL {
                            // Success state
                            VStack(spacing: 24) {
                                ZStack {
                                    Circle()
                                        .fill(Color.green.opacity(0.2))
                                        .frame(width: 100, height: 100)
                                    
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.green)
                                }
                                
                                VStack(spacing: 8) {
                                    Text("Published!")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Your 3D showcase is now live")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                
                                // Share URL
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Share Link")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                    
                                    HStack {
                                        Text(url)
                                            .font(.system(.body, design: .monospaced))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        
                                        Spacer()
                                        
                                        Button {
                                            UIPasteboard.general.string = url
                                            withAnimation {
                                                showCopied = true
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                showCopied = false
                                            }
                                        } label: {
                                            Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                                                .foregroundColor(Color(hex: "#e94560"))
                                        }
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(12)
                                }
                                
                                // Embed code
                                if let embed = embedCode {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Embed Code")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.6))
                                        
                                        HStack {
                                            Text(embed)
                                                .font(.system(.caption2, design: .monospaced))
                                                .foregroundColor(.white.opacity(0.8))
                                                .lineLimit(2)
                                            
                                            Spacer()
                                            
                                            Button {
                                                UIPasteboard.general.string = embed
                                            } label: {
                                                Image(systemName: "doc.on.doc")
                                                    .foregroundColor(Color(hex: "#e94560"))
                                            }
                                        }
                                        .padding()
                                        .background(Color.white.opacity(0.05))
                                        .cornerRadius(12)
                                    }
                                }
                                
                                // Share button
                                ShareLink(item: URL(string: url)!) {
                                    HStack {
                                        Image(systemName: "square.and.arrow.up")
                                        Text("Share")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(hex: "#e94560"))
                                    .cornerRadius(12)
                                }
                            }
                            
                        } else {
                            // Pre-publish state
                            VStack(spacing: 24) {
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(Color(hex: "#e94560"))
                                
                                VStack(spacing: 8) {
                                    Text("Ready to Publish?")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Your 3D showcase will be available via a shareable link")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.6))
                                        .multilineTextAlignment(.center)
                                }
                                
                                // Visibility picker
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Visibility")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                    
                                    Picker("Visibility", selection: $visibility) {
                                        ForEach(Visibility.allCases, id: \.self) { option in
                                            Text(option.rawValue).tag(option)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(visibility == .unlisted ? "🔗 Anyone with the link can view" : "🌍 Listed in public gallery")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                // Publish button
                                Button {
                                    publish()
                                } label: {
                                    HStack {
                                        if isPublishing {
                                            ProgressView()
                                                .tint(.white)
                                        } else {
                                            Image(systemName: "paperplane.fill")
                                        }
                                        Text(isPublishing ? "Publishing..." : "Publish Now")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        isPublishing
                                        ? Color.gray
                                        : Color(hex: "#e94560")
                                    )
                                    .cornerRadius(12)
                                }
                                .disabled(isPublishing)
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .navigationTitle(isPublished ? "Published" : "Publish")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(isPublished ? "Done" : "Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func publish() {
        isPublishing = true
        
        Task {
            // Simulate API call
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            // Generate mock share URL
            let slug = project.name.lowercased().replacingOccurrences(of: " ", with: "-") + "-" + UUID().uuidString.prefix(6).lowercased()
            
            await MainActor.run {
                shareURL = "https://showbase.app/s/\(slug)"
                embedCode = "<iframe src=\"https://showbase.app/embed/\(slug)\" width=\"100%\" height=\"500\" frameborder=\"0\"></iframe>"
                isPublished = true
                isPublishing = false
            }
        }
    }
}

#Preview {
    PublishView(
        project: Project(name: "iPhone Case"),
        config: SceneConfig(templateId: "T1_studio_softbox")
    )
}
