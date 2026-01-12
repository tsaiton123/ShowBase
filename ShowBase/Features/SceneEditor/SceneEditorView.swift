import SwiftUI

struct SceneEditorView: View {
    let project: Project
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ModelViewerViewModel()
    @State private var selectedTab = 0
    @State private var showPublish = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 3D Viewer
                    ModelViewerView(viewModel: viewModel)
                        .frame(maxWidth: .infinity)
                        .frame(height: UIScreen.main.bounds.height * 0.55)
                    
                    // Controls
                    VStack(spacing: 0) {
                        // Tab picker
                        Picker("Controls", selection: $selectedTab) {
                            Text("Template").tag(0)
                            Text("Lighting").tag(1)
                            Text("Ground").tag(2)
                            Text("Camera").tag(3)
                        }
                        .pickerStyle(.segmented)
                        .padding()
                        
                        // Tab content
                        TabView(selection: $selectedTab) {
                            TemplatePickerTab(viewModel: viewModel)
                                .tag(0)
                            
                            LightingControlsTab(viewModel: viewModel)
                                .tag(1)
                            
                            GroundControlsTab(viewModel: viewModel)
                                .tag(2)
                            
                            CameraControlsTab(viewModel: viewModel)
                                .tag(3)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                    }
                    .background(Color(hex: "#0f0f1a"))
                }
            }
            .navigationTitle("Edit Scene")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showPublish = true
                    } label: {
                        HStack {
                            Image(systemName: "paperplane.fill")
                            Text("Publish")
                        }
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: "#e94560"))
                        .cornerRadius(8)
                    }
                }
            }
            .sheet(isPresented: $showPublish) {
                PublishView(project: project, config: viewModel.config)
            }
        }
    }
}

// MARK: - Template Picker Tab
struct TemplatePickerTab: View {
    @ObservedObject var viewModel: ModelViewerViewModel
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Template.allTemplates) { template in
                    TemplateCard(
                        template: template,
                        isSelected: viewModel.config.templateId == template.id
                    ) {
                        viewModel.setTemplate(template.id)
                    }
                }
            }
            .padding()
        }
    }
}

struct TemplateCard: View {
    let template: Template
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(templateGradient)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Color(hex: "#e94560") : Color.clear, lineWidth: 3)
                    )
                
                Text(template.name)
                    .font(.caption)
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
    }
    
    private var templateGradient: LinearGradient {
        // Different gradients for each template
        switch template.id {
        case "T1_studio_softbox":
            return LinearGradient(colors: [.white, Color(hex: "#e0e0e0")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "T2_dark_dramatic":
            return LinearGradient(colors: [Color(hex: "#1a1a2e"), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "T3_outdoor_daylight":
            return LinearGradient(colors: [Color(hex: "#87CEEB"), Color(hex: "#4682B4")], startPoint: .top, endPoint: .bottom)
        case "T4_neon_cyber":
            return LinearGradient(colors: [Color(hex: "#FF00FF"), Color(hex: "#00FFFF")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "T5_minimal_warm":
            return LinearGradient(colors: [Color(hex: "#FFE4C4"), Color(hex: "#DEB887")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "T6_pedestal_spotlight":
            return LinearGradient(colors: [Color(hex: "#2a2a2a"), Color(hex: "#1a1a1a")], startPoint: .top, endPoint: .bottom)
        default:
            return LinearGradient(colors: [.gray], startPoint: .top, endPoint: .bottom)
        }
    }
}

// MARK: - Lighting Controls Tab
struct LightingControlsTab: View {
    @ObservedObject var viewModel: ModelViewerViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ControlSlider(
                    title: "Exposure",
                    value: $viewModel.config.exposure,
                    range: 0...3,
                    icon: "sun.max.fill"
                )
                
                ControlSlider(
                    title: "Environment Intensity",
                    value: $viewModel.config.environmentIntensity,
                    range: 0...2,
                    icon: "globe"
                )
                
                ControlSlider(
                    title: "Key Light Intensity",
                    value: $viewModel.config.keyLightIntensity,
                    range: 0...2,
                    icon: "light.max"
                )
                
                ControlSlider(
                    title: "Shadow Softness",
                    value: $viewModel.config.shadowSoftness,
                    range: 0...1,
                    icon: "shadow"
                )
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                // Material overrides
                Text("Material Overrides")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                ControlSlider(
                    title: "Roughness",
                    value: $viewModel.config.roughnessMultiplier,
                    range: 0.5...2,
                    icon: "circle.grid.cross"
                )
                
                ControlSlider(
                    title: "Metalness",
                    value: $viewModel.config.metalnessMultiplier,
                    range: 0.5...2,
                    icon: "sparkles"
                )
                
                Button {
                    viewModel.resetToDefaults()
                } label: {
                    Text("Reset to Defaults")
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "#e94560"))
                }
                .padding(.top)
            }
            .padding()
        }
    }
}

struct ControlSlider: View {
    let title: String
    @Binding var value: Float
    let range: ClosedRange<Float>
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: "#e94560"))
                Text(title)
                    .foregroundColor(.white)
                Spacer()
                Text(String(format: "%.2f", value))
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Slider(value: $value, in: range)
                .tint(Color(hex: "#e94560"))
        }
    }
}

