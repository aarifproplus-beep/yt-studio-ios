import Foundation
import SwiftUI

@MainActor
final class StudioViewModel: ObservableObject {
    let storage = StudioStorage()

    // MARK: Default Channels (exact match from Android StudioViewModel.kt)
    static let defaultChannels: [ChannelInfo] = [
        ChannelInfo(
            id: "c1",
            name: "MrAarif",
            handle: "@MrAarif",
            avatarInitials: "MA",
            avatarColorHex: 0xFF1E88E5,
            isVerified: true,
            subscriberCount: 6820,
            totalVideos: 10,
            totalViews: 184_500,
            nextMilestone: 10_000,
            growthMultiplier: 0.1,
            growthLabel: "Slow realistic growth (0.1x)",
            email: "aarifproplus@gmail.com",
            isMonetized: true
        ),
        ChannelInfo(
            id: "c_ashiq",
            name: "Aashiq_E_Rasool",
            handle: "@Aashiq_E_Rasool",
            avatarInitials: "AR",
            avatarColorHex: 0xFF2E7D32,
            isVerified: false,
            subscriberCount: 3600,
            totalVideos: 10,
            totalViews: 92_000,
            nextMilestone: 5_000,
            growthMultiplier: 0.2,
            growthLabel: "0.2x Growth",
            email: "aarifproplus@gmail.com",
            isMonetized: true
        ),
        ChannelInfo(
            id: "c_pro",
            name: "Aarif Pro",
            handle: "@AarifPro",
            avatarInitials: "AP",
            avatarColorHex: 0xFFF4511E,
            isVerified: true,
            subscriberCount: 12_400,
            totalVideos: 10,
            totalViews: 340_000,
            nextMilestone: 20_000,
            growthMultiplier: 1.0,
            growthLabel: "1x Growth Rate",
            email: "aarifproplus@gmail.com",
            isMonetized: true
        )
    ]

    // MARK: Core Published State
    @Published var channelList: [ChannelInfo] = []
    @Published var currentChannel: ChannelInfo
    @Published var liveSubCount: Int64 = 6820
    @Published var videos: [VideoItem] = []
    @Published var comments: [CommentItem] = []
    @Published var notifications: [NotificationItem] = []
    @Published var channelAnalytics: ChannelAnalyticsData = ChannelAnalyticsData()
    @Published var currencyType: CurrencyType = .usd
    @Published var usdToInrRate: Double = FormatUtils.defaultUsdToInrRate
    @Published var timeRange: TimeRange = .days28
    @Published var isRefreshing: Bool = false
    @Published var isChannelManualRefreshing: Bool = false
    @Published var channelRefreshStatusMessage: String? = nil

    // MARK: Chart Data & Breakdowns
    @Published var viewsChartPoints: [Float] = []
    @Published var watchTimeChartPoints: [Float] = []
    @Published var subscribersChartPoints: [Float] = []
    @Published var revenueChartPoints: [Float] = []
    @Published var contentViewsChartPoints: [Float] = []
    @Published var retentionCurvePoints: [Float] = []
    @Published var realtime60MinBars: [Float] = []
    @Published var realtime48HourBars: [Float] = []
    @Published var realtime60MinViews: Int = 18
    @Published var realtime48hTotalViews: Int = 142
    @Published var geographyList: [GeographyItem] = []
    @Published var howViewersFindList: [AnalyticsBreakdownItem] = []
    @Published var externalSitesList: [AnalyticsBreakdownItem] = []
    @Published var searchTermsList: [AnalyticsBreakdownItem] = []
    @Published var subtitleList: [AnalyticsBreakdownItem] = []
    @Published var howYouMakeMoneyList: [AnalyticsBreakdownItem] = []
    @Published var adTypesList: [AnalyticsBreakdownItem] = []
    @Published var monthlyEarnings: [MonthlyEarningItem] = []
    @Published var spotlightMembers: [CommunitySpotlightMember] = []
    @Published var contentCarouselStats = ContentCarouselStats()
    @Published var contentDistributionStats = ContentViewDistributionStats()
    @Published var contentTypicalStats = ContentTypicalViewsStats()
    @Published var ageGenderData = AgeGenderAnalytics()

    // MARK: Navigation & UI State
    @Published var isAppOpeningCompleted: Bool = false
    @Published var selectedTab: StudioTab = .dashboard
    @Published var selectedAnalyticsSubTab: String = "Overview"
    @Published var overviewCarouselPage: Int = 0
    @Published var activeContentViewAllSection: VideoType? = nil
    @Published var isViewingAllComments: Bool = false
    @Published var selectedCommentVideoFilterId: String? = nil
    @Published var activeDetailScreen: DetailScreenType? = nil
    @Published var selectedVideoForDetails: VideoItem? = nil
    @Published var selectedVideoForAnalytics: VideoItem? = nil
    @Published var videoAnalyticsInitialTab: Int = 0
    @Published var selectedVideoMetricDetail: VideoMetricDetailType? = nil
    @Published var showVideoRevenueDetail: Bool = false
    @Published var showVideoPlayerPreview: VideoItem? = nil
    @Published var showConfettiCelebration: Bool = false
    @Published var snackbarMessage: String? = nil

    // MARK: Modal / Sheet Flags (matching MainActivity.kt)
    @Published var showCreateMenu: Bool = false
    @Published var showLiveSubModal: Bool = false
    @Published var showVideoEditor: Bool = false
    @Published var editingVideo: VideoItem? = nil
    @Published var showChannelAnalyticsEditor: Bool = false
    @Published var showChannelEditor: Bool = false
    @Published var showAddCommentDialog: Bool = false
    @Published var showChannelSwitcher: Bool = false
    @Published var showAddChannelDialog: Bool = false
    @Published var showManageAccountsDialog: Bool = false
    @Published var showAccountProfileScreen: Bool = false
    @Published var showSettingsScreen: Bool = false
    @Published var showNotificationSheet: Bool = false
    @Published var showInstallSheet: Bool = false
    @Published var showSearchDialog: Bool = false
    @Published var activeEqualizer: ActiveEqualizerState? = nil

    // Settings Dialogs
    @Published var showAccountStatusDialog: Bool = false
    @Published var showSendFeedbackDialog: Bool = false
    @Published var showHelpCenterDialog: Bool = false
    @Published var showGoogleAccountDialog: Bool = false
    @Published var showPushNotifSettingsDialog: Bool = false
    @Published var showAudienceDialog: Bool = false
    @Published var showCountryDialog: Bool = false
    @Published var showPermissionsDialog: Bool = false
    @Published var showDemographicsDialog: Bool = false
    @Published var showAutoDubbingDialog: Bool = false
    @Published var showContentControlsDialog: Bool = false
    @Published var showBrandPartnerDialog: Bool = false
    @Published var showAppearanceDialog: Bool = false
    @Published var showCurrencyDialog: Bool = false
    @Published var showYouTubeChannelSheet: Bool = false
    @Published var showPrivacyPolicyDialog: Bool = false
    @Published var showTermsDialog: Bool = false

    // MARK: Settings Values (Persisted)
    @Published var appearanceTheme: String = "Use device theme"
    @Published var isDarkMode: Bool = true
    @Published var clipsEnabled: Bool = true
    @Published var hypeEnabled: Bool = true
    @Published var censorCaptionsEnabled: Bool = false
    @Published var autoDubbingEnabled: Bool = false
    @Published var tagProductsEnabled: Bool = false
    @Published var audienceSetting: String = "No, set this channel as not made for kids"
    @Published var countryResidence: String = "India"
    @Published var manualDateEnabled: Bool = false
    @Published var dateOffsetDays: Int64 = 0
    @Published var enabledContentSections: Set<String> = ["VIDEOS", "SHORTS", "LIVE", "COLLABORATIONS", "PLAYLISTS"]

