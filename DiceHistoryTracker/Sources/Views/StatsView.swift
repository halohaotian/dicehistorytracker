import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var diceStore: DiceStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                if diceStore.currentSession.rolls.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            summaryCards

                            distributionChart

                            diceTypeBreakdown
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.5))

            Text("No Statistics Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.gray)

            Text("Roll some dice to see your statistics")
                .font(.subheadline)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    private var summaryCards: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Total Rolls",
                value: "\(diceStore.totalRolls)",
                icon: "dice.fill",
                color: .blue
            )

            StatCard(
                title: "Average",
                value: String(format: "%.1f", diceStore.averageResult),
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )

            StatCard(
                title: "Critical Success",
                value: "\(diceStore.criticalSuccesses)",
                icon: "star.fill",
                color: .yellow
            )

            StatCard(
                title: "Critical Fail",
                value: "\(diceStore.criticalFailures)",
                icon: "xmark.circle.fill",
                color: .red
            )
        }
    }

    private var distributionChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Result Distribution")
                .font(.headline)
                .foregroundColor(.white)

            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(rollDistributionData, id: \.range) { item in
                        BarMark(
                            x: .value("Range", item.range),
                            y: .value("Count", item.count)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                    }
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
            } else {
                SimpleDistributionView(data: rollDistributionData)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "16213e"))
        )
    }

    private var rollDistributionData: [RollDistributionItem] {
        let results = diceStore.currentSession.rolls.map { $0.result }
        guard !results.isEmpty else { return [] }

        let maxValue = results.max() ?? 20
        let minValue = results.min() ?? 1
        let range = maxValue - minValue

        if range <= 10 {
            return (minValue...maxValue).map { value in
                RollDistributionItem(
                    range: "\(value)",
                    count: results.filter { $0 == value }.count
                )
            }
        } else {
            let bucketSize = Swift.max(range / 5, 1)
            var buckets: [String: Int] = [:]

            var currentValue = minValue
            while currentValue <= maxValue {
                let endValue = Swift.min(currentValue + bucketSize - 1, maxValue)
                let key = "\(currentValue)-\(endValue)"
                buckets[key] = results.filter { $0 >= currentValue && $0 <= endValue }.count
                currentValue += bucketSize
            }

            return buckets.map { RollDistributionItem(range: $0.key, count: $0.value) }
                .sorted { $0.range < $1.range }
        }
    }

    private var diceTypeBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dice Type Breakdown")
                .font(.headline)
                .foregroundColor(.white)

            ForEach(diceTypeCounts, id: \.diceType) { item in
                HStack {
                    Text(item.diceType.emoji)
                        .font(.title2)

                    Text(item.diceType.displayName)
                        .foregroundColor(.white)

                    Spacer()

                    Text("\(item.count)")
                        .fontWeight(.semibold)
                        .foregroundColor(.purple)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: "1a1a2e"))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "16213e"))
        )
    }

    private var diceTypeCounts: [(diceType: DiceType, count: Int)] {
        var counts: [DiceType: Int] = [:]
        for roll in diceStore.currentSession.rolls {
            counts[roll.diceType, default: 0] += roll.rollCount
        }
        return counts.map { ($0.key, $0.value) }
            .sorted { $0.count > $1.count }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }

            HStack {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
            }

            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "16213e"))
        )
    }
}

struct RollDistributionItem {
    let range: String
    let count: Int
}

struct SimpleDistributionView: View {
    let data: [RollDistributionItem]

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(data, id: \.range) { item in
                VStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(height: max(CGFloat(item.count) * 10, 10))

                    Text(item.range)
                        .font(.system(size: 8))
                        .foregroundColor(.gray)
                }
            }
        }
        .frame(height: 150)
    }
}
