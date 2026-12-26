import SwiftUI

struct AnalyticsDetailScreenHost: View {
    @EnvironmentObject var vm: StudioViewModel
    let type: DetailScreenType

    @State private var rtTimeFilter: RealtimeTimeFilter = .hrs48
    @State private var rtContentFilter: RealtimeContentFilter = .all
    @State private var showGeoEditor = false
    @State private var editingGeos: [GeographyItem] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    switch type {
                    case .realtime: realtimeContent
                    case .views: metricDetailContent(title: "Views", value: vm.channelAnalytics.metric1Value, subtitle: vm.channelAnalytics.metric1Subtitle, trend: vm.channelAnalytics.metric1Trend, points: vm.viewsChartPoints, metricKey: "views", color: StudioTheme.blueLight)
                    case .watchTime: metricDetailContent(title: "Watch time (hours)", value: vm.channelAnalytics.metric2Value, subtitle: vm.channelAnalytics.metric2Subtitle, trend: vm.channelAnalytics.metric2Trend, points: vm.watchTimeChartPoints, metricKey: "watch_time", color: StudioTheme.blueLight)
                    case .subscribers: metricDetailContent(title: "Subscribers", value: vm.channelAnalytics.metric3Value, subtitle: vm.channelAnalytics.metric3Subtitle, trend: vm.channelAnalytics.metric3Trend, points: vm.subscribersChartPoints, metricKey: "subscribers", color: StudioTheme.greenLight)
                    case .revenue: revenueDetailContent
                    case .geography: geographyDetailContent
                    }
                }
                .padding(16)
            }
            .background(vm.theme.background)
            .navigationTitle(screenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { vm.activeDetailScreen = nil } label: {
                        Image(systemName: "arrow.left").foregroundColor(vm.theme.textPrimary)
                    }
                }
                if type == .geography {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Edit") {
                            editingGeos = vm.geographyList
                            showGeoEditor = true
                        }
                    }
                }
            }
            .sheet(isPresented: $showGeoEditor) {
                NavigationStack {
                    List {
                        ForEach($editingGeos) { $geo in
                            HStack {
                                Text("\(geo.flagEmoji) \(geo.countryName)")
                                Spacer()
                                TextField("%", value: $geo.percentage, format: .number)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 70)
                            }
                        }
                    }
                    .navigationTitle("Edit Geographies")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showGeoEditor = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                vm.updateGeographies(editingGeos)
                                showGeoEditor = false
                            }
                        }
                    }
                }
            }
        }
    }

    private var screenTitle: String {
        switch type {
        case .realtime: return "Realtime"
        case .views: return "Views"
        case .watchTime: return "Watch time"
        case .subscribers: return "Subscribers"
        case .revenue: return "Revenue"
        case .geography: return "Top geographies"
        }
    }

    private var realtimeContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Time", selection: $rtTimeFilter) {
                ForEach(RealtimeTimeFilter.allCases) { f in Text(f.label).tag(f) }
            }.pickerStyle(.segmented)

            Picker("Content", selection: $rtContentFilter) {
                ForEach(RealtimeContentFilter.allCases) { f in Text(f.label).tag(f) }
            }.pickerStyle(.segmented)

            let total = rtTimeFilter == .min60 ? vm.realtime60MinViews : vm.realtime48hTotalViews
            let bars = rtTimeFilter == .min60 ? vm.realtime60MinBars : vm.realtime48HourBars

            VStack(alignment: .leading, spacing: 8) {
                Text(FormatUtils.formatWithCommas(Int64(total)))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                Text("Views · Last \(rtTimeFilter.label)")
                    .font(.system(size: 13)).foregroundColor(vm.theme.textSecondary)
                StudioRealtimeBarChart(bars: bars, barColor: StudioTheme.blueLight, height: 110)
            }
            .padding(16)
            .background(vm.theme.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))

            Text("Top content").font(.system(size: 17, weight: .bold)).foregroundColor(vm.theme.textPrimary)
            let filtered = vm.videos.filter {
                rtContentFilter == .all || (rtContentFilter == .shorts ? $0.isShort : !$0.isShort)
            }
            ForEach(filtered.prefix(6)) { v in
                let est = max(1, rtTimeFilter == .min60 ? Int(v.views / 180) : Int(v.views / 14))
                HStack(spacing: 12) {
                    VideoThumbnailView(video: v, width: v.isShort ? 36 : 64, height: v.isShort ? 54 : 38, cornerRadius: 5)
                    Text(v.title).font(.system(size: 13)).foregroundColor(vm.theme.textPrimary).lineLimit(2)
                    Spacer()
                    Text("\(est)").font(.system(size: 14, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                }
                .padding(10)
                .background(vm.theme.card)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.theme.border, lineWidth: 1))
                .onTapGesture { vm.openVideoAnalytics(v, initialTab: 0) }
            }
        }
    }

    private func metricDetailContent(title: String, value: String, subtitle: String, trend: MetricTrend, points: [Float], metricKey: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(vm.timeRange.label).font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
                HStack(spacing: 8) {
                    Text(value).font(.system(size: 34, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                    MetricTrendBadge(trend: trend, size: 22)
                }
                Text(subtitle).font(.system(size: 13)).foregroundColor(vm.theme.textSecondary)
                StudioLineChartView(
                    points: points,
                    lineColor: color,
                    xLabels: FormatUtils.getChartXLabels(referenceTimestamp: vm.getReferenceTimestamp(), days: vm.timeRange.days),
                    isDark: vm.isDarkMode
                )
                .frame(height: 190)

                Button("Edit graph shape (Equalizer)") {
                    let base = metricKey == "watch_time" ? FormatUtils.parseWatchTimeHours(value) : Double(max(1, abs(FormatUtils.parseCompactNumber(value))))
                    vm.activeEqualizer = ActiveEqualizerState(
                        title: title,
                        metricKey: metricKey,
                        initialPoints: points,
                        accentColorHex: metricKey == "subscribers" ? 0xFF26D07C : 0xFF3EA6FF,
                        baseTotalValue: max(1, base)
                    )
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(vm.theme.accentBlue)
            }
            .padding(16)
            .background(vm.theme.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))

            Text("Top content by \(title.lowercased())").font(.system(size: 17, weight: .bold)).foregroundColor(vm.theme.textPrimary)
            ForEach(vm.videos.sorted { $0.views > $1.views }.prefix(6)) { v in
                HStack(spacing: 12) {
                    VideoThumbnailView(video: v, width: 64, height: 38, cornerRadius: 5)
                    Text(v.title).font(.system(size: 13)).foregroundColor(vm.theme.textPrimary).lineLimit(1)
                    Spacer()
                    Text(metricKey == "watch_time" ? FormatUtils.formatWatchTime(FormatUtils.calculateVideoWatchTimeHours(v)) :
                            (metricKey == "subscribers" ? "+\(FormatUtils.calculateVideoSubscribers(v))" : FormatUtils.formatCompact(v.views)))
                        .font(.system(size: 13, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                }
                .padding(10)
                .background(vm.theme.card)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.theme.border, lineWidth: 1))
                .onTapGesture { vm.openVideoAnalytics(v, initialTab: 0) }
            }
        }
    }

    private var revenueDetailContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            metricDetailContent(title: "Estimated revenue", value: vm.channelAnalytics.metric4Value, subtitle: vm.channelAnalytics.metric4Subtitle, trend: vm.channelAnalytics.metric4Trend, points: vm.revenueChartPoints, metricKey: "revenue", color: StudioTheme.greenLight)
            VStack(alignment: .leading, spacing: 10) {
                Text("Monthly breakdown").font(.system(size: 16, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                ForEach(vm.monthlyEarnings) { m in
                    HStack {
                        Text(m.month).foregroundColor(vm.theme.textPrimary)
                        Spacer()
                        Text(FormatUtils.formatCurrency(m.amount, currency: vm.currencyType, rate: vm.usdToInrRate))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(StudioTheme.greenLight)
                    }
                }
            }
            .padding(14)
            .background(vm.theme.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
        }
    }

    private var geographyDetailContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(vm.geographyList) { geo in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(geo.flagEmoji) \(geo.countryName)").font(.system(size: 15, weight: .medium)).foregroundColor(vm.theme.textPrimary)
                        Spacer()
                        Text(String(format: "%.1f%%", geo.percentage)).font(.system(size: 15, weight: .bold)).foregroundColor(vm.theme.textPrimary)
                    }
                    ProgressView(value: min(1.0, geo.percentage / 100.0)).tint(StudioTheme.blueLight)
                }
                .padding(14)
                .background(vm.theme.card)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.theme.border, lineWidth: 1))
            }
        }
    }
}