    // Custom Nav Labels & Custom Icons
    @Published var customDashboardLabel: String = "Dashboard"
    @Published var customContentLabel: String = "Content"
    @Published var customAnalyticsLabel: String = "Analytics"
    @Published var customCommunityLabel: String = "Community"
    @Published var customEarnLabel: String = "Earn"
    @Published var customStudioLogoUri: String? = nil
    @Published var customViewIconUri: String? = nil
    @Published var customLikeIconUri: String? = nil
    @Published var customDislikeIconUri: String? = nil
    @Published var customCommentIconUri: String? = nil
    @Published var customHeartIconUri: String? = nil
    @Published var customDashboardIconUri: String? = nil
    @Published var customContentIconUri: String? = nil
    @Published var customAnalyticsIconUri: String? = nil
    @Published var customCommunityIconUri: String? = nil
    @Published var customEarnIconUri: String? = nil

    // Non-monetized Partner Eligibility Criteria
    @Published var criteriaSubs: Int64 = 385
    @Published var criteriaWatchHours: Double = 1240.0
    @Published var criteriaShortsViews: Int64 = 48_500
    @Published var criteriaDataDate: String = "Aug 28, 2026"

    var theme: StudioTheme { StudioTheme(isDark: isDarkMode) }
    var unreadNotificationCount: Int { notifications.filter { !$0.isRead }.count }

    // MARK: Init
    init() {
        let loadedChannels = storage.loadChannels() ?? Self.defaultChannels
        let safeChannels = loadedChannels.isEmpty ? Self.defaultChannels : loadedChannels
        let activeId = storage.loadActiveChannelId()
        let active = safeChannels.first(where: { $0.id == activeId }) ?? safeChannels[0]

        self.channelList = safeChannels
        self.currentChannel = active
        self.liveSubCount = active.subscriberCount
        self.currencyType = storage.loadCurrencyType()
        self.usdToInrRate = storage.loadUsdToInrRate()
        self.appearanceTheme = storage.loadAppearanceTheme()
        self.isDarkMode = storage.loadDarkMode()
        self.clipsEnabled = storage.loadClipsEnabled()
        self.hypeEnabled = storage.loadHypeEnabled()
        self.censorCaptionsEnabled = storage.loadCensorCaptionsEnabled()
        self.autoDubbingEnabled = storage.loadAutoDubbingEnabled()
        self.tagProductsEnabled = storage.loadTagProductsEnabled()
        self.audienceSetting = storage.loadAudienceSetting()
        self.countryResidence = storage.loadCountryResidence()
        self.manualDateEnabled = storage.loadManualDateEnabled()
        self.dateOffsetDays = storage.loadDateOffsetDays()
        if let secs = storage.loadEnabledContentSections(), !secs.isEmpty {
            self.enabledContentSections = Set(secs)
        }

        // Custom labels & icons
        self.customDashboardLabel = storage.loadCustomNavLabel("dashboard", fallback: "Dashboard")
        self.customContentLabel = storage.loadCustomNavLabel("content", fallback: "Content")
        self.customAnalyticsLabel = storage.loadCustomNavLabel("analytics", fallback: "Analytics")
        self.customCommunityLabel = storage.loadCustomNavLabel("community", fallback: "Community")
        self.customEarnLabel = storage.loadCustomNavLabel("earn", fallback: "Earn")
        self.customStudioLogoUri = storage.loadCustomIcon("app_logo")
        self.customViewIconUri = storage.loadCustomIcon("view")
        self.customLikeIconUri = storage.loadCustomIcon("like")
        self.customDislikeIconUri = storage.loadCustomIcon("dislike")
        self.customCommentIconUri = storage.loadCustomIcon("comment")
        self.customHeartIconUri = storage.loadCustomIcon("heart")
        self.customDashboardIconUri = storage.loadCustomIcon("dashboard")
        self.customContentIconUri = storage.loadCustomIcon("content")
        self.customAnalyticsIconUri = storage.loadCustomIcon("analytics")
        self.customCommunityIconUri = storage.loadCustomIcon("community")
        self.customEarnIconUri = storage.loadCustomIcon("earn")

        // Criteria
        self.criteriaSubs = storage.loadCriteriaSubs() ?? min(active.subscriberCount, 385)
        self.criteriaWatchHours = storage.loadCriteriaWatchHours() ?? 1240.0
        self.criteriaShortsViews = storage.loadCriteriaShortsViews() ?? 48_500
        self.criteriaDataDate = storage.loadCriteriaDate() ?? FormatUtils.formatDate(getReferenceTimestamp())

        loadChannelData(for: active)
        self.notifications = storage.loadNotifications() ?? createInitialNotifications()
        self.spotlightMembers = createSpotlightMembers()
    }

    func getReferenceTimestamp() -> Int64 {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let base = manualDateEnabled ? (now + dateOffsetDays * 86_400_000) : now
        return base - 86_400_000
    }

    func syncSystemDarkMode(_ systemIsDark: Bool) {
        if appearanceTheme == "Use device theme" && isDarkMode != systemIsDark {
            isDarkMode = systemIsDark
            storage.saveDarkMode(systemIsDark)
        }
    }

    func updateAppearanceTheme(_ newTheme: String) {
        appearanceTheme = newTheme
        storage.saveAppearanceTheme(newTheme)
        if newTheme == "Dark theme" {
            isDarkMode = true
            storage.saveDarkMode(true)
        } else if newTheme == "Light theme" {
            isDarkMode = false
            storage.saveDarkMode(false)
        }
    }

