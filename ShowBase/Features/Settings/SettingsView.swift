import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showSignOutAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0f0f1a")
                    .ignoresSafeArea()
                
                List {
                    // User section
                    Section {
                        HStack(spacing: 16) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color(hex: "#e94560"))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(authManager.currentUser?.fullName ?? "User")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                if let email = authManager.currentUser?.email {
                                    Text(email)
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                    
                    // App section
                    Section("App") {
                        SettingsRow(icon: "cube.fill", title: "Quality Settings", color: .blue)
                        SettingsRow(icon: "bell.fill", title: "Notifications", color: .orange)
                        SettingsRow(icon: "icloud.fill", title: "Storage", color: .purple)
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                    
                    // Support section
                    Section("Support") {
                        SettingsRow(icon: "questionmark.circle.fill", title: "Help Center", color: .green)
                        SettingsRow(icon: "envelope.fill", title: "Contact Us", color: .cyan)
                        SettingsRow(icon: "doc.text.fill", title: "Privacy Policy", color: .gray)
                        SettingsRow(icon: "doc.fill", title: "Terms of Service", color: .gray)
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                    
                    // Sign out
                    Section {
                        Button {
                            showSignOutAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .foregroundColor(.red)
                                Text("Sign Out")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                    
                    // Version
                    Section {
                        HStack {
                            Text("Version")
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authManager.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(color)
                .cornerRadius(8)
            
            Text(title)
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.4))
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthManager())
}
