import SwiftUI

struct AnalyticsTab: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var showTimeRangeSheet = false
    @State private var selectedContentFilter: String = "All"

    private var subTabs: [String] {
        vm.currentChannel.isMonetized ? ["Overview", "Content", "Audience", "Revenue"] : ["Overview", "Content", "Audience"]
    }

    var body: some View {
        VStack(spacing: 0) {
            // Sub-tabs bar
            HStack(spacing: 0) {
                ForEach(subTabs, id: \.self) { tab in
                    let isSel = vm.selectedAnalyticsSubTab == tab
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            vm.selectedAnalyticsSubTab = tab
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Text(tab)
                                .font(.system(size: 14, weight: isSel ? .bold : .regular))
                                .foregroundColor(isSel ? vm.theme.textPrimary : vm.theme.textSecondary)
                            Rectangle()
                                .fill(isSel ? vm.theme.textPrimary : Color.clear)
                                .frame(height: 2.5)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(vm.theme.surface)
            .overlay(Rectangle().frame(height: 0.6).foregroundColor(vm.theme.divider), alignment: .bottom)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    // Time range chip
                    Button {
                        showTimeRangeSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Text(vm.timeRange.label)
                                .font(.system(size: 13, weight: .semibold))
                            Image(systemName: "chevron.down").font(.system(size: 11))
                        }
                        .foregroundColor(vm.theme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(vm.theme.surfaceVariant)
                        .cornerRadius(20)
                    }

                    switch vm.selectedAnalyticsSubTab {
                    case "Content":
                        analyticsContentSection
                    case "Audience":
                        analyticsAudienceSection
                    case "Revenue":
                        analyticsRevenueSection
                    default:
                        analyticsOverviewSection
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
            .refreshable { vm.refreshData() }
        }
        .confirmationDialog("Select time period", isPresented: $showTimeRangeSheet, titleVisibility: .visible) {
            ForEach(TimeRange.allCases) { r in
                Button(r.label) { vm.setTimeRange(r) }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: OVERVIEW
    private var analyticsOverviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Swipeable metric card carousel (hold to open Graph Equalizer!)
            TabView(selection: $vm.overviewCarouselPage) {
                overviewMetricSlide(
                    title: vm.channelAnalytics.metric1Title,
                    value: vm.channelAnalytics.metric1Value,
                    subtitle: vm.channelAnalytics.metric1Subtitle,
                    trend: vm.channelAnalytics.metric1Trend,
                    points: vm.viewsChartPoints,
                    metricKey: "views",
                    color: StudioTheme.blueLight,
                    detail: .views
                ).tag(0)

                overviewMetricSlide(
                    title: vm.channelAnalytics.metric2Title,
                    value: vm.channelAnalytics.metric2Value,
                    subtitle: vm.channelAnalytics.metric2Subtitle,
                    trend: vm.channelAnalytics.metric2Trend,
                    points: vm.watchTimeChartPoints,
                    metricKey: "watch_time",
                    color: StudioTheme.blueLight,
                    detail: .watchTime
                ).tag(1)

                overviewMetricSlide(
                    title: vm.channelAnalytics.metric3Title,
                    value: vm.channelAnalytics.metric3Value,
                    subtitle: vm.channelAnalytics.metric3Subtitle,
                    trend: vm.channelAnalytics.metric3Trend,
                    points: vm.subscribersChartPoints,
                    metricKey: "subscribers",
                    color: StudioTheme.greenLight,
                    detail: .subscribers
                ).tag(2)

                if vm.currentChannel.isMonetized {
                    overviewMetricSlide(
                        title: vm.channelAnalytics.metric4Title,
                        value: vm.channelAnalytics.metric4Value,
                        subtitle: vm.channelAnalytics.metric4Subtitle,
                        trend: vm.channelAnalytics.metric4Trend,
                        points: vm.revenueChartPoints,
                        metricKey: "revenue",
                        color: StudioTheme.greenLight,
                        detail: .revenue
                    ).tag(3)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(height: 295)

            // Top content card
            cardBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Top content")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    ForEach(vm.videos.sorted { $0.views > $1.views }.prefix(3)) { video in
                        Button {
                            vm.openVideoAnalytics(video, initialTab: 0)
                        } label: {
                            HStack(spacing: 10) {
                                VideoThumbnailView(video: video, width: 58, height: 34, cornerRadius: 5)
                                Text(video.title)
                                    .font(.system(size: 13))
                                    .foregroundColor(vm.theme.textPrimary)
                                    .lineLimit(1)
                                Spacer()
                                Text(FormatUtils.formatCompact(video.views))
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(vm.theme.textPrimary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Realtime card (tap -> RealtimeScreen, long-press -> Equalizer!)
            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Realtime")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            Text("Updating live · Last 48 hours")
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textSecondary)
                        }
                        Spacer()
                        Circle().fill(StudioTheme.greenLight).frame(width: 8, height: 8)
                    }
                    Text(FormatUtils.formatWithCommas(Int64(vm.realtime48hTotalViews)))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    Text("Views · Last 48 hours")
                        .font(.system(size: 12))
                        .foregroundColor(vm.theme.textSecondary)

                    StudioRealtimeBarChart(bars: vm.realtime48HourBars, barColor: StudioTheme.blueLight, height: 74)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { vm.activeDetailScreen = .realtime }
            .onLongPressGesture {
                vm.activeEqualizer = ActiveEqualizerState(
                    title: "Realtime 48h",
                    metricKey: "realtime_48h",
                    initialPoints: vm.realtime48HourBars,
                    accentColorHex: 0xFF3EA6FF,
                    baseTotalValue: Double(vm.realtime48hTotalViews)
                )
            }
        }
    }

    private func overviewMetricSlide(title: String, value: String, subtitle: String, trend: MetricTrend, points: [Float], metricKey: String, color: Color, detail: DetailScreenType) -> some View {
        cardBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title)
                        .font(.system(size: 14))
                        .foregroundColor(vm.theme.textSecondary)
                    Spacer()
                    Text("Hold graph to edit")
                        .font(.system(size: 10))
                        .foregroundColor(vm.theme.textMuted)
                }
                HStack(spacing: 8) {
                    Text(value)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    MetricTrendBadge(trend: trend, size: 19)
                }
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(vm.theme.textSecondary)

                StudioLineChartView(
                    points: points,
                    lineColor: color,
                    xLabels: FormatUtils.getChartXLabels(referenceTimestamp: vm.getReferenceTimestamp(), days: vm.timeRange.days),
                    isDark: vm.isDarkMode
                )
                .frame(height: 148)
            }
        }
        .padding(.bottom, 26)
        .contentShape(Rectangle())
        .onTapGesture { vm.activeDetailScreen = detail }
        .onLongPressGesture {
            let baseVal = metricKey == "revenue" ? FormatUtils.parseCurrencyAmount(value) :
                (metricKey == "watch_time" ? FormatUtils.parseWatchTimeHours(value) : Double(abs(FormatUtils.parseCompactNumber(value))))
            vm.activeEqualizer = ActiveEqualizerState(
                title: title,
                metricKey: metricKey,
                initialPoints: points,
                accentColorHex: metricKey == "revenue" || metricKey == "subscribers" ? 0xFF26D07C : 0xFF3EA6FF,
                baseTotalValue: max(1, baseVal)
            )
        }
    }

    // MARK: CONTENT
    private var analyticsContentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ForEach(["All", "Videos", "Shorts", "Posts"], id: \.self) { f in
                    let sel = selectedContentFilter == f
                    Button(f) { selectedContentFilter = f }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(sel ? vm.theme.background : vm.theme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(sel ? vm.theme.textPrimary : vm.theme.surfaceVariant)
                        .cornerRadius(18)
                }
            }

            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Views")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(vm.theme.textSecondary)
                    Text(vm.channelAnalytics.metric1Value)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    StudioLineChartView(
                        points: vm.contentViewsChartPoints,
                        lineColor: StudioTheme.blueLight,
                        xLabels: FormatUtils.getChartXLabels(referenceTimestamp: vm.getReferenceTimestamp(), days: vm.timeRange.days),
                        isDark: vm.isDarkMode
                    )
                    .frame(height: 140)
                }
            }

            breakdownCard(title: "How viewers find your content", items: vm.howViewersFindList)
            breakdownCard(title: "External sites or apps", items: vm.externalSitesList)
            breakdownCard(title: "YouTube search terms", items: vm.searchTermsList)

            cardBox {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Key moments for audience retention")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    StudioRetentionChart(points: vm.retentionCurvePoints, isDark: vm.isDarkMode)
                }
            }
        }
    }

    // MARK: AUDIENCE
    private var analyticsAudienceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Viewers across formats")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    distRow(label: "Videos", val: vm.contentDistributionStats.videosViews, color: StudioTheme.blueLight)
                    distRow(label: "Shorts", val: vm.contentDistributionStats.shortsViews, color: StudioTheme.purpleLight)
                    distRow(label: "Posts", val: vm.contentDistributionStats.postsViews, color: StudioTheme.amber)
                }
            }

            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Gender")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    percentBarRow(title: "Male", pct: vm.ageGenderData.malePercent, color: StudioTheme.blueLight)
                    percentBarRow(title: "Female", pct: vm.ageGenderData.femalePercent, color: StudioTheme.purpleLight)
                }
            }

            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Age")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    percentBarRow(title: "13–17 years", pct: vm.ageGenderData.age13_17, color: StudioTheme.blueLight)
                    percentBarRow(title: "18–24 years", pct: vm.ageGenderData.age18_24, color: StudioTheme.blueLight)
                    percentBarRow(title: "25–34 years", pct: vm.ageGenderData.age25_34, color: StudioTheme.blueLight)
                    percentBarRow(title: "35–44 years", pct: vm.ageGenderData.age35_44, color: StudioTheme.blueLight)
                    percentBarRow(title: "45–54 years", pct: vm.ageGenderData.age45_54, color: StudioTheme.blueLight)
                }
            }

            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Top geographies")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(vm.theme.textSecondary)
                    }
                    ForEach(vm.geographyList) { geo in
                        percentBarRow(title: "\(geo.flagEmoji) \(geo.countryName)", pct: geo.percentage, color: StudioTheme.blueLight)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { vm.activeDetailScreen = .geography }

            breakdownCard(title: "Top subtitle/CC languages", items: vm.subtitleList)
        }
    }

    // MARK: REVENUE
    private var analyticsRevenueSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardBox {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Estimated revenue")
                        .font(.system(size: 14))
                        .foregroundColor(vm.theme.textSecondary)
                    Text(vm.channelAnalytics.metric4Value)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    StudioLineChartView(
                        points: vm.revenueChartPoints,
                        lineColor: StudioTheme.greenLight,
                        xLabels: FormatUtils.getChartXLabels(referenceTimestamp: vm.getReferenceTimestamp(), days: vm.timeRange.days),
                        isDark: vm.isDarkMode
                    )
                    .frame(height: 140)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { vm.activeDetailScreen = .revenue }

            cardBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("How much you're earning")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    ForEach(vm.monthlyEarnings) { m in
                        HStack {
                            Text(m.month)
                                .font(.system(size: 13))
                                .foregroundColor(vm.theme.textPrimary)
                                .frame(width: 90, alignment: .leading)
                            GeometryReader { g in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(StudioTheme.greenLight)
                                    .frame(width: max(8, g.size.width * CGFloat(m.progressFraction)), height: 10)
                            }
                            .frame(height: 10)
                            Text(FormatUtils.formatCurrency(m.amount, currency: vm.currencyType, rate: vm.usdToInrRate))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(vm.theme.textPrimary)
                        }
                    }
                }
            }

            breakdownCard(title: "How you make money", items: vm.howYouMakeMoneyList, barColor: StudioTheme.greenLight)
            breakdownCard(title: "Ad types", items: vm.adTypesList, barColor: StudioTheme.greenLight)
        }
    }

    // MARK: Helpers
    private func cardBox<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(vm.theme.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
    }

    private func breakdownCard(title: String, items: [AnalyticsBreakdownItem], barColor: Color = StudioTheme.blueLight) -> some View {
        cardBox {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                ForEach(items) { item in
                    percentBarRow(title: item.title, pct: item.percentage, color: barColor)
                }
            }
        }
    }

    private func percentBarRow(title: String, pct: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.system(size: 13)).foregroundColor(vm.theme.textPrimary)
                Spacer()
                Text(String(format: "%.1f%%", pct)).font(.system(size: 13, weight: .semibold)).foregroundColor(vm.theme.textPrimary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(vm.theme.surfaceVariant).frame(height: 6)
                    RoundedRectangle(cornerRadius: 3).fill(color).frame(width: max(4, geo.size.width * CGFloat(min(100, pct) / 100.0)), height: 6)
                }
            }
            .frame(height: 6)
        }
    }

    private func distRow(label: String, val: Int64, color: Color) -> some View {
        let total = max(1, vm.contentDistributionStats.videosViews + vm.contentDistributionStats.shortsViews + vm.contentDistributionStats.postsViews)
        let pct = Double(val) / Double(total) * 100.0
        return percentBarRow(title: "\(label) (\(FormatUtils.formatCompact(val)))", pct: pct, color: color)
    }
}
