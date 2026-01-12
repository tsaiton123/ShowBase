import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "#1a1a2e"),
                    Color(hex: "#16213e"),
                    Color(hex: "#0f3460")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo and branding
                VStack(spacing: 16) {
                    Image(systemName: "cube.transparent.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#e94560"), Color(hex: "#ff6b6b")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(hex: "#e94560").opacity(0.5), radius: 20, x: 0, y: 10)
                    
                    Text("ShowBase")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("3D Product Showcase")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                // Feature highlights
                VStack(spacing: 16) {
                    FeatureRow(icon: "cube.fill", title: "Upload 3D Models", subtitle: "GLB format supported")
                    FeatureRow(icon: "paintpalette.fill", title: "Premium Templates", subtitle: "6 studio-quality presets")
                    FeatureRow(icon: "link", title: "Share Anywhere", subtitle: "Web viewer for everyone")
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Sign in button
                VStack(spacing: 16) {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        switch result {
                        case .success(let authorization):
                            Task {
                                await authManager.signInWithApple(authorization: authorization)
                            }
                        case .failure(let error):
                            print("Sign in with Apple failed: \(error)")
                        }
                    }
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(height: 54)
                    .cornerRadius(12)
                    .padding(.horizontal, 32)
                    
                    Button {
                        authManager.signInAsGuest()
                    } label: {
                        Text("Continue as Guest")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 8)
                    
                    if authManager.isLoading {
                        ProgressView()
                            .tint(.white)
                    }
                    
                    if let error = authManager.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                
                Spacer()
                    .frame(height: 40)
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(hex: "#e94560"))
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
        }
    }
}

#Preview {
    AuthenticationView()
        .environmentObject(AuthManager())
}
