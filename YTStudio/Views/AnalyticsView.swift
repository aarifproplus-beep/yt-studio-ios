import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Time range selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(TimeRange.allCases) { range in
                            FilterChip(title: range.rawValue, isSelected: vm.selectedTimeRange == range) {
                                vm.selectedTimeRange = range
                            }
                        }
                    }
                }

                // Realtime views card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Realtime")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(vm.theme.textPrimary)
                            Text("Last 48 hours")
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textSecondary)
                        }
                        Spacer()
                        HStack(spacing: 6) {
                            Circle()
                                .fill(StudioTheme.greenLight)
                                .frame(width: 8, height: 8)
                            Text("Updating live")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(StudioTheme.greenLight)
                        }
                    }

                    Text("8,420")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)

                    // Simple SwiftUI Bar Chart (compatible with iOS 16+)
                    HStack(alignment: .bottom, spacing: 4) {
                        let maxVal = vm.realtimeBars.map(\.views).max() ?? 1
                        ForEach(vm.realtimeBars) { bar in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(StudioTheme.blueLight)
                                .frame(maxWidth: .infinity)
                                .frame(height: max(6, CGFloat(bar.views / maxVal) * 80))
                        }
                    }
                    .frame(height: 84)
                }
                .padding(16)
                .background(vm.theme.card)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(vm.theme.border, lineWidth: 1)
                )

                // Key metrics breakdown
                Text("Key metrics")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(vm.theme.textPrimary)

                ForEach(vm.analyticsMetrics) { metric in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(metric.title)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(vm.theme.textPrimary)
                            Text(metric.subtitle)
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textSecondary)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            Text(metric.value)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            TrendBadge(trend: metric.trend)
                        }
                    }
                    .padding(14)
                    .background(vm.theme.card)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(vm.theme.border, lineWidth: 1)
                    )
                }

                // Top content
                Text("Top content")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(vm.theme.textPrimary)

                ForEach(vm.videos.sorted(by: { $0.views > $1.views }).prefix(3)) { video in
                    HStack {
                        Text(video.title)
                            .font(.system(size: 13))
                            .foregroundColor(vm.theme.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text(vm.formatCount(video.views))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(vm.theme.textSecondary)
                    }
                    .padding(12)
                    .background(vm.theme.card)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(vm.theme.border, lineWidth: 1)
                    )
                }
            }
            .padding(16)
        }
    }
}
