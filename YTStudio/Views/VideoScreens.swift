import SwiftUI
import UIKit

struct VideoDetailsScreen: View {
    @EnvironmentObject var vm: StudioViewModel
    let video: VideoItem

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack(alignment: .bottomTrailing) {
                        VideoThumbnailView(video: video, width: UIScreen.main.bounds.width - 32, height: 205, cornerRadius: 12)
                        Text(video.durationText)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.75))
                            .cornerRadius(6)
                            .padding(10)
                    }
                    .onTapGesture { vm.showVideoPlayerPreview = video }

                    Text(video.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)

                    HStack(spacing: 12) {
                        Label(video.visibility.rawValue, systemImage: "globe")
                        Label(video.monetization.rawValue, systemImage: "dollarsign.circle.fill")
                            .foregroundColor(video.monetization == .monetized ? StudioTheme.greenLight : .secondary)
                        Spacer()
                        Text(video.publishDate).foregroundColor(vm.theme.textSecondary)
                    }
                    .font(.system(size: 12.5))
                    .foregroundColor(vm.theme.textSecondary)

                    // Performance quick stats
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Video performance")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            Spacer()
                            Button("View more") { vm.openVideoAnalytics(video, initialTab: 0) }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(vm.theme.accentBlue)
                        }
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            miniStat("Views", FormatUtils.formatCompact(video.views), video.viewsTrend)
                            miniStat("CTR", String(format: "%.1f%%", video.ctrPercent), video.ctrTrend)
                            miniStat("Avg duration", video.avgViewDuration, video.durationTrend)
                            miniStat("Ranking", "\(video.rankingInTen) of 10", .none)
                        }
                    }
                    .padding(14)
                    .background(vm.theme.card)
                    .cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description").font(.system(size: 15, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                        Text(video.description.isEmpty ? "No description" : video.description)
                            .font(.system(size: 13.5))
                            .foregroundColor(vm.theme.textSecondary)
                    }

                    if !video.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(video.tags, id: \.self) { t in
                                    Text("#\(t)").font(.system(size: 12)).foregroundColor(vm.theme.accentBlue)
                                        .padding(.horizontal, 10).padding(.vertical, 5)
                                        .background(vm.theme.blueContainer).cornerRadius(14)
                                }
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button { vm.openEditVideo(video) } label: {
                            Label("Edit", systemImage: "pencil")
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(vm.theme.surfaceVariant).cornerRadius(24)
                                .foregroundColor(vm.theme.textPrimary)
                        }
                        if let url = URL(string: video.resolvedYoutubeUrl()) {
                            Link(destination: url) {
                                Label("YouTube", systemImage: "play.rectangle.fill")
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(StudioTheme.red).cornerRadius(24)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .font(.system(size: 14, weight: .semibold))
                }
                .padding(16)
            }
            .background(vm.theme.background)
            .navigationTitle("Video details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { vm.selectedVideoForDetails = nil } label: {
                        Image(systemName: "arrow.left").foregroundColor(vm.theme.textPrimary)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { vm.openEditVideo(video) } label: {
                        Image(systemName: "pencil").foregroundColor(vm.theme.textPrimary)
                    }
                }
            }
        }
    }

    private func miniStat(_ label: String, _ value: String, _ trend: MetricTrend) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.system(size: 11.5)).foregroundColor(vm.theme.textSecondary)
            HStack(spacing: 6) {
                Text(value).font(.system(size: 17, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                MetricTrendBadge(trend: trend, size: 15)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(vm.theme.surfaceVariant)
        .cornerRadius(10)
    }
}

struct VideoAnalyticsScreen: View {
    @EnvironmentObject var vm: StudioViewModel
    let video: VideoItem
    @State private var selectedTab: Int

    init(video: VideoItem, initialTab: Int = 0) {
        self.video = video
        self._selectedTab = State(initialValue: initialTab)
    }

    private var tabs: [String] {
        vm.currentChannel.isMonetized ? ["Overview", "Reach", "Engagement", "Audience", "Revenue"] : ["Overview", "Reach", "Engagement", "Audience"]
    }

    var body: some View {
        let data = vm.buildVideoAnalytics(for: video)
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(tabs.indices, id: \.self) { i in
                            let sel = selectedTab == i
                            Button { selectedTab = i } label: {
                                VStack(spacing: 8) {
                                    Text(tabs[i]).font(.system(size: 14, weight: sel ? .bold : .regular))
                                        .foregroundColor(sel ? vm.theme.textPrimary : vm.theme.textSecondary)
                                    Rectangle().fill(sel ? vm.theme.textPrimary : .clear).frame(height: 2.5)
                                }
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
                .background(vm.theme.surface)
                .overlay(Rectangle().frame(height: 0.6).foregroundColor(vm.theme.divider), alignment: .bottom)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            VideoThumbnailView(video: video, width: 84, height: 48, cornerRadius: 6)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(video.title).font(.system(size: 14, weight: .semibold)).foregroundColor(vm.theme.textPrimary).lineLimit(2)
                                Text("Published \(video.publishDate)").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
                            }
                        }

                        switch tabs[min(selectedTab, tabs.count - 1)] {
                        case "Reach":
                            metricCard("Impressions", FormatUtils.formatCompact(data.impressions), points: data.viewsPoints, color: StudioTheme.blueLight)
                            metricCard("Impressions CTR", String(format: "%.1f%%", data.impressionsCtr), points: data.watchTimePoints, color: StudioTheme.blueLight)
                        case "Engagement":
                            metricCard("Watch time (hours)", FormatUtils.formatWatchTime(data.watchTimeHours), points: data.watchTimePoints, color: StudioTheme.blueLight)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Audience retention").font(.system(size: 16, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                                Text("\(data.retentionAt30s)% still watching at 0:30").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
                                StudioRetentionChart(points: data.retentionCurvePoints, isDark: vm.isDarkMode)
                            }
                            .padding(14).background(vm.theme.card).cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
                        case "Audience":
                            metricCard("Unique viewers", FormatUtils.formatCompact(data.uniqueViewers), points: data.viewsPoints, color: StudioTheme.purpleLight)
                            metricCard("Returning viewers", FormatUtils.formatCompact(data.returningViewers), points: data.subscribersPoints, color: StudioTheme.purpleLight)
                        case "Revenue":
                            metricCard("Estimated revenue", FormatUtils.formatCurrency(data.estimatedRevenue, currency: vm.currencyType, rate: vm.usdToInrRate), points: data.revenuePoints, color: StudioTheme.greenLight)
                            HStack(spacing: 12) {
                                smallBox("RPM", FormatUtils.formatCurrency(data.rpm, currency: vm.currencyType, rate: vm.usdToInrRate))
                                smallBox("Playback CPM", FormatUtils.formatCurrency(data.playbackCpm, currency: vm.currencyType, rate: vm.usdToInrRate))
                            }
                        default:
                            metricCard("Views", FormatUtils.formatCompact(data.views), points: data.viewsPoints, color: StudioTheme.blueLight)
                            HStack(spacing: 12) {
                                smallBox("Watch time (hrs)", FormatUtils.formatWatchTime(data.watchTimeHours))
                                smallBox("Subscribers", "+\(data.subscribersDelta)")
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Realtime · 48 hours (\(data.realtime48hViews) views)").font(.system(size: 15, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                                StudioRealtimeBarChart(bars: data.realtimeBars, barColor: StudioTheme.blueLight, height: 70)
                            }
                            .padding(14).background(vm.theme.card).cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
                        }
                    }
                    .padding(16)
                }
                .background(vm.theme.background)
            }
            .navigationTitle("Video analytics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { vm.selectedVideoForAnalytics = nil } label: {
                        Image(systemName: "arrow.left").foregroundColor(vm.theme.textPrimary)
                    }
                }
            }
        }
    }

    private func metricCard(_ title: String, _ value: String, points: [Float], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 13)).foregroundColor(vm.theme.textSecondary)
            Text(value).font(.system(size: 28, weight: .bold)).foregroundColor(vm.theme.textPrimary)
            StudioLineChartView(points: points, lineColor: color, isDark: vm.isDarkMode).frame(height: 150)
        }
        .padding(14)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
    }

    private func smallBox(_ label: String, _ val: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
            Text(val).font(.system(size: 20, weight: .bold)).foregroundColor(vm.theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
    }
}
