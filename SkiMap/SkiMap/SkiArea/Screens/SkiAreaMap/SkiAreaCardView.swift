import SwiftUI

struct SkiAreaCardView: View {
    let skiArea: SkiArea.Item
    var weather: SkiArea.Weather?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let url = skiArea.websites.first.flatMap(URL.init(string:)) {
                    WebsiteThumbnailView(url: url)
                        .padding(.horizontal, -16)
                        .padding(.top, -16)
                }
                header
                if let location = locationText {
                    Label(location, systemImage: "mappin")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if let weather {
                    weatherSection(weather)
                }
                activitiesRow
                if let stats = skiArea.statistics {
                    statsSection(stats)
                }
                if let url = skiArea.websites.first.flatMap(URL.init(string:)) {
                    Link(destination: url) {
                        Label("Website", systemImage: "safari")
                    }
                    .font(.subheadline)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(skiArea.name ?? "Unknown Ski Area")
                .font(.title2.bold())
            Spacer()
            if let status = skiArea.status {
                Text(status.capitalized)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(status).opacity(0.15))
                    .foregroundStyle(statusColor(status))
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Location

    private var locationText: String? {
        guard let place = skiArea.places.first,
              let en = place.localized?.en else { return nil }
        return [en.locality, en.region, en.country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }

    // MARK: - Activities

    @ViewBuilder
    private var activitiesRow: some View {
        HStack(spacing: 12) {
            ForEach(skiArea.activities, id: \.self) { activity in
                Label(
                    activity.capitalized,
                    systemImage: activityIcon(activity)
                )
                .font(.subheadline)
            }
        }
    }

    // MARK: - Weather

    @ViewBuilder
    private func weatherSection(_ weather: SkiArea.Weather) -> some View {
        HStack(spacing: 16) {
            Label {
                HStack(spacing: 4) {
                    Text(weather.weatherDescription)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text("\(Int(weather.temperature))°C")
                        .fontWeight(.medium)
                }
            } icon: {
                Image(systemName: weather.weatherIcon)
            }
            Spacer()
            Label("\(Int(weather.snowDepthCentimeters)) cm", systemImage: "snowflake")
        }
        .font(.subheadline)
    }

    // MARK: - Statistics

    @ViewBuilder
    private func statsSection(_ stats: SkiArea.Statistics) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let min = stats.minElevation, let max = stats.maxElevation {
                elevationRow(min: min, max: max)
            }
            if let runs = stats.runs?.byActivity?.values.first {
                runsRow(runs)
            }
            if let lifts = stats.lifts {
                liftsRow(lifts)
            }
        }
    }

    @ViewBuilder
    private func elevationRow(min: Double, max: Double) -> some View {
        Label {
            Text("\(Int(min)) – \(Int(max)) m")
                .font(.subheadline)
        } icon: {
            Image(systemName: "mountain.2")
        }
    }

    @ViewBuilder
    private func runsRow(_ activity: SkiArea.ActivityRuns) -> some View {
        let difficulties = activity.byDifficulty ?? [:]
        let totalRuns = difficulties.values.compactMap(\.count).reduce(0, +)
        if totalRuns > 0 {
        Label {
            HStack(spacing: 8) {
                Text("\(totalRuns) runs")
                    .font(.subheadline)
                ForEach(difficultyOrder, id: \.self) { key in
                    if let count = difficulties[key]?.count, count > 0 {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(difficultyColor(key))
                                .frame(width: 8, height: 8)
                            Text("\(count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        } icon: {
            Image(systemName: "figure.skiing.downhill")
        }
        }
    }

    @ViewBuilder
    private func liftsRow(_ lifts: SkiArea.LiftStatistics) -> some View {
        let totalLifts = lifts.byType?.values.compactMap(\.count).reduce(0, +) ?? 0
        if totalLifts > 0 {
            Label("\(totalLifts) lifts", systemImage: "cablecar")
                .font(.subheadline)
        }
    }

    // MARK: - Helpers

    private func statusColor(_ status: String) -> Color {
        switch status {
        case "operating": .green
        case "abandoned": .red
        default: .secondary
        }
    }

    private func activityIcon(_ activity: String) -> String {
        switch activity {
        case "downhill": "figure.skiing.downhill"
        case "nordic": "figure.skiing.crosscountry"
        default: "snowflake"
        }
    }

    private var difficultyOrder: [String] {
        ["novice", "easy", "intermediate", "advanced", "expert", "other"]
    }

    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty {
        case "novice": .green
        case "easy": .green
        case "intermediate": .blue
        case "advanced": .red
        case "expert": .black
        default: .gray
        }
    }
}
