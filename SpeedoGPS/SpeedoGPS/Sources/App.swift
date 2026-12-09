import SwiftUI

@main
struct SpeedoApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var service = SpeedService()
    @StateObject private var store = TrackStore()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .environmentObject(service)
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .onAppear { service.start(); settings.applyIdleTimer() }
                .onChange(of: phase) { p in
                    if p == .active { service.start(); settings.applyIdleTimer() }
                }
        }
    }
}