// MARK: - Ground Controls Tab
struct GroundControlsTab: View {
    @ObservedObject var viewModel: ModelViewerViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Ground toggle
                Toggle(isOn: $viewModel.config.groundEnabled) {
                    HStack {
                        Image(systemName: "square.fill")
                            .foregroundColor(Color(hex: "#e94560"))
                        Text("Show Ground")
                            .foregroundColor(.white)
                    }
                }
                .tint(Color(hex: "#e94560"))
                
                if viewModel.config.groundEnabled {
                    // Ground style
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ground Style")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            StyleButton(
                                title: "Matte",
                                isSelected: viewModel.config.groundStyle == .matte
                            ) {
                                viewModel.config.groundStyle = .matte
                            }
                            
                            StyleButton(
                                title: "Semi-Gloss",
                                isSelected: viewModel.config.groundStyle == .semiGloss
                            ) {
                                viewModel.config.groundStyle = .semiGloss
                            }
                        }
                    }
                    
                    // Ground color
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ground Color")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            ColorButton(
                                title: "Light",
                                color: .white,
                                isSelected: viewModel.config.groundColor == .light
                            ) {
                                viewModel.config.groundColor = .light
                            }
                            
                            ColorButton(
                                title: "Dark",
                                color: Color(hex: "#1a1a1a"),
                                isSelected: viewModel.config.groundColor == .dark
                            ) {
                                viewModel.config.groundColor = .dark
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct StyleButton: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color(hex: "#e94560") : Color.white.opacity(0.1))
                )
        }
    }
}

struct ColorButton: View {
    let title: String
    let color: Color
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color(hex: "#e94560").opacity(0.3) : Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Color(hex: "#e94560") : Color.clear, lineWidth: 2)
                    )
            )
        }
    }
}

// MARK: - Camera Controls Tab
struct CameraControlsTab: View {
    @ObservedObject var viewModel: ModelViewerViewModel
    @State private var showSavePreset = false
    @State private var presetName = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Reset view button
                Button {
                    // TODO: Reset camera to default position
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Reset View")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                // Camera presets
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Camera Presets")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        if viewModel.config.cameraPresets.count < 3 {
                            Button {
                                showSavePreset = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(Color(hex: "#e94560"))
                            }
                        }
                    }
                    
                    Text("Up to 3 presets")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    if viewModel.config.cameraPresets.isEmpty {
                        Text("No presets saved yet")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.4))
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        ForEach(viewModel.config.cameraPresets) { preset in
                            HStack {
                                Button {
                                    // TODO: Apply preset
                                } label: {
                                    HStack {
                                        Image(systemName: "camera.fill")
                                            .foregroundColor(Color(hex: "#e94560"))
                                        Text(preset.name)
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                Spacer()
                                
                                Button {
                                    viewModel.deleteCameraPreset(preset.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red.opacity(0.7))
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()
        }
        .alert("Save Camera Preset", isPresented: $showSavePreset) {
            TextField("Preset Name", text: $presetName)
            Button("Cancel", role: .cancel) {
                presetName = ""
            }
            Button("Save") {
                viewModel.saveCameraPreset(
                    name: presetName.isEmpty ? "Preset \(viewModel.config.cameraPresets.count + 1)" : presetName,
                    position: SIMD3<Float>(0, 1, 3),
                    target: .zero,
                    fov: 60
                )
                presetName = ""
            }
        }
    }
}

#Preview {
    SceneEditorView(project: Project(name: "Test Project"))
}
