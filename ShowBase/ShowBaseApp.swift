import SwiftUI

@main
struct ShowBaseApp: App {
    @StateObject private var authManager = AuthManager()
    @StateObject private var projectsManager = ProjectsManager()
    
    var body: some Scene {
        WindowGroup {
            // ContentView()
            //     .environmentObject(authManager)
            //     .environmentObject(projectsManager)
            GridEditorView()
        }
    }
}
