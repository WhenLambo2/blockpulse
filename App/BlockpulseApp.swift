import SwiftUI
import UIKit
import BitcoinKit

@main
struct BlockpulseApp: App {
    @AppStorage(AppPreferences.Keys.appearance) private var appearanceRaw = Appearance.dark.rawValue
    /// Launch argument `-selectedTab charts` (or `explore`, `settings`) opens that tab (used for CI screenshots).
    @AppStorage("selectedTab") private var selectedTab = "pulse"
    @State private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    private var appearance: Appearance { Appearance(rawValue: appearanceRaw) ?? .dark }

    init() {
        _ = DemoMode.launchedAt
        DemoMode.applyLaunchOptions()
    }

    /// Every tap on a tab goes through here, including taps on the tab that is already open,
    /// which is how the Blockpulse tab counts taps for the easter egg.
    private var tabSelection: Binding<String> {
        Binding(
            get: { selectedTab },
            set: { tab in
                if tab == "pulse" { appState.registerHomeTabTap() }
                selectedTab = tab
            }
        )
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: tabSelection) {
                PulseView()
                    .tabItem { Label("Blockpulse", systemImage: "waveform.path.ecg") }
                    .tag("pulse")
                ExploreView()
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    .tag("explore")
                ChartsView()
                    .tabItem { Label("Charts", systemImage: "chart.xyaxis.line") }
                    .tag("charts")
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape") }
                    .tag("settings")
            }
            .tint(Theme.orange)
            .environment(appState)
            .preferredColorScheme(appearance.colorScheme)
            // preferredColorScheme(nil) doesn't hand control back to the system once a fixed
            // scheme was set, so the window's style is set directly as well.
            .onAppear { applyToWindows(appearance) }
            // blockpulse://tx/…, /block/…, /address/… open on the Search tab.
            .onOpenURL { url in
                if let route = ExploreRoute(url: url) { appState.open(route) }
            }
            // CI screenshots: `-openLink blockpulse://tx/…` opens that page on launch.
            .task {
                if let link = UserDefaults.standard.string(forKey: "openLink"),
                   let url = URL(string: link), let route = ExploreRoute(url: url) {
                    appState.open(route)
                }
            }
            .onChange(of: appState.requestedTab) { _, tab in
                guard let tab else { return }
                selectedTab = tab
                appState.requestedTab = nil
            }
            .onChange(of: appearanceRaw) { _, _ in applyToWindows(appearance) }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { BackgroundRefresh.schedule() }
        }
        .backgroundTask(.appRefresh(BackgroundRefresh.identifier)) {
            await BackgroundRefresh.run()
        }
    }

    private func applyToWindows(_ appearance: Appearance) {
        let style: UIUserInterfaceStyle = switch appearance {
        case .dark: .dark
        case .light: .light
        case .system: .unspecified
        }
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows { window.overrideUserInterfaceStyle = style }
        }
    }
}
