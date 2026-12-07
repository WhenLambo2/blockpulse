import Foundation
import WidgetKit
import BitcoinKit

struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: BitcoinSnapshot?
    let source: SnapshotResult.Source
    let currency: Currency
    var metric: LockMetric = .price

    /// How current the shown data is at this entry's date (see RefreshPolicy.freshness).
    var freshness: Freshness { snapshot?.freshness(now: date) ?? .fresh }
    var isStale: Bool { freshness == .stale }

    static func preview(
        _ snapshot: BitcoinSnapshot? = .sample(),
        source: SnapshotResult.Source = .live,
        currency: Currency = .eur,
        metric: LockMetric = .price,
        date: Date = .now
    ) -> SnapshotEntry {
        SnapshotEntry(date: date, snapshot: snapshot, source: source, currency: currency, metric: metric)
    }

    /// Cached snapshot fetched 25 minutes ago: renders the highlighted age.
    static var agingPreview: SnapshotEntry {
        preview(.sample(fetchedAt: .now.addingTimeInterval(-25 * 60)), source: .cache)
    }

    /// Cached snapshot fetched two hours ago: renders dimmed values and "as of".
    static var stalePreview: SnapshotEntry {
        preview(.sample(fetchedAt: .now.addingTimeInterval(-2 * 3600)), source: .cache)
    }

    static var emptyPreview: SnapshotEntry { preview(nil, source: .none) }
}
