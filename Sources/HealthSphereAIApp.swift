import SwiftUI
import FirebaseCore

@main
struct HealthSphereAIApp: App {
    init() {
        // Firebase configuration is optional during the first UI-only build.
        // Add GoogleService-Info.plist locally or inject it securely in CI.
        if Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil {
            FirebaseApp.configure()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(.light)
        }
    }
}
