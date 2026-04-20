import SwiftUI
import SRPGGameShell

@main
struct CleanroomSRPGiOSApp: App {
    @StateObject private var model = AppShellModel.preview

    var body: some Scene {
        WindowGroup {
            AppShellRootView(model: model)
        }
    }
}

