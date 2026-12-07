import SwiftUI
import WidgetKit
import BitcoinKit

enum Theme {
    static let accent = Color(red: 0.969, green: 0.576, blue: 0.102) // #F7931A
    static let up = Color.green
    static let down = Color.red
}

/// Standard background for Home Screen / StandBy widgets (removed automatically in tinted/clear modes).
struct WidgetBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.containerBackground(.fill.tertiary, for: .widget)
    }
}

extension View {
    func blockpulseBackground() -> some View { modifier(WidgetBackground()) }
}

struct WidgetHeader: View {
    let title: String
    let systemImage: String
    /// When set, the data age sits at the trailing end of the header.
    var entry: SnapshotEntry? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Label(title, systemImage: systemImage)
                .font(.caption.bold())
                .foregroundStyle(Theme.accent)
                .widgetAccentable()
                .lineLimit(1)
            if let entry {
                Spacer(minLength: 2)
                FreshnessBadge(entry: entry)
            }
        }
    }
}

/// Age of the shown data, for Home Screen widgets: "↻ 4m" (fresh), orange "🕓 25m" (aging),
/// "🕓! 14:05" (stale, time of the data). Never animates, so a ticking age doesn't look like new data.
struct FreshnessBadge: View {
    let entry: SnapshotEntry

    var body: some View {
        if let snapshot = entry.snapshot {
            let date = snapshot.dataDate
            HStack(spacing: 2) {
                switch entry.freshness {
                case .fresh:
                    Image(systemName: "arrow.clockwise")
                    Text(Format.compactAge(date, now: entry.date))
                case .aging:
                    Image(systemName: "clock")
                    Text(Format.compactAge(date, now: entry.date))
                case .stale:
                    Image(systemName: "clock.badge.exclamationmark")
                    Text(date, format: .dateTime.hour().minute())
                }
            }
            .font(.caption2.monospacedDigit())
            .foregroundStyle(entry.freshness == .aging ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.secondary))
            .lineLimit(1)
            .fixedSize()
            .contentTransition(.identity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText(date))
        }
    }

    private func accessibilityText(_ date: Date) -> String {
        entry.isStale
            ? "Data as of \(date.formatted(date: .omitted, time: .shortened))"
            : "Updated \(Format.minutesAgo(date, now: entry.date))"
    }
}

extension View {
    /// Dims a value once the data is stale (over an hour old).
    func staleDimmed(_ entry: SnapshotEntry) -> some View {
        opacity(entry.isStale ? 0.45 : 1)
    }
}

struct NoDataView: View {
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "bitcoinsign.circle")
                .font(.title2)
                .foregroundStyle(Theme.accent)
                .widgetAccentable()
            Text("No data yet").font(.caption.bold())
            Text("Open Blockpulse").font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ChangeText: View {
    let percent: Double?

    var body: some View {
        if let percent {
            Text(Format.signedPercent(percent))
                .foregroundStyle(percent >= 0 ? Theme.up : Theme.down)
        } else {
            Text("—").foregroundStyle(.secondary)
        }
    }
}

struct BlockRow: View {
    let block: BlockSummary

    var body: some View {
        HStack(spacing: 6) {
            Text(Format.blockHeight(block.height)).monospacedDigit().bold()
            Spacer(minLength: 4)
            Text("\(Format.compactCount(block.txCount)) tx").foregroundStyle(.secondary)
            if let fee = block.medianFee {
                Text("~\(Format.feeRateNumber(fee))").foregroundStyle(.secondary)
            }
        }
        .font(.caption2)
        .lineLimit(1)
    }
}

struct FeeGrid: View {
    let fees: RecommendedFees

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 2) {
            row("Fast", fees.fastestFee)
            row("30 min", fees.halfHourFee)
            row("1 hour", fees.hourFee)
            row("Economy", fees.economyFee)
        }
        .font(.caption)
    }

    private func row(_ label: String, _ value: Double) -> some View {
        GridRow {
            Text(label).foregroundStyle(.secondary)
            Text(Format.feeRateNumber(value)).bold().monospacedDigit()
        }
    }
}
