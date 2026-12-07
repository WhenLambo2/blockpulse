import BackgroundTasks
import BitcoinKit
import Foundation
import WidgetKit

/// Opportunistic background refresh: iOS wakes the app now and then (how often depends on
/// how much Blockpulse is used), we fetch a fresh snapshot into the shared cache and reload
/// the widgets. Extra freshness on top of the widgets' own timeline reloads, never guaranteed.
enum BackgroundRefresh {
    static let identifier = "nl.arterion.blockpulse.refresh"
    static let interval: TimeInterval = RefreshPolicy.liveInterval

    /// Asks iOS for the next wake. Safe to call repeatedly: a new request replaces the old one.
    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = Date().addingTimeInterval(interval)
        try? BGTaskScheduler.shared.submit(request)
    }

    static func run() async {
        schedule()
        let settings = AppSettings.shared()
        let service = SnapshotService(client: settings.makeClient(), store: SnapshotStore.appGroup())
        let result = await service.load(reuseIfYoungerThan: RefreshPolicy.reuseWindow)
        if result.source == .live {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
