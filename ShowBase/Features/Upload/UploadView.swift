import SwiftUI
import UniformTypeIdentifiers

struct UploadView: View {
    let projectId: UUID
    @Environment(\.dismiss) var dismiss
    
    @State private var isImporting = false
    @State private var uploadProgress: Double = 0
    @State private var isUploading = false
    @State private var selectedFileName: String?
    @State private var errorMessage: String?
    @State private var assetStatus: AssetStatus?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0f0f1a")
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    Spacer()
                    
                    // Upload area
                    Button {
                        isImporting = true
                    } label: {
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "#e94560").opacity(0.1))
                                    .frame(width: 120, height: 120)
                                
                                Image(systemName: isUploading ? "arrow.up.circle.fill" : "arrow.up.doc.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(Color(hex: "#e94560"))
                            }
                            
                            VStack(spacing: 8) {
                                Text(selectedFileName ?? "Select GLB File")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("Tap to browse files")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(
                                    style: StrokeStyle(lineWidth: 2, dash: [10])
                                )
                                .foregroundColor(Color.white.opacity(0.2))
                        )
                    }
                    .disabled(isUploading)
                    .padding(.horizontal, 24)
                    
                    // Progress
                    if isUploading {
                        VStack(spacing: 12) {
                            ProgressView(value: uploadProgress)
                                .tint(Color(hex: "#e94560"))
                            
                            Text(statusText)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Error
                    if let error = errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer()
                    
                    // Supported formats
                    VStack(spacing: 8) {
                        Text("Supported Format")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.4))
                        
                        HStack(spacing: 16) {
                            FormatBadge(format: "GLB", isSupported: true)
                            FormatBadge(format: "GLTF", isSupported: false)
                            FormatBadge(format: "OBJ", isSupported: false)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Upload Model")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [UTType(filenameExtension: "glb") ?? .data],
                allowsMultipleSelection: false
            ) { result in
                handleFileSelection(result)
            }
        }
    }
    
    private var statusText: String {
        switch assetStatus {
        case .uploading:
            return "Uploading... \(Int(uploadProgress * 100))%"
        case .processing:
            return "Processing model..."
        case .ready:
            return "Ready!"
        case .failed:
            return "Failed"
        case .none:
            return "Preparing..."
        }
    }
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            selectedFileName = url.lastPathComponent
            startUpload(url: url)
            
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
    
    private func startUpload(url: URL) {
        isUploading = true
        assetStatus = .uploading
        errorMessage = nil
        
        // Simulate upload progress
        Task {
            for i in 0...100 {
                try? await Task.sleep(nanoseconds: 30_000_000)
                await MainActor.run {
                    uploadProgress = Double(i) / 100.0
                }
            }
            
            await MainActor.run {
                assetStatus = .processing
            }
            
            // Simulate processing
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            await MainActor.run {
                assetStatus = .ready
                isUploading = false
                
                // Dismiss after success
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    dismiss()
                }
            }
        }
    }
}

struct FormatBadge: View {
    let format: String
    let isSupported: Bool
    
    var body: some View {
        Text(format)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(isSupported ? Color(hex: "#e94560") : .white.opacity(0.3))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSupported ? Color(hex: "#e94560").opacity(0.2) : Color.white.opacity(0.05))
            )
    }
}

#Preview {
    UploadView(projectId: UUID())
}
