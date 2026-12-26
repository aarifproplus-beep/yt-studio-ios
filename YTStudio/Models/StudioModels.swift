import Foundation

enum StudioTab: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case content = "Content"
    case analytics = "Analytics"
    case comments = "Comments"
    case earn = "Earn"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .content: return "play.rectangle.fill"
        case .analytics: return "chart.bar.xaxis"
        case .comments: return "bubble.left.and.bubble.right.fill"
        case .earn: return "dollarsign.circle.fill"
        }
    }
}

enum TimeRange: String, CaseIterable, Identifiable {
    case days7 = "Last 7 days"
    case days28 = "Last 28 days"
    case days90 = "Last 90 days"
    case days365 = "Last 365 days"
    case lifetime = "Lifetime"

    var id: String { rawValue }
}

enum VideoType: String, CaseIterable, Identifiable {
    case video = "Videos"
    case short = "Shorts"
    case live = "Live"

    var id: String { rawValue }
}

enum Visibility: String {
    case isPublic = "Public"
    case unlisted = "Unlisted"
    case isPrivate = "Private"
    case draft = "Draft"
    case scheduled = "Scheduled"
}

enum MonetizationStatus: String {
    case monetized = "Monetized"
    case limited = "Limited"
    case off = "Off"
}

enum MetricTrend: String {
    case up
    case check
    case down
    case none
}

enum CurrencyType: String, CaseIterable, Identifiable {
    case usd = "USD"
    case inr = "INR"

    var id: String { rawValue }
    var symbol: String { self == .usd ? "$" : "₹" }
    var rateFromUsd: Double { self == .usd ? 1.0 : 94.90 }
}

struct ChannelInfo: Identifiable {
    let id: String
    var name: String
    var handle: String
    var avatarInitials: String
    var avatarColorHex: UInt64
    var isVerified: Bool = true
    var subscriberCount: Int
    var totalVideos: Int
    var totalViews: Int
    var nextMilestone: Int = 100_000
    var email: String = "aarifproplus@gmail.com"
    var isMonetized: Bool = true
}

struct ChannelMetric: Identifiable {
    let id = UUID()
    var title: String
    var value: String
    var subtitle: String
    var trend: MetricTrend
}

struct VideoItem: Identifiable {
    let id: String
    var title: String
    var description: String
    var type: VideoType
    var durationText: String
    var views: Int
    var likes: Int
    var commentsCount: Int
    var publishTimeAgo: String
    var visibility: Visibility
    var monetization: MonetizationStatus
    var estimatedRevenueUsd: Double
    var ctrPercent: Double
    var avgViewDuration: String
    var rankingInTen: Int
    var startColorHex: UInt64
    var endColorHex: UInt64
}

struct CommentItem: Identifiable {
    let id: String
    var authorName: String
    var authorHandle: String
    var text: String
    var timeAgo: String
    var videoTitle: String
    var likes: Int
    var isHearted: Bool = false
    var replyText: String? = nil
}

struct RealtimeBar: Identifiable {
    let id: Int
    let views: Double
}