    func showToast(_ message: String) {
        snackbarMessage = message
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            if snackbarMessage == message { snackbarMessage = nil }
        }
    }

    // MARK: Load / Switch Channel Data
    func loadChannelData(for channel: ChannelInfo) {
        let loadedVideos = storage.loadVideos(channel.id) ?? createDefaultVideos(for: channel)
        videos = FormatUtils.computeRankingsInTen(loadedVideos)
        comments = storage.loadComments(channel.id) ?? createInitialComments()

        if let savedAnalytics = storage.loadChannelAnalytics(channel.id) {
            channelAnalytics = savedAnalytics
        } else {
            channelAnalytics = buildAutoAnalytics(for: channel, videos: videos)
        }

        viewsChartPoints = storage.loadChartPoints(channel.id, "views") ?? defaultWavePoints(count: 28, seed: 11)
        watchTimeChartPoints = storage.loadChartPoints(channel.id, "watch_time") ?? defaultWavePoints(count: 28, seed: 23)
        subscribersChartPoints = storage.loadChartPoints(channel.id, "subscribers") ?? defaultWavePoints(count: 28, seed: 37)
        revenueChartPoints = storage.loadChartPoints(channel.id, "revenue") ?? defaultWavePoints(count: 28, seed: 51)
        contentViewsChartPoints = storage.loadChartPoints(channel.id, "content_views") ?? viewsChartPoints
        retentionCurvePoints = storage.loadChartPoints(channel.id, "retention") ?? defaultRetentionCurve()
        realtime60MinBars = defaultRealtimeBars(count: 24, seed: 7)
        realtime48HourBars = defaultRealtimeBars(count: 24, seed: 19)

        let totalV = max(Int64(1), videos.reduce(0) { $0 + $1.views })
        realtime48hTotalViews = max(12, Int(Double(totalV) * 0.045))
        realtime60MinViews = max(1, realtime48hTotalViews / 14)

        geographyList = storage.loadGeographies(channel.id) ?? createDefaultGeographies(channel.audienceRegion)
        howViewersFindList = storage.loadBreakdown(channel.id, "traffic") ?? createDefaultHowViewersFind()
        externalSitesList = storage.loadBreakdown(channel.id, "external") ?? createDefaultExternalSites()
        searchTermsList = storage.loadBreakdown(channel.id, "search") ?? createDefaultSearchTerms()
        subtitleList = storage.loadBreakdown(channel.id, "subtitles") ?? createDefaultSubtitles(channel.audienceRegion)
        howYouMakeMoneyList = storage.loadBreakdown(channel.id, "money") ?? createDefaultHowYouMakeMoney()
        adTypesList = storage.loadBreakdown(channel.id, "adtypes") ?? createDefaultAdTypes()
        monthlyEarnings = storage.loadMonthlyEarnings(channel.id) ?? createDefaultMonthlyEarnings()

        // Update carousel & distribution stats
        let longV = videos.filter { !$0.isShort }.reduce(0) { $0 + $1.views }
        let shortV = videos.filter { $0.isShort }.reduce(0) { $0 + $1.views }
        contentDistributionStats = ContentViewDistributionStats(videosViews: max(1, longV), shortsViews: max(1, shortV), postsViews: 54)
        contentCarouselStats = ContentCarouselStats(
            newViewersVideos: max(1, longV / 2),
            newViewersShorts: max(1, shortV / 3),
            returningViewersVideos: max(1, longV / 3),
            returningViewersShorts: max(1, shortV / 5),
            subscribersVideos: max(1, longV / 55),
            subscribersShorts: max(1, shortV / 120)
        )
    }

    func switchChannel(_ channel: ChannelInfo) {
        currentChannel = channel
        liveSubCount = channel.subscriberCount
        storage.saveActiveChannelId(channel.id)
        loadChannelData(for: channel)
        showChannelSwitcher = false
        showToast("Switched to \(channel.name)")
    }

    func refreshData() {
        isRefreshing = true
        Task {
            try? await Task.sleep(nanoseconds: 700_000_000)
            loadChannelData(for: currentChannel)
            isRefreshing = false
        }
    }

    // MARK: Analytics Calculation
    func buildAutoAnalytics(for channel: ChannelInfo, videos: [VideoItem]) -> ChannelAnalyticsData {
        let totalViews = channel.manualViews28Days ?? videos.reduce(0) { $0 + $1.views }
        let totalWatch = channel.manualWatchTime28Hours ?? videos.reduce(0.0) { $0 + FormatUtils.calculateVideoWatchTimeHours($1) }
        let totalRevUsd = channel.manualRevenue28DaysUsd ?? videos.reduce(0.0) { $0 + $1.estimatedRevenue }
        let subsDelta = max(1, Int(Double(totalViews) * 0.012))
        let impressions = max(100, totalViews * 9)

        return ChannelAnalyticsData(
            timeRangeLabel: timeRange.label,
            metric1Title: "Views",
            metric1Value: FormatUtils.formatCompact(totalViews),
            metric1Subtitle: totalViews > 1000 ? "\(FormatUtils.formatCompact(totalViews / 6)) more than usual" : "About the same as usual",
            metric1Trend: totalViews > 1000 ? .up : .down,
            metric2Title: "Watch time (hours)",
            metric2Value: FormatUtils.formatWatchTime(totalWatch),
            metric2Subtitle: "About the same as usual",
            metric2Trend: .check,
            metric3Title: "Subscribers",
            metric3Value: "+\(FormatUtils.formatCompact(subsDelta))",
            metric3Subtitle: "38% more than previous \(timeRange.days) days",
            metric3Trend: .up,
            metric4Title: "Estimated revenue",
            metric4Value: FormatUtils.formatCurrency(totalRevUsd, currency: currencyType, rate: usdToInrRate),
            metric4Subtitle: "About the same as previous \(timeRange.days) days",
            metric4Trend: .check,
            metric5Title: "Impressions",
            metric5Value: FormatUtils.formatCompact(impressions),
            metric5Subtitle: "\(FormatUtils.formatCompact(impressions / 10)) more than usual",
            metric5Trend: .up
        )
    }

    func updateChannelAnalytics(_ updated: ChannelAnalyticsData) {
        channelAnalytics = updated
        storage.saveChannelAnalytics(currentChannel.id, updated)
        storage.saveIsManualAnalytics(currentChannel.id, true)
        showToast("Channel analytics updated")
    }

    func resetChannelAnalyticsToAuto() {
        storage.saveIsManualAnalytics(currentChannel.id, false)
        channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: videos)
        storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
        showToast("Reset to automatic stats")
    }

    func isManualAnalyticsActive() -> Bool {
        storage.loadIsManualAnalytics(currentChannel.id)
    }

    func cycleMetricTrend(_ metricIndex: Int) {
        var copy = channelAnalytics
        switch metricIndex {
        case 1: copy.metric1Trend = copy.metric1Trend.next()
        case 2: copy.metric2Trend = copy.metric2Trend.next()
        case 3: copy.metric3Trend = copy.metric3Trend.next()
        case 4: copy.metric4Trend = copy.metric4Trend.next()
        case 5: copy.metric5Trend = copy.metric5Trend.next()
        default: break
        }
        channelAnalytics = copy
        storage.saveChannelAnalytics(currentChannel.id, copy)
    }

    func setTimeRange(_ range: TimeRange) {
        timeRange = range
        if !isManualAnalyticsActive() {
            channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: videos)
        } else {
            channelAnalytics.timeRangeLabel = range.label
        }
        storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
    }

    func updateChartPoints(metricKey: String, points: [Float], updatedTotal: Double?) {
        switch metricKey {
        case "views":
            viewsChartPoints = points
            storage.saveChartPoints(currentChannel.id, "views", points)
            if let t = updatedTotal { channelAnalytics.metric1Value = FormatUtils.formatCompact(t) }
        case "content_views":
            contentViewsChartPoints = points
            storage.saveChartPoints(currentChannel.id, "content_views", points)
        case "watch_time":
            watchTimeChartPoints = points
            storage.saveChartPoints(currentChannel.id, "watch_time", points)
            if let t = updatedTotal { channelAnalytics.metric2Value = FormatUtils.formatWatchTime(t) }
        case "subscribers":
            subscribersChartPoints = points
            storage.saveChartPoints(currentChannel.id, "subscribers", points)
            if let t = updatedTotal { channelAnalytics.metric3Value = "+\(FormatUtils.formatCompact(t))" }
        case "revenue":
            revenueChartPoints = points
            storage.saveChartPoints(currentChannel.id, "revenue", points)
            if let t = updatedTotal { channelAnalytics.metric4Value = FormatUtils.formatCurrency(t, currency: currencyType, rate: usdToInrRate) }
        case "realtime_48h":
            realtime48HourBars = points
            if let t = updatedTotal { realtime48hTotalViews = Int(t) }
        case "retention":
            retentionCurvePoints = points
            storage.saveChartPoints(currentChannel.id, "retention", points)
        default: break
        }
        storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
        showToast("Graph updated")
    }

    // MARK: Channel CRUD & YouTube Import
    func updateChannelProfile(name: String, handle: String, subs: Int64, avatarUri: String?, initials: String, colorHex: UInt64) {
        var ch = currentChannel
        ch.name = name
        ch.handle = handle
        ch.subscriberCount = subs
        ch.avatarImageUri = avatarUri
        ch.avatarInitials = initials
        ch.avatarColorHex = colorHex
        saveChannelObject(ch)
        liveSubCount = subs
        showChannelEditor = false
        showToast("Channel updated")
    }

    func updateCurrentChannelMonetization(_ monetized: Bool) {
        var ch = currentChannel
        ch.isMonetized = monetized
        saveChannelObject(ch)
    }

    func updateCurrentChannelGrowth(_ multiplier: Float) {
        var ch = currentChannel
        ch.growthMultiplier = multiplier
        ch.growthLabel = "\(String(format: "%.1f", multiplier))x Growth Rate"
        saveChannelObject(ch)
    }

    func resetCurrentChannelData() {
        let freshVideos = createDefaultVideos(for: currentChannel)
        videos = freshVideos
        storage.saveVideos(currentChannel.id, freshVideos)
        let freshComments = createInitialComments()
        comments = freshComments
        storage.saveComments(currentChannel.id, freshComments)
        storage.saveIsManualAnalytics(currentChannel.id, false)
        channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: freshVideos)
        storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
        showToast("Channel data reset")
    }

    func addChannel(
        name: String,
        handle: String,
        subs: Int64,
        colorHex: UInt64,
        growth: Float,
        email: String,
        isMonetized: Bool,
        contentFocus: ContentFocusType,
        region: AudienceRegion,
        manualRevUsd: Double?,
        manualViews28: Int64?,
        avatarUrl: String? = nil,
        youtubeUrl: String? = nil,
        youtubeId: String? = nil,
        importedVideos: [VideoItem] = []
    ) {
        let initials = String(name.split(separator: " ").compactMap { $0.first }.prefix(2)).uppercased()
        let newCh = ChannelInfo(
            id: "ch_\(UUID().uuidString.prefix(8))",
            name: name,
            handle: handle.hasPrefix("@") ? handle : "@\(handle)",
            avatarInitials: initials.isEmpty ? "YT" : initials,
            avatarColorHex: colorHex,
            isVerified: subs >= 10_000,
            subscriberCount: subs,
            totalVideos: max(importedVideos.count, 10),
            totalViews: manualViews28 ?? 15_000,
            nextMilestone: subs < 1000 ? 1000 : (subs < 10_000 ? 10_000 : (subs < 100_000 ? 100_000 : 1_000_000)),
            avatarImageUri: avatarUrl,
            growthMultiplier: growth,
            growthLabel: "\(String(format: "%.1f", growth))x Growth",
            email: email.isEmpty ? "aarifproplus@gmail.com" : email,
            isCustomCreated: true,
            isMonetized: isMonetized,
            contentFocus: contentFocus,
            youtubeChannelUrl: youtubeUrl,
            youtubeChannelId: youtubeId,
            manualRevenue28DaysUsd: manualRevUsd,
            manualViews28Days: manualViews28,
            audienceRegion: region
        )
        channelList.append(newCh)
        storage.saveChannels(channelList)
        if !importedVideos.isEmpty {
            storage.saveVideos(newCh.id, importedVideos)
        }
        switchChannel(newCh)
        showAddChannelDialog = false
    }

    func deleteChannel(_ ch: ChannelInfo) {
        guard channelList.count > 1 else {
            showToast("At least one channel is required")
            return
        }
        channelList.removeAll { $0.id == ch.id }
        storage.saveChannels(channelList)
        if currentChannel.id == ch.id {
            switchChannel(channelList[0])
        }
    }

    func manualRefreshCurrentChannel() {
        guard let url = currentChannel.youtubeChannelUrl, !url.isEmpty else { return }
        isChannelManualRefreshing = true
        channelRefreshStatusMessage = "Fetching latest YouTube stats..."
        Task {
            do {
                let imported = try await YouTubeChannelImporter.fetchChannel(from: url)
                var ch = currentChannel
                ch.name = imported.name
                ch.subscriberCount = imported.subscriberCount
                if let av = imported.avatarUrl { ch.avatarImageUri = av }
                saveChannelObject(ch)
                liveSubCount = ch.subscriberCount
                channelRefreshStatusMessage = "Synced \(imported.name) (\(FormatUtils.formatCompact(imported.subscriberCount)) subs)"
            } catch {
                channelRefreshStatusMessage = "Refresh failed: \(error.localizedDescription)"
            }
            isChannelManualRefreshing = false
        }
    }

    private func saveChannelObject(_ ch: ChannelInfo) {
        currentChannel = ch
        channelList = channelList.map { $0.id == ch.id ? ch : $0 }
        storage.saveChannels(channelList)
    }

    // MARK: Live Sub Counter & Confetti
    func simulateSubscriberBoost() {
        let boost = Int64.random(in: 5...25)
        liveSubCount += boost
        var ch = currentChannel
        ch.subscriberCount = liveSubCount
        saveChannelObject(ch)
        triggerConfetti()
    }

    func triggerConfetti() {
        showConfettiCelebration = true
        Task {
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            showConfettiCelebration = false
        }
    }

    // MARK: Video CRUD
    func openAddVideo() {
        showCreateMenu = false
        editingVideo = nil
        showVideoEditor = true
    }

    func openEditVideo(_ video: VideoItem) {
        editingVideo = video
        showVideoEditor = true
    }

    func saveVideoFull(_ video: VideoItem) {
        if let idx = videos.firstIndex(where: { $0.id == video.id }) {
            videos[idx] = video
        } else {
            videos.insert(video, at: 0)
        }
        videos = FormatUtils.computeRankingsInTen(videos)
        storage.saveVideos(currentChannel.id, videos)
        if !isManualAnalyticsActive() {
            channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: videos)
            storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
        }
        showVideoEditor = false
        editingVideo = nil
        showToast("Video saved")
    }

    func deleteVideo(_ video: VideoItem) {
        videos.removeAll { $0.id == video.id }
        videos = FormatUtils.computeRankingsInTen(videos)
        storage.saveVideos(currentChannel.id, videos)
        if selectedVideoForDetails?.id == video.id { selectedVideoForDetails = nil }
        if selectedVideoForAnalytics?.id == video.id { selectedVideoForAnalytics = nil }
        showToast("Video deleted")
    }

    func cycleVideoTrend(_ videoId: String, kind: String) {
        guard let idx = videos.firstIndex(where: { $0.id == videoId }) else { return }
        switch kind {
        case "views": videos[idx].viewsTrend = videos[idx].viewsTrend.next()
        case "ctr": videos[idx].ctrTrend = videos[idx].ctrTrend.next()
        case "duration": videos[idx].durationTrend = videos[idx].durationTrend.next()
        default: break
        }
        storage.saveVideos(currentChannel.id, videos)
    }

    // MARK: Comments CRUD
    func openAddComment() {
        showCreateMenu = false
        showAddCommentDialog = true
    }

    func addNewComment(videoId: String, videoTitle: String, authorName: String, text: String, isPost: Bool, authorAvatarUri: String?) {
        let colors: [UInt64] = [0xFF0288D1, 0xFF388E3C, 0xFF8D6E63, 0xFF6A1B9A, 0xFFE65100]
        let handle = authorName.hasPrefix("@") ? authorName : "@\(authorName.replacingOccurrences(of: " ", with: ""))"
        let item = CommentItem(
            id: "cm_\(UUID().uuidString.prefix(8))",
            videoId: videoId,
            videoTitle: videoTitle,
            authorName: authorName,
            authorHandle: handle,
            authorAvatarColor: colors.randomElement() ?? 0xFF1E88E5,
            text: text,
            timeAgo: "Just now",
            likesCount: 0,
            isPost: isPost,
            authorAvatarUri: authorAvatarUri
        )
        comments.insert(item, at: 0)
        storage.saveComments(currentChannel.id, comments)
        showAddCommentDialog = false
        showToast("Comment added")
    }

    func toggleCommentLike(_ id: String) {
        guard let idx = comments.firstIndex(where: { $0.id == id }) else { return }
        if comments[idx].isLiked {
            comments[idx].isLiked = false
            comments[idx].likesCount = max(0, comments[idx].likesCount - 1)
        } else {
            comments[idx].isLiked = true
            comments[idx].isDisliked = false
            comments[idx].likesCount += 1
        }
        storage.saveComments(currentChannel.id, comments)
    }

    func toggleCommentDislike(_ id: String) {
        guard let idx = comments.firstIndex(where: { $0.id == id }) else { return }
        comments[idx].isDisliked.toggle()
        if comments[idx].isDisliked && comments[idx].isLiked {
            comments[idx].isLiked = false
            comments[idx].likesCount = max(0, comments[idx].likesCount - 1)
        }
        storage.saveComments(currentChannel.id, comments)
    }

    func toggleCommentHeart(_ id: String) {
        guard let idx = comments.firstIndex(where: { $0.id == id }) else { return }
        comments[idx].hasCreatorHeart.toggle()
        storage.saveComments(currentChannel.id, comments)
    }

    func toggleCommentPin(_ id: String) {
        guard let idx = comments.firstIndex(where: { $0.id == id }) else { return }
        comments[idx].isPinned.toggle()
        storage.saveComments(currentChannel.id, comments)
    }

    func toggleCommentTranslation(_ id: String) {
        guard let idx = comments.firstIndex(where: { $0.id == id }) else { return }
        if comments[idx].translatedText == nil {
            comments[idx].translatedText = "Translated: \(comments[idx].text)"
        }
        comments[idx].isTranslated.toggle()
        storage.saveComments(currentChannel.id, comments)
    }

    func sendReply(commentId: String, text: String) {
        guard let idx = comments.firstIndex(where: { $0.id == commentId }) else { return }
        comments[idx].replies.append(text)
        storage.saveComments(currentChannel.id, comments)
        showToast("Reply sent")
    }

    func deleteComment(_ id: String) {
        comments.removeAll { $0.id == id }
        storage.saveComments(currentChannel.id, comments)
        showToast("Comment removed")
    }

    func generateSmartReply(for comment: CommentItem) -> String {
        let lower = comment.text.lowercased()
        if lower.contains("credit") { return "Free plan me monthly credits milte hain, naya video jaldi launga! 🙌" }
        if lower.contains("verify") { return "Description me step-by-step guide link hai, zaroor check karein!" }
        if lower.contains("vidio") || lower.contains("video") { return "Bahut jald next video aa rahi hai bhai, stay tuned! 🔥" }
        if lower.contains("cartoon") { return "Bilkul, is topic par full tutorial banata hoon!" }
        return "Thank you so much for watching and commenting, \(comment.authorName)! ❤️"
    }

    // MARK: Settings & Currency
    func setCurrency(_ currency: CurrencyType) {
        currencyType = currency
        storage.saveCurrencyType(currency)
        if !isManualAnalyticsActive() {
            channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: videos)
            storage.saveChannelAnalytics(currentChannel.id, channelAnalytics)
        }
    }

    func updateUsdToInrRate(_ rate: Double) {
        guard rate > 0 else { return }
        usdToInrRate = rate
        storage.saveUsdToInrRate(rate)
        if currencyType == .inr && !isManualAnalyticsActive() {
            channelAnalytics = buildAutoAnalytics(for: currentChannel, videos: videos)
        }
    }

    func toggleManualDate(_ enabled: Bool) {
        manualDateEnabled = enabled
        storage.saveManualDateEnabled(enabled)
        if !enabled {
            dateOffsetDays = 0
            storage.saveDateOffsetDays(0)
        }
        criteriaDataDate = FormatUtils.formatDate(getReferenceTimestamp())
        storage.saveCriteriaDate(criteriaDataDate)
    }

    func updateDateOffset(_ offset: Int64) {
        manualDateEnabled = true
        dateOffsetDays = offset
        storage.saveManualDateEnabled(true)
        storage.saveDateOffsetDays(offset)
        criteriaDataDate = FormatUtils.formatDate(getReferenceTimestamp())
        storage.saveCriteriaDate(criteriaDataDate)
    }

    func toggleContentSection(_ key: String) {
        if enabledContentSections.contains(key) && enabledContentSections.count > 1 {
            enabledContentSections.remove(key)
        } else {
            enabledContentSections.insert(key)
        }
        storage.saveEnabledContentSections(Array(enabledContentSections))
    }

    func updateCriteria(subs: Int64, watchHours: Double, shortsViews: Int64, date: String) {
        criteriaSubs = subs
        criteriaWatchHours = watchHours
        criteriaShortsViews = shortsViews
        criteriaDataDate = date
        storage.saveCriteriaSubs(subs)
        storage.saveCriteriaWatchHours(watchHours)
        storage.saveCriteriaShortsViews(shortsViews)
        storage.saveCriteriaDate(date)
        showToast("Eligibility criteria updated")
    }

    func markAllNotificationsRead() {
        notifications = notifications.map { n in var c = n; c.isRead = true; return c }
        storage.saveNotifications(notifications)
    }

    func updateGeographies(_ items: [GeographyItem]) {
        geographyList = items
        storage.saveGeographies(currentChannel.id, items)
    }

    func updateMonthlyEarnings(_ items: [MonthlyEarningItem]) {
        monthlyEarnings = items
        storage.saveMonthlyEarnings(currentChannel.id, items)
    }

    func saveCustomIcon(key: String, path: String?) {
        storage.saveCustomIcon(key, path: path)
        switch key {
        case "app_logo": customStudioLogoUri = path
        case "view": customViewIconUri = path
        case "like": customLikeIconUri = path
        case "dislike": customDislikeIconUri = path
        case "comment": customCommentIconUri = path
        case "heart": customHeartIconUri = path
        case "dashboard": customDashboardIconUri = path
        case "content": customContentIconUri = path
        case "analytics": customAnalyticsIconUri = path
        case "community": customCommunityIconUri = path
        case "earn": customEarnIconUri = path
        default: break
        }
    }

    func saveCustomNavLabel(key: String, label: String) {
        storage.saveCustomNavLabel(key, label: label)
        switch key {
        case "dashboard": customDashboardLabel = label
        case "content": customContentLabel = label
        case "analytics": customAnalyticsLabel = label
        case "community": customCommunityLabel = label
        case "earn": customEarnLabel = label
        default: break
        }
    }

    func openVideoDetails(_ video: VideoItem) {
        selectedVideoForDetails = video
        selectedVideoForAnalytics = nil
    }

    func openVideoAnalytics(_ video: VideoItem, initialTab: Int = 0) {
        selectedVideoForAnalytics = video
        videoAnalyticsInitialTab = initialTab
    }

    // MARK: Video Analytics Builder
    func buildVideoAnalytics(for video: VideoItem) -> VideoAnalyticsData {
        let watch = FormatUtils.calculateVideoWatchTimeHours(video)
        let subs = FormatUtils.calculateVideoSubscribers(video)
        let imps = max(120, video.views * 8)
        let rpm = FormatUtils.calculateVideoRpm(videoId: video.id, isShort: video.isShort, region: currentChannel.audienceRegion)
        return VideoAnalyticsData(
            videoId: video.id,
            views: video.views,
            watchTimeHours: watch,
            subscribersDelta: subs,
            estimatedRevenue: video.estimatedRevenue,
            impressions: imps,
            impressionsCtr: video.ctrPercent,
            avgViewDuration: video.avgViewDuration,
            avgPercentageViewed: video.isShort ? 84.5 : 38.2,
            uniqueViewers: max(1, Int64(Double(video.views) * 0.82)),
            returningViewers: max(1, Int64(Double(video.views) * 0.24)),
            newViewers: max(1, Int64(Double(video.views) * 0.58)),
            rankingInTen: video.rankingInTen,
            typicalViewsRange: "\(FormatUtils.formatCompact(max(10, video.views / 2))) – \(FormatUtils.formatCompact(max(20, video.views * 3 / 2)))",
            rpm: rpm,
            playbackCpm: rpm * 1.85,
            monetizedPlaybacks: max(1, Int64(Double(video.views) * 0.68)),
            viewsPoints: defaultWavePoints(count: 28, seed: abs(video.id.hashValue % 50) + 1),
            watchTimePoints: defaultWavePoints(count: 28, seed: abs(video.id.hashValue % 50) + 7),
            subscribersPoints: defaultWavePoints(count: 28, seed: abs(video.id.hashValue % 50) + 13),
            revenuePoints: defaultWavePoints(count: 28, seed: abs(video.id.hashValue % 50) + 21),
            retentionCurvePoints: defaultRetentionCurve(),
            likesPercentage: 97.2,
            retentionAt30s: video.isShort ? 82 : 68,
            realtime48hViews: max(8, Int(Double(video.views) * 0.14)),
            realtime60mViews: max(1, Int(Double(video.views) * 0.015)),
            realtimeBars: defaultRealtimeBars(count: 24, seed: abs(video.id.hashValue % 30) + 3)
        )
    }

    // MARK: Default Data Builders (EXACT match to Android StudioViewModel.kt)
    private func createDefaultVideos(for channel: ChannelInfo) -> [VideoItem] {
        let prefix = channel.id == "c1" ? "" : "\(channel.id)_"
        let mult: Int64 = channel.id == "c_pro" ? 1000 : (channel.id == "c_ashiq" ? 100 : 1)
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let hour: Int64 = 3_600_000
        let day: Int64 = 86_400_000
        let reg = channel.audienceRegion

        let list: [VideoItem] = [
            // 5 Long-form Videos
            VideoItem(
                id: "\(prefix)v1",
                title: "Get Gemini Ai Plus 12 Months Without Student ID (Veo 3, Flow ...",
                description: "Get Gemini Ai Plus 12 months free plan step by step without student ID (Veo 3, Flow, Nano).",
                type: .video, durationText: "6:59",
                views: 154 * mult, likes: 12 * mult, commentsCount: Int(2 * mult),
                publishTimeAgo: "39 days ago", publishDate: "August 24, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)v1", views: 154 * mult, isShort: false, isMonetized: true, region: reg),
                ctrPercent: 10.2, avgViewDuration: "1:28", rankingInTen: 5,
                thumbnailStartColor: 0xFF1565C0, thumbnailEndColor: 0xFF0D47A1,
                thumbnailCategory: "GEMINI AI", viewsTrend: .check, ctrTrend: .check, durationTrend: .down,
                isViewsUp: true, isCtrUp: true, isDurationUp: false,
                thumbnailBadge: "WITHOUT STUDENT ID", isShort: false,
                tags: ["Gemini AI", "Free AI", "Google AI", "Veo 3"],
                publishTimestamp: now - 39 * day - 5 * hour
            ),
            VideoItem(
                id: "\(prefix)v2",
                title: "Viral Alex AI Voice Generate | Free Voice AI Tutorial",
                description: "Viral Alex AI Voice Generate Free tutorial without limitations.",
                type: .video, durationText: "6:18",
                views: 171 * mult, likes: 14 * mult, commentsCount: Int(8 * mult),
                publishTimeAgo: "3 days ago", publishDate: "Aug 25, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)v2", views: 171 * mult, isShort: false, isMonetized: true, region: reg),
                ctrPercent: 9.8, avgViewDuration: "3:22", rankingInTen: 2,
                thumbnailStartColor: 0xFF4A148C, thumbnailEndColor: 0xFF311B92,
                thumbnailCategory: "ALEX AI", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "VIRAL VOICE", isShort: false,
                tags: ["Alex AI", "Viral Voice", "Free", "Audio"],
                publishTimestamp: now - 3 * day
            ),
            VideoItem(
                id: "\(prefix)v3",
                title: "DOWNLOAD SORA 2 in Android Mobile (Step by Step)",
                description: "Download Sora 2 in Android Mobile with invite code step by step.",
                type: .video, durationText: "9:05",
                views: 137 * mult, likes: 11 * mult, commentsCount: Int(6 * mult),
                publishTimeAgo: "7 days ago", publishDate: "Aug 21, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)v3", views: 137 * mult, isShort: false, isMonetized: true, region: reg),
                ctrPercent: 8.5, avgViewDuration: "4:01", rankingInTen: 3,
                thumbnailStartColor: 0xFF1B5E20, thumbnailEndColor: 0xFF004D40,
                thumbnailCategory: "AI AUDIO", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "SORA 2", isShort: false,
                tags: ["Sora 2", "AI Video", "Android"],
                publishTimestamp: now - 7 * day
            ),
            VideoItem(
                id: "\(prefix)v4",
                title: "Get Gemini Ai Plus 12 Months Without Credit Card",
                description: "Get Gemini Ai Plus 12 months free plan step by step without credit card.",
                type: .video, durationText: "7:20",
                views: 95 * mult, likes: 8 * mult, commentsCount: Int(5 * mult),
                publishTimeAgo: "14 days ago", publishDate: "Aug 14, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)v4", views: 95 * mult, isShort: false, isMonetized: true, region: reg),
                ctrPercent: 7.9, avgViewDuration: "3:40", rankingInTen: 4,
                thumbnailStartColor: 0xFF006064, thumbnailEndColor: 0xFF004D40,
                thumbnailCategory: "GEMINI", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "12 MONTHS FREE", isShort: false,
                tags: ["Gemini AI", "Free AI", "Google AI"],
                publishTimestamp: now - 14 * day
            ),
            VideoItem(
                id: "\(prefix)v5",
                title: "2D Animation Videos Kaise Banaye (Full Course)",
                description: "2D Animation videos step by step complete course for YouTube.",
                type: .video, durationText: "14:30",
                views: 84 * mult, likes: 7 * mult, commentsCount: Int(4 * mult),
                publishTimeAgo: "21 days ago", publishDate: "Aug 07, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)v5", views: 84 * mult, isShort: false, isMonetized: true, region: reg),
                ctrPercent: 6.8, avgViewDuration: "6:10", rankingInTen: 5,
                thumbnailStartColor: 0xFFE65100, thumbnailEndColor: 0xFFBF360C,
                thumbnailCategory: "2D ANIMATION", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "FULL COURSE", isShort: false,
                tags: ["Animation", "2D Cartoon", "Course"],
                publishTimestamp: now - 21 * day
            ),
            // 5 Shorts
            VideoItem(
                id: "\(prefix)s1",
                title: "Create Action Scene with Own Face in Seedance #shorts",
                description: "Create action scenes with your own face using Seedance AI in seconds.",
                type: .short, durationText: "0:58",
                views: 2300 * mult, likes: 142 * mult, commentsCount: Int(28 * mult),
                publishTimeAgo: "12 hours ago", publishDate: "Today",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)s1", views: 2300 * mult, isShort: true, isMonetized: true, region: reg),
                ctrPercent: 14.2, avgViewDuration: "0:50", rankingInTen: 1,
                thumbnailStartColor: 0xFF6A1B9A, thumbnailEndColor: 0xFF8E24AA,
                thumbnailCategory: "SEEDANCE", viewsTrend: .up, ctrTrend: .up, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "FACE SWAP", isShort: true,
                tags: ["Shorts", "FaceSwap", "AI"],
                publishTimestamp: now - 12 * hour
            ),
            VideoItem(
                id: "\(prefix)s2",
                title: "Sora 2 Invite Code #shorts #sora2",
                description: "Get Sora 2 invite code immediately with this quick tip.",
                type: .short, durationText: "0:45",
                views: 1850 * mult, likes: 98 * mult, commentsCount: Int(19 * mult),
                publishTimeAgo: "2 days ago", publishDate: "Aug 26, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)s2", views: 1850 * mult, isShort: true, isMonetized: true, region: reg),
                ctrPercent: 12.8, avgViewDuration: "0:42", rankingInTen: 2,
                thumbnailStartColor: 0xFF311B92, thumbnailEndColor: 0xFF512DA8,
                thumbnailCategory: "SORA 2", viewsTrend: .up, ctrTrend: .up, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "INVITE CODE", isShort: true,
                tags: ["Shorts", "Sora2", "Invite"],
                publishTimestamp: now - 2 * day
            ),
            VideoItem(
                id: "\(prefix)s3",
                title: "Tiny ladies making giant Bitter gourd #miniature #shorts",
                description: "Tiny ladies making giant bitter gourd cooking miniature art video.",
                type: .short, durationText: "0:38",
                views: 1420 * mult, likes: 76 * mult, commentsCount: Int(14 * mult),
                publishTimeAgo: "5 days ago", publishDate: "Aug 23, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)s3", views: 1420 * mult, isShort: true, isMonetized: true, region: reg),
                ctrPercent: 10.5, avgViewDuration: "0:35", rankingInTen: 3,
                thumbnailStartColor: 0xFF004D40, thumbnailEndColor: 0xFF00796B,
                thumbnailCategory: "MINIATURE", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "TINY ART", isShort: true,
                tags: ["Shorts", "Miniature", "Viral"],
                publishTimestamp: now - 5 * day
            ),
            VideoItem(
                id: "\(prefix)s4",
                title: "Create Viral Horror Story Videos Free #shorts",
                description: "Create viral horror story videos using AI narration and 3D scenes.",
                type: .short, durationText: "0:52",
                views: 980 * mult, likes: 54 * mult, commentsCount: Int(11 * mult),
                publishTimeAgo: "10 days ago", publishDate: "Aug 18, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)s4", views: 980 * mult, isShort: true, isMonetized: true, region: reg),
                ctrPercent: 9.2, avgViewDuration: "0:46", rankingInTen: 4,
                thumbnailStartColor: 0xFF212121, thumbnailEndColor: 0xFF424242,
                thumbnailCategory: "HORROR", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "VIRAL STORY", isShort: true,
                tags: ["Shorts", "Horror", "Story"],
                publishTimestamp: now - 10 * day
            ),
            VideoItem(
                id: "\(prefix)s5",
                title: "Feeding my pet #asmr #weirdfacts #shorts",
                description: "Feeding weird exotic pet ASMR sound bites.",
                type: .short, durationText: "0:29",
                views: 650 * mult, likes: 39 * mult, commentsCount: Int(7 * mult),
                publishTimeAgo: "18 days ago", publishDate: "Aug 10, 2026",
                visibility: .isPublic, monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: "\(prefix)s5", views: 650 * mult, isShort: true, isMonetized: true, region: reg),
                ctrPercent: 8.1, avgViewDuration: "0:28", rankingInTen: 5,
                thumbnailStartColor: 0xFF880E4F, thumbnailEndColor: 0xFFAD1457,
                thumbnailCategory: "PET ASMR", viewsTrend: .up, ctrTrend: .check, durationTrend: .up,
                isViewsUp: true, isCtrUp: true, isDurationUp: true,
                thumbnailBadge: "WEIRD FACTS", isShort: true,
                tags: ["Shorts", "ASMR", "Pets"],
                publishTimestamp: now - 18 * day
            )
        ]
        return list.sorted { $0.publishTimestamp > $1.publishTimestamp }
    }

    private func createInitialComments() -> [CommentItem] {
        [
            CommentItem(
                id: "c_1", videoId: "s2", videoTitle: "Sora 2 Invite Code #shorts #sora2",
                authorName: "bhejafry22", authorHandle: "@bhejafry22", authorAvatarColor: 0xFF0288D1,
                text: "Vidio nhi bnate tum ab kyu", timeAgo: "3 weeks ago", likesCount: 0,
                hasCreatorHeart: false, hasYouTubeBadge: true,
                videoThumbnailColor: 0xFF6A1B9A, videoThumbnailEndColor: 0xFF8E24AA, isShort: true,
                quickReplies: ["Jaldi launga bhai!", "Busy tha, ab regular!"]
            ),
            CommentItem(
                id: "c_2", videoId: "post_1", videoTitle: "Viral Topic Batao Guys Video Banane Ke Liye 👇🙏",
                authorName: "Harshverma1-p3f", authorHandle: "@Harshverma1-p3f", authorAvatarColor: 0xFF263238,
                text: "Jagannath cartoon video free mein Kaise bane hai", timeAgo: "1 month ago", likesCount: 0,
                isPost: true, videoThumbnailColor: 0xFF37474F, videoThumbnailEndColor: 0xFF212121,
                quickReplies: ["Tutorial jald aayega!", "Good idea bhai!"]
            ),
            CommentItem(
                id: "c_3", videoId: "v1", videoTitle: "Get Gemini Ai Plus 12 Months Without Student ID (Veo 3, Flow ...",
                authorName: "@FazeelatZaidi", authorHandle: "@FazeelatZaidi", authorAvatarColor: 0xFF388E3C,
                text: "Verify bhi karna hai student status ko woh kaise kare", timeAgo: "1 month ago", likesCount: 1,
                hasCreatorHeart: true, videoThumbnailColor: 0xFF1565C0, videoThumbnailEndColor: 0xFF0D47A1,
                quickReplies: ["Video me bataya hai!", "Thanks for asking!"]
            ),
            CommentItem(
                id: "c_4", videoId: "v1", videoTitle: "Get Gemini Ai Plus 12 Months Without Student ID (Veo 3, Flow ...",
                authorName: "@swarajdubey324", authorHandle: "@swarajdubey324", authorAvatarColor: 0xFF8D6E63,
                text: "Bhai kitne credit milte hai Gemini AI plus mein", timeAgo: "1 month ago", likesCount: 2,
                hasCreatorHeart: true, videoThumbnailColor: 0xFF1565C0, videoThumbnailEndColor: 0xFF0D47A1,
                quickReplies: ["1000 credits monthly!", "Thanks bhai!"]
            )
        ]
    }

    private func createInitialNotifications() -> [NotificationItem] {
        [
            NotificationItem(id: "n1", title: "Channel Update 🚀", message: "Your channel MrAarif reached 6,820 subscribers! Keep creating engaging videos.", timeAgo: "2h ago", isRead: false, iconType: "milestone"),
            NotificationItem(id: "n2", title: "Estimated Earnings Updated 💰", message: "Your 28-day estimated revenue is updated to $0.84.", timeAgo: "1d ago", isRead: false, iconType: "earnings"),
            NotificationItem(id: "n3", title: "New Comment 💬", message: "bhejafry22 commented on Sora 2 Invite Code #shorts", timeAgo: "3d ago", isRead: true, iconType: "comment"),
            NotificationItem(id: "n4", title: "Creator Tip 💡", message: "Shorts posted between 6 PM and 9 PM get 24% higher initial reach.", timeAgo: "1w ago", isRead: true, iconType: "tips")
        ]
    }

    private func createDefaultGeographies(_ region: AudienceRegion) -> [GeographyItem] {
        if region == .usa {
            return [
                GeographyItem(id: "g1", countryName: "United States", flagEmoji: "🇺🇸", percentage: 58.4),
                GeographyItem(id: "g2", countryName: "United Kingdom", flagEmoji: "🇬🇧", percentage: 12.1),
                GeographyItem(id: "g3", countryName: "Canada", flagEmoji: "🇨🇦", percentage: 9.8),
                GeographyItem(id: "g4", countryName: "Australia", flagEmoji: "🇦🇺", percentage: 6.2),
                GeographyItem(id: "g5", countryName: "India", flagEmoji: "🇮🇳", percentage: 5.4)
            ]
        }
        return [
            GeographyItem(id: "g1", countryName: "India", flagEmoji: "🇮🇳", percentage: 64.2),
            GeographyItem(id: "g2", countryName: "Pakistan", flagEmoji: "🇵🇰", percentage: 11.5),
            GeographyItem(id: "g3", countryName: "United States", flagEmoji: "🇺🇸", percentage: 7.8),
            GeographyItem(id: "g4", countryName: "Bangladesh", flagEmoji: "🇧🇩", percentage: 5.4),
            GeographyItem(id: "g5", countryName: "Saudi Arabia", flagEmoji: "🇸🇦", percentage: 3.1)
        ]
    }

    private func createDefaultHowViewersFind() -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "t1", title: "Browse features", percentage: 41.2, rank: 1),
            AnalyticsBreakdownItem(id: "t2", title: "YouTube search", percentage: 28.5, rank: 2),
            AnalyticsBreakdownItem(id: "t3", title: "Shorts feed", percentage: 18.4, rank: 3),
            AnalyticsBreakdownItem(id: "t4", title: "Suggested videos", percentage: 7.6, rank: 4),
            AnalyticsBreakdownItem(id: "t5", title: "External", percentage: 4.3, rank: 5)
        ]
    }

    private func createDefaultExternalSites() -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "e1", title: "WhatsApp", percentage: 42.1, rank: 1),
            AnalyticsBreakdownItem(id: "e2", title: "Google Search", percentage: 26.8, rank: 2),
            AnalyticsBreakdownItem(id: "e3", title: "Telegram", percentage: 18.3, rank: 3),
            AnalyticsBreakdownItem(id: "e4", title: "Instagram", percentage: 12.8, rank: 4)
        ]
    }

    private func createDefaultSearchTerms() -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "s1", title: "gemini ai plus free", percentage: 28.4, rank: 1),
            AnalyticsBreakdownItem(id: "s2", title: "sora 2 invite code", percentage: 22.1, rank: 2),
            AnalyticsBreakdownItem(id: "s3", title: "alex ai voice generator", percentage: 16.5, rank: 3),
            AnalyticsBreakdownItem(id: "s4", title: "2d animation kaise banaye", percentage: 12.9, rank: 4)
        ]
    }

    private func createDefaultSubtitles(_ region: AudienceRegion) -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "sub1", title: "No subtitles", percentage: 71.2, rank: 1),
            AnalyticsBreakdownItem(id: "sub2", title: region == .usa ? "English (auto-generated)" : "Hindi (auto-generated)", percentage: 21.8, rank: 2),
            AnalyticsBreakdownItem(id: "sub3", title: "English", percentage: 7.0, rank: 3)
        ]
    }

    private func createDefaultHowYouMakeMoney() -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "m1", title: "Watch page ads", percentage: 68.4, rank: 1),
            AnalyticsBreakdownItem(id: "m2", title: "Shorts feed ads", percentage: 19.2, rank: 2),
            AnalyticsBreakdownItem(id: "m3", title: "Supers & Memberships", percentage: 8.1, rank: 3),
            AnalyticsBreakdownItem(id: "m4", title: "YouTube Premium", percentage: 4.3, rank: 4)
        ]
    }

    private func createDefaultAdTypes() -> [AnalyticsBreakdownItem] {
        [
            AnalyticsBreakdownItem(id: "a1", title: "Skippable video ads", percentage: 56.2, rank: 1),
            AnalyticsBreakdownItem(id: "a2", title: "Non-skippable video ads", percentage: 21.4, rank: 2),
            AnalyticsBreakdownItem(id: "a3", title: "Display ads", percentage: 14.1, rank: 3),
            AnalyticsBreakdownItem(id: "a4", title: "Bumper ads", percentage: 8.3, rank: 4)
        ]
    }

    private func createDefaultMonthlyEarnings() -> [MonthlyEarningItem] {
        let months = FormatUtils.getLast6Months(referenceTimestamp: getReferenceTimestamp())
        let amounts: [Double] = [0.91, 1.01, 0.75, 1.06, 1.11, 2.64]
        let fracs: [Float] = [0.85, 0.68, 0.56, 0.44, 0.35, 0.25]
        return zip(months.indices, months).map { idx, m in
            MonthlyEarningItem(id: "me_\(idx)", month: m, amount: amounts[idx], progressFraction: fracs[idx])
        }
    }

    private func createSpotlightMembers() -> [CommunitySpotlightMember] {
        [
            CommunitySpotlightMember(id: "sp1", name: "bhejafry22", handle: "@bhejafry22", avatarColor: 0xFF0288D1, commentsCount: 14),
            CommunitySpotlightMember(id: "sp2", name: "FazeelatZaidi", handle: "@FazeelatZaidi", avatarColor: 0xFF388E3C, commentsCount: 9),
            CommunitySpotlightMember(id: "sp3", name: "swarajdubey324", handle: "@swarajdubey324", avatarColor: 0xFF8D6E63, commentsCount: 7),
            CommunitySpotlightMember(id: "sp4", name: "Harshverma1", handle: "@Harshverma1-p3f", avatarColor: 0xFF263238, commentsCount: 5)
        ]
    }

    private func defaultWavePoints(count: Int, seed: Int) -> [Float] {
        (0..<count).map { i in
            let t = Float(i) / Float(max(1, count - 1))
            let v = 0.42 + 0.28 * sin(t * 9.0 + Float(seed)) + 0.16 * cos(t * 17.0 + Float(seed) * 0.7)
            return min(0.95, max(0.08, v))
        }
    }

    private func defaultRealtimeBars(count: Int, seed: Int) -> [Float] {
        (0..<count).map { i in
            let v = 0.30 + 0.55 * abs(sin(Float(i + seed) * 0.65)) * (0.6 + 0.4 * Float(i) / Float(count))
            return min(1.0, max(0.08, v))
        }
    }

    private func defaultRetentionCurve() -> [Float] {
        [1.0, 0.86, 0.74, 0.68, 0.63, 0.59, 0.55, 0.52, 0.49, 0.47, 0.45, 0.42, 0.39, 0.36, 0.33, 0.29]
    }
}
