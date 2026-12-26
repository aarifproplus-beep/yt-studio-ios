import Foundation

enum StudioTab: String, CaseIterable, Identifiable, Codable {
    case dashboard = "Dashboard"
    case content = "Content"
    case analytics = "Analytics"
    case comments = "Community"
    case earn = "Earn"

    var id: String { rawValue }
    var title: String { rawValue }
}

enum DetailScreenType: String, CaseIterable, Identifiable, Codable {
    case realtime
    case views
    case watchTime
    case subscribers
    case revenue
    case geography

    var id: String { rawValue }
}

enum TimeRange: String, CaseIterable, Identifiable, Codable {
    case days7 = "Last 7 days"
    case days28 = "Last 28 days"
    case days90 = "Last 90 days"
    case days365 = "Last 365 days"
    case lifetime = "Lifetime"

    var id: String { rawValue }
    var label: String { rawValue }

    var days: Int {
        switch self {
        case .days7: return 7
        case .days28: return 28
        case .days90: return 90
        case .days365: return 365
        case .lifetime: return 1000
        }
    }
}

enum VideoType: String, CaseIterable, Identifiable, Codable {
    case video = "Videos"
    case short = "Shorts"
    case live = "Live"
    case collaboration = "Collaborations"
    case playlist = "Playlists"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum Visibility: String, CaseIterable, Identifiable, Codable {
    case isPublic = "Public"
    case unlisted = "Unlisted"
    case isPrivate = "Private"
    case draft = "Draft"
    case scheduled = "Scheduled"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum MonetizationStatus: String, CaseIterable, Identifiable, Codable {
    case monetized = "Monetized"
    case limited = "Limited"
    case off = "Off"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum MetricTrend: String, CaseIterable, Codable {
    case up = "Up Arrow"
    case check = "Checkmark"
    case down = "Down Arrow"
    case none = "None"

    func next() -> MetricTrend {
        switch self {
        case .up: return .down
        case .down: return .check
        case .check: return .up
        case .none: return .up
        }
    }
}

enum CurrencyType: String, CaseIterable, Identifiable, Codable {
    case usd = "USD"
    case inr = "INR"

    var id: String { rawValue }
    var code: String { rawValue }
    var symbol: String { self == .usd ? "$" : "₹" }
    var displayName: String { self == .usd ? "USD - US Dollar" : "INR - Indian Rupee" }
}

enum ContentFocusType: String, CaseIterable, Identifiable, Codable {
    case both = "Both (Videos & Shorts)"
    case shortsOnly = "Shorts only"
    case longOnly = "Long videos only"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

enum AudienceRegion: String, CaseIterable, Identifiable, Codable {
    case india = "India"
    case usa = "USA"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

enum RealtimeTimeFilter: String, CaseIterable, Identifiable, Codable {
    case min60 = "60 MIN"
    case hrs48 = "48 HRS"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum RealtimeContentFilter: String, CaseIterable, Identifiable, Codable {
    case all = "All"
    case videos = "Videos"
    case shorts = "Shorts"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum ContentSortOption: String, CaseIterable, Identifiable {
    case mostRecent = "Sort by"
    case mostViewed = "Most viewed"
    case highestLikes = "Highest likes"
    case highestRevenue = "Highest revenue"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum VideoMetricDetailType: String, Identifiable {
    case views = "Views"
    case watchTime = "Watch time (hours)"
    case subscribers = "Subscribers"
    case impressions = "Impressions"
    case ctr = "Impressions click-through rate"
    case avgDuration = "Average view duration"
    case uniqueViewers = "Unique viewers"
    case likes = "Likes"

    var id: String { rawValue }
}

struct ChannelInfo: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var handle: String
    var avatarInitials: String
    var avatarColorHex: UInt64
    var isVerified: Bool = true
    var subscriberCount: Int64
    var totalVideos: Int
    var totalViews: Int64
    var nextMilestone: Int64 = 100_000
    var avatarImageUri: String? = nullString
    var growthMultiplier: Float = 1.0
    var growthLabel: String = "Slow growth (1x)"
    var email: String = "aarifproplus@gmail.com"
    var isCustomCreated: Bool = false
    var isRemoved: Bool = false
    var statusText: String? = nil
    var isMonetized: Bool = true
    var contentFocus: ContentFocusType = .both
    var youtubeChannelUrl: String? = nil
    var youtubeChannelId: String? = nil
    var manualRevenue28DaysUsd: Double? = nil
    var manualViews28Days: Int64? = nil
    var audienceRegion: AudienceRegion = .india
    var isManualMode: Bool = false
    var manualWatchTime28Hours: Double? = nil

    private static let nullString: String? = nil
}

struct ChannelAnalyticsData: Codable, Equatable {
    var timeRangeLabel: String = "Last 28 days"
    var metric1Title: String = "Views"
    var metric1Value: String = "1.3K"
    var metric1Subtitle: String = "512 less than usual"
    var metric1Trend: MetricTrend = .down
    var metric2Title: String = "Watch time (hours)"
    var metric2Value: String = "24.9"
    var metric2Subtitle: String = "About the same as usual"
    var metric2Trend: MetricTrend = .check
    var metric3Title: String = "Subscribers"
    var metric3Value: String = "-21"
    var metric3Subtitle: String = "38% more than previous 28 days"
    var metric3Trend: MetricTrend = .up
    var metric4Title: String = "Estimated revenue"
    var metric4Value: String = "$0.84"
    var metric4Subtitle: String = "About the same as previous 28 days"
    var metric4Trend: MetricTrend = .check
    var metric5Title: String = "Impressions"
    var metric5Value: String = "12.4K"
    var metric5Subtitle: String = "1.2K more than usual"
    var metric5Trend: MetricTrend = .up
}

struct VideoItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var description: String = ""
    var type: VideoType
    var durationText: String
    var views: Int64
    var likes: Int64
    var commentsCount: Int
    var publishTimeAgo: String
    var publishDate: String
    var visibility: Visibility
    var monetization: MonetizationStatus
    var estimatedRevenue: Double
    var ctrPercent: Double
    var avgViewDuration: String
    var rankingInTen: Int
    var thumbnailStartColor: UInt64
    var thumbnailEndColor: UInt64
    var thumbnailCategory: String
    var viewsTrend: MetricTrend = .down
    var ctrTrend: MetricTrend = .up
    var durationTrend: MetricTrend = .down
    var isViewsUp: Bool = false
    var isCtrUp: Bool = true
    var isDurationUp: Bool = false
    var thumbnailBadge: String? = nil
    var isShort: Bool = false
    var tags: [String] = []
    var thumbnailUri: String? = nil
    var collabChannelName: String? = nil
    var playlistItemCount: Int = 0
    var publishTimestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var youtubeUrl: String? = nil
    var youtubeVideoId: String? = nil
    var views28Days: Int64? = nil
    var revenue28Days: Double? = nil

    func resolvedYoutubeUrl() -> String {
        if let u = youtubeUrl, !u.trimmingCharacters(in: .whitespaces).isEmpty {
            return u
        }
        let vid = (youtubeVideoId?.isEmpty == false) ? youtubeVideoId! : id
        if isShort || type == .short {
            return "https://www.youtube.com/shorts/\(vid)"
        }
        return "https://youtu.be/\(vid)"
    }
}

struct RealtimeVideoDetailItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var isShort: Bool = true
    var views60m: Int
    var views48h: Int
    var thumbnailUri: String? = nil
    var thumbnailStartColor: UInt64 = 0xFF37474F
    var thumbnailEndColor: UInt64 = 0xFF212121
    var thumbnailBadge: String? = nil
    var bars60m: [Float] = []
    var bars48h: [Float] = []
}

struct CommentItem: Identifiable, Codable, Equatable {
    var id: String
    var videoId: String
    var videoTitle: String
    var authorName: String
    var authorHandle: String
    var authorAvatarColor: UInt64
    var text: String
    var timeAgo: String
    var likesCount: Int
    var isLiked: Bool = false
    var isDisliked: Bool = false
    var hasCreatorHeart: Bool = false
    var isPinned: Bool = false
    var isHeldForReview: Bool = false
    var isPost: Bool = false
    var hasYouTubeBadge: Bool = false
    var videoThumbnailColor: UInt64 = 0xFF4A148C
    var videoThumbnailEndColor: UInt64 = 0xFF1A237E
    var replies: [String] = []
    var authorAvatarUri: String? = nil
    var isShort: Bool = false
    var quickReplies: [String] = []
    var translatedText: String? = nil
    var isTranslated: Bool = false
    var createdAtTimestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var videoThumbnailUri: String? = nil
}

struct CommunitySpotlightMember: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var handle: String
    var avatarColor: UInt64
    var commentsCount: Int
    var hasBadge: Bool = true
    var avatarUri: String? = nil
}

struct NotificationItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var message: String
    var timeAgo: String
    var isRead: Bool
    var iconType: String // "milestone", "earnings", "comment", "tips"
}

struct GeographyItem: Identifiable, Codable, Equatable {
    var id: String
    var countryName: String
    var flagEmoji: String
    var percentage: Double
}

struct AnalyticsBreakdownItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var percentage: Double
    var rank: Int = 1
}

struct MonthlyEarningItem: Identifiable, Codable, Equatable {
    var id: String
    var month: String
    var amount: Double
    var progressFraction: Float = 0.5
}

struct RevenuePerformanceItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var amount: Double
    var isShort: Bool = false
    var views: Int64 = 0
    var thumbnailUri: String? = nil
    var thumbnailStartColor: UInt64 = 0xFF1E88E5
    var thumbnailEndColor: UInt64 = 0xFF6A1B9A
}

struct ContentCarouselStats: Codable, Equatable {
    var newViewersVideos: Int64 = 516
    var newViewersShorts: Int64 = 78
    var returningViewersVideos: Int64 = 284
    var returningViewersShorts: Int64 = 42
    var subscribersVideos: Int64 = 12
    var subscribersShorts: Int64 = 4
}

struct ContentViewDistributionStats: Codable, Equatable {
    var videosViews: Int64 = 1100
    var shortsViews: Int64 = 199
    var postsViews: Int64 = 54
}

struct ContentTypicalViewsStats: Codable, Equatable {
    var shortsRange: String = "1.2K – 2.0K"
    var videosRange: String = "140 – 580"
}

struct AgeGenderAnalytics: Codable, Equatable {
    var malePercent: Double = 78.4
    var femalePercent: Double = 21.6
    var age13_17: Double = 4.2
    var age18_24: Double = 38.6
    var age25_34: Double = 41.2
    var age35_44: Double = 12.1
    var age45_54: Double = 3.9
}

struct VideoAnalyticsData: Codable, Equatable {
    var videoId: String
    var views: Int64 = 1200
    var watchTimeHours: Double = 64.2
    var subscribersDelta: Int = 14
    var estimatedRevenue: Double = 4.82
    var impressions: Int64 = 18400
    var impressionsCtr: Double = 5.4
    var avgViewDuration: String = "3:15"
    var avgPercentageViewed: Double = 34.2
    var uniqueViewers: Int64 = 980
    var returningViewers: Int64 = 280
    var newViewers: Int64 = 700
    var rankingInTen: Int = 1
    var typicalViewsRange: String = "800 - 1.5K"
    var typicalCtrRange: String = "4.0% - 6.0%"
    var typicalDurationRange: String = "2:30 - 3:45"
    var typicalRevenueRange: String = "$2.50 - $6.00"
    var rpm: Double = 1.85
    var playbackCpm: Double = 3.40
    var monetizedPlaybacks: Int64 = 890
    var viewsPoints: [Float] = []
    var watchTimePoints: [Float] = []
    var subscribersPoints: [Float] = []
    var revenuePoints: [Float] = []
    var retentionCurvePoints: [Float] = []
    var ageGenderData: AgeGenderAnalytics = AgeGenderAnalytics()
    var likesPercentage: Double = 98.4
    var retentionAt30s: Int = 71
    var realtime48hViews: Int = 142
    var realtime60mViews: Int = 18
    var realtimeBars: [Float] = []
}

struct ActiveEqualizerState: Identifiable {
    let id = UUID()
    let title: String
    let metricKey: String
    let initialPoints: [Float]
    let accentColorHex: UInt64
    let baseTotalValue: Double
}

struct ImportedYouTubeChannel {
    var name: String
    var handle: String
    var channelId: String
    var channelUrl: String
    var subscriberCount: Int64
    var totalVideos: Int
    var avatarUrl: String?
    var videos: [VideoItem]
}
