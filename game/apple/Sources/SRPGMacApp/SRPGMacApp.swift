import SwiftUI
import SRPGGameShell

@main
struct SRPGMacApp: App {
    @StateObject private var model = AppShellModel.preview

    var body: some Scene {
        WindowGroup("Cleanroom SRPG Engine") {
            AppShellRootView(model: model)
        }
    }
}

