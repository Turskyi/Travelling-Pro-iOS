import SwiftUI
import WidgetKit

private struct TravelProgressEntry: TimelineEntry {
    let date: Date
    let visitedCount: Int
    let countryCount: Int
    let latestCountry: String
    let latestFlag: String
    let visitedFlags: [String]
    let hasSharedData: Bool
}

private struct TravelProgressProvider: TimelineProvider {
    private let defaults = UserDefaults(suiteName: "group.io.github.turskyi.Travelling")

    func placeholder(in context: Context) -> TravelProgressEntry {
        TravelProgressEntry(
            date: .now,
            visitedCount: 5,
            countryCount: 261,
            latestCountry: "Canada",
            latestFlag: "🇨🇦",
            visitedFlags: ["🇨🇦", "🇺🇸", "🇯🇵", "🇫🇷", "🇮🇹"],
            hasSharedData: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TravelProgressEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TravelProgressEntry>) -> Void) {
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry()], policy: .after(nextUpdate)))
    }

    private func entry() -> TravelProgressEntry {
        let visitedCount = defaults?.integer(forKey: "visitedCount") ?? 0
        let countryCount = defaults?.integer(forKey: "countryCount") ?? 0
        let latestCountry = defaults?.string(forKey: "latestCountry") ?? ""
        let latestFlag = defaults?.string(forKey: "latestFlag") ?? ""
        var visitedFlags = defaults?.stringArray(forKey: "visitedFlags") ?? []
        if visitedFlags.isEmpty && !latestFlag.isEmpty {
            visitedFlags = [latestFlag]
        }
        let hasSharedData = defaults?.object(forKey: "countryCount") != nil

        return TravelProgressEntry(
            date: .now,
            visitedCount: visitedCount,
            countryCount: countryCount,
            latestCountry: latestCountry,
            latestFlag: latestFlag,
            visitedFlags: visitedFlags,
            hasSharedData: hasSharedData
        )
    }
}

private struct TravelProgressWidgetView: View {
    let entry: TravelProgressEntry
    @Environment(\.widgetFamily) private var family

    private var flagFontSize: CGFloat {
        let count = entry.visitedFlags.count
        switch family {
        case .systemLarge, .systemExtraLarge:
            if count > 150 { return 11 }
            if count > 80 { return 13 }
            return 16
        case .systemMedium:
            if count > 40 { return 12 }
            return 14
        default: // .systemSmall
            if count > 15 { return 12 }
            return 14
        }
    }

    private var gridMinimumWidth: CGFloat {
        flagFontSize + 4
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "airplane")
                    .foregroundStyle(.cyan)
                Text("TRAVELLING")
                    .font(.caption2.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
            }
            if entry.hasSharedData {
                Text("\(entry.visitedCount) / \(entry.countryCount)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text("countries visited")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if entry.visitedCount == 1 || entry.visitedFlags.count == 1 {
                    if !entry.latestCountry.isEmpty {
                        HStack(spacing: 6) {
                            Text(entry.latestFlag)
                            Text(entry.latestCountry)
                                .font(.caption.weight(.medium))
                                .lineLimit(1)
                        }
                    }
                } else if entry.visitedFlags.count > 1 {
                    let columns = [GridItem(.adaptive(minimum: gridMinimumWidth), spacing: 2)]
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 2) {
                        ForEach(Array(entry.visitedFlags.enumerated()), id: \.offset) { _, flag in
                            Text(flag)
                                .font(.system(size: flagFontSize))
                        }
                    }
                }

                if family != .systemSmall {
                    ProgressView(
                        value: Double(entry.visitedCount),
                        total: Double(max(entry.countryCount, 1))
                    )
                    .tint(.cyan)
                }
            } else {
                Text("Open Travelling to refresh your progress.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .containerBackground(.background, for: .widget)
    }
}

private struct TravelProgressWidget: Widget {
    let kind = "TravelProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TravelProgressProvider()) { entry in
            TravelProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("Travel progress")
        .description("See how many countries you've visited.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct TravellingWidgetBundle: WidgetBundle {
    var body: some Widget {
        TravelProgressWidget()
    }
}
