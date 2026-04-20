import SwiftUI
import SRPGCore
#if canImport(MetalKit)
import MetalKit
#endif

public enum AppRoute: String, CaseIterable, Identifiable, Sendable {
    case title
    case campaignSelect
    case battle
    case dialogue
    case intermission
    case saveLoad

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .title:
            return "Title"
        case .campaignSelect:
            return "Campaign"
        case .battle:
            return "Battle"
        case .dialogue:
            return "Dialogue"
        case .intermission:
            return "Intermission"
        case .saveLoad:
            return "Save/Load"
        }
    }
}

@MainActor
public final class AppShellModel: ObservableObject {
    @Published public var route: AppRoute
    @Published public var scenarioTitle: String
    @Published public var statusLine: String

    public init(
        route: AppRoute = .title,
        scenarioTitle: String = "Border Watch At Dawn",
        statusLine: String = "Bootstrap shell ready"
    ) {
        self.route = route
        self.scenarioTitle = scenarioTitle
        self.statusLine = statusLine
    }

    public func navigate(to route: AppRoute) {
        self.route = route
        self.statusLine = "Showing \(route.title) shell"
    }

    public static var preview: AppShellModel {
        AppShellModel()
    }
}

public struct AppShellRootView: View {
    @ObservedObject private var model: AppShellModel

    public init(model: AppShellModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Cleanroom SRPG Engine")
                .font(.largeTitle.weight(.bold))
            Text("Swift-native tactical RPG shell")
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(AppRoute.allCases) { route in
                    Button(route.title) {
                        model.navigate(to: route)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(route == model.route ? .blue : .gray)
                }
            }

            GroupBox {
                routeCard
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            } label: {
                Text(model.route.title)
            }

            Text(model.statusLine)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(minWidth: 900, minHeight: 620)
    }

    @ViewBuilder
    private var routeCard: some View {
        switch model.route {
        case .title:
            Text("Title screen shell with entry points for continue, new campaign, settings, and legal notices.")
        case .campaignSelect:
            Text("Campaign selection shell for original campaigns and sample validation scenarios.")
        case .battle:
            VStack(alignment: .leading, spacing: 12) {
                Text(model.scenarioTitle)
                    .font(.title3.weight(.semibold))
                BattleViewportPlaceholder()
            }
        case .dialogue:
            Text("Dialogue shell reserved for pre-battle, mid-battle, and post-battle event presentation.")
        case .intermission:
            Text("Intermission shell for party setup, equipment, shops, roster, and save checkpoints.")
        case .saveLoad:
            Text("Save/load shell reserved for local slots, cloud compare, and diagnostics.")
        }
    }
}

public struct BattleViewportPlaceholder: View {
    public init() {}

    public var body: some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(
                LinearGradient(
                    colors: [Color.blue.opacity(0.18), Color.green.opacity(0.12)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MetalKit-ready battle viewport")
                        .font(.headline)
                    Text("Reserved for tile grid rendering, cursor focus, overlays, and combat feedback.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .frame(height: 320)
    }
}

