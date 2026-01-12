import SwiftUI

struct CreateProjectView: View {
    @EnvironmentObject var projectsManager: ProjectsManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var brandName = ""
    @State private var productName = ""
    @State private var description = ""
    @State private var ctaURL = ""
    @State private var isCreating = false
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0f0f1a")
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("Project Name", text: $name)
                            .textContentType(.none)
                        
                        TextField("Brand Name", text: $brandName)
                            .textContentType(.organizationName)
                        
                        TextField("Product Name", text: $productName)
                            .textContentType(.none)
                    } header: {
                        Text("Basic Info")
                    } footer: {
                        Text("Project name is required")
                    }
                    
                    Section {
                        TextField("Description (optional)", text: $description, axis: .vertical)
                            .lineLimit(3...6)
                    } header: {
                        Text("Description")
                    } footer: {
                        Text("\(description.count)/280 characters")
                            .foregroundColor(description.count > 280 ? .red : .secondary)
                    }
                    
                    Section {
                        TextField("CTA URL (optional)", text: $ctaURL)
                            .textContentType(.URL)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                    } header: {
                        Text("Call to Action")
                    } footer: {
                        Text("Link to your product page, e.g. https://example.com/product")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createProject()
                    }
                    .disabled(!isFormValid || isCreating)
                    .fontWeight(.semibold)
                }
            }
            .overlay {
                if isCreating {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                }
            }
        }
    }
    
    private func createProject() {
        isCreating = true
        
        Task {
            let trimmedDescription = description.trimmingCharacters(in: .whitespaces)
            let trimmedCTA = ctaURL.trimmingCharacters(in: .whitespaces)
            
            _ = await projectsManager.createProject(
                name: name.trimmingCharacters(in: .whitespaces),
                brandName: brandName.trimmingCharacters(in: .whitespaces),
                productName: productName.trimmingCharacters(in: .whitespaces),
                description: trimmedDescription.isEmpty ? nil : String(trimmedDescription.prefix(280)),
                ctaURL: trimmedCTA.isEmpty ? nil : trimmedCTA
            )
            
            isCreating = false
            dismiss()
        }
    }
}

#Preview {
    CreateProjectView()
        .environmentObject(ProjectsManager())
}
