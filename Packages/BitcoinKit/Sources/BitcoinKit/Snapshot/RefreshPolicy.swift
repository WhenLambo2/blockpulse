import Foundation

/// How current the data on a widget is, from the age of `BitcoinSnapshot.dataDate`.
public enum Freshness: Sendable, Equatable {
    /// Under `RefreshPolicy.agingAfter`: shown normally with its age.
    case fresh
    /// Between `agingAfter` and `staleAfter`: age highlighted.
    case aging
    /// Over `staleAfter`: values dimmed, "as of HH:mm" instead of an age.
    case stale
}

public enum RefreshPolicy {
    /// What widgets ask WidgetKit for after a clean fetch. iOS grants a widget roughly
    /// 40 to 70 reloads a day, so in practice this lands every 15 to 60 minutes.
    public static let liveInterval: TimeInterval = 15 * 60
    /// Retry bounds after a failed or partial fetch (backs off with the age of the data).
    public static let minRetryInterval: TimeInterval = 5 * 60
    public static let maxRetryInterval: TimeInterval = 30 * 60
    /// Kept for the cache fill window and the app's freshness dot.
    public static let staleThreshold: TimeInterval = 30 * 60
    /// Widget freshness tiers.
    public static let agingAfter: TimeInterval = 15 * 60
    public static let staleAfter: TimeInterval = 60 * 60
    /// Several widgets reloading together share one network refresh within this window.
    public static let reuseWindow: TimeInterval = 60

    public static func freshness(of dataDate: Date, now: Date) -> Freshness {
        let age = now.timeIntervalSince(dataDate)
        if age > staleAfter { return .stale }
        if age > agingAfter { return .aging }
        return .fresh
    }

    /// Live cadence after a clean fetch. Otherwise retry sooner, but back off as the data
    /// gets older (half its age, 5 to 30 minutes) so failures don't use up the daily budget.
    public static func nextReload(for result: SnapshotResult, now: Date) -> Date {
        if result.source == .live && result.error == nil {
            return now.addingTimeInterval(liveInterval)
        }
        let age = result.snapshot.map { max(0, now.timeIntervalSince($0.dataDate)) } ?? 0
        let wait = min(max(age / 2, minRetryInterval), maxRetryInterval)
        return now.addingTimeInterval(wait)
    }

    /// Timeline entry dates: now, one per minute so the age label stays true between
    /// reloads (WidgetKit often defers them), and the moments the data turns aging and stale.
    /// Stops at the stale moment: from then on the label is a fixed "as of HH:mm".
    public static func entryDates(now: Date, dataDate: Date?) -> [Date] {
        guard let dataDate else { return [now] }
        let agingAt = dataDate.addingTimeInterval(agingAfter + 1)
        let staleAt = dataDate.addingTimeInterval(staleAfter + 1)
        var dates: Set<Date> = [now]
        if agingAt > now { dates.insert(agingAt) }
        if staleAt > now { dates.insert(staleAt) }
        // Minute marks aligned to the data's age, so "4m" turns into "5m" on time.
        let elapsed = max(0, now.timeIntervalSince(dataDate))
        var next = dataDate.addingTimeInterval((floor(elapsed / 60) + 1) * 60)
        while next < staleAt && dates.count < 64 {
            dates.insert(next)
            next = next.addingTimeInterval(60)
        }
        return dates.sorted()
    }
}
