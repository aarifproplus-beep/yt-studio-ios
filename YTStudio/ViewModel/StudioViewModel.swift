import Foundation
import SwiftUI

final class StudioViewModel: ObservableObject {
    @Published var isDarkMode: Bool = true
    @Published var selectedTab: StudioTab = .dashboard
    @Published var selectedTimeRange: TimeRange = .days28
    @Published var selectedCurrency: CurrencyType = .usd
    @Published var searchQuery: String = ""
    @Published var showSearchSheet: Bool = false
    @Published var showProfileSheet: Bool = false
    @Published var showNotificationsSheet: Bool = false
    @Published var showCreateSheet: Bool = false
    @Published var selectedVideo: VideoItem? = nil

    @Published var channel = ChannelInfo(
        id: "ch_1",
        name: "Mr Aarif",
        handle: "@mraarif",
        avatarInitials: "MA",
        avatarColorHex: 0x065FD4,
        isVerified: true,
        subscriberCount: 42_850,
        totalVideos: 128,
        totalViews: 1_842_300,
        nextMilestone: 100_000,
        email: "aarifproplus@gmail.com",
        isMonetized: true
    )

    @Published var analyticsMetrics: [ChannelMetric] = [
        ChannelMetric(title: "Views", value: "128.4K", subtitle: "14.2K more than usual", trend: .up),
        ChannelMetric(title: "Watch time (hours)", value: "4,820", subtitle: "About the same as usual", trend: .check),
        ChannelMetric(title: "Subscribers", value: "+1,240", subtitle: "38% more than previous 28 days", trend: .up),
        ChannelMetric(title: "Estimated revenue", value: "$384.50", subtitle: "12% more than previous 28 days", trend: .up)
    ]

    @Published var videos: [VideoItem] = [
        VideoItem(
            id: "v1",
            title: "Build a Full iOS App in 10 Minutes!",
            description: "Step-by-step SwiftUI tutorial for beginners.",
            type: .video,
            durationText: "12:48",
            views: 48_200,
            likes: 3_410,
            commentsCount: 284,
            publishTimeAgo: "2 days ago",
            visibility: .isPublic,
            monetization: .monetized,
            estimatedRevenueUsd: 142.30,
            ctrPercent: 7.4,
            avgViewDuration: "5:22",
            rankingInTen: 1,
            startColorHex: 0x0F2027,
            endColorHex: 0x2C5364
        ),
        VideoItem(
            id: "v2",
            title: "Top 5 AI Coding Tools in 2026",
            description: "Honest comparison of modern coding assistants.",
            type: .video,
            durationText: "15:10",
            views: 31_900,
            likes: 2_180,
            commentsCount: 165,
            publishTimeAgo: "1 week ago",
            visibility: .isPublic,
            monetization: .monetized,
            estimatedRevenueUsd: 96.40,
            ctrPercent: 6.1,
            avgViewDuration: "6:04",
            rankingInTen: 2,
            startColorHex: 0x373B44,
            endColorHex: 0x4286F4
        ),
        VideoItem(
            id: "v3",
            title: "Hidden iPhone Trick You Didn't Know #shorts",
            description: "Quick tip to boost productivity on iOS.",
            type: .short,
            durationText: "0:54",
            views: 84_500,
            likes: 6_820,
            commentsCount: 412,
            publishTimeAgo: "3 days ago",
            visibility: .isPublic,
            monetization: .monetized,
            estimatedRevenueUsd: 24.80,
            ctrPercent: 9.2,
            avgViewDuration: "0:48",
            rankingInTen: 1,
            startColorHex: 0x8E2DE2,
            endColorHex: 0x4A00E0
        ),
        VideoItem(
            id: "v4",
            title: "Live Q&A: App Development & YouTube Growth",
            description: "Answering subscriber questions live.",
            type: .live,
            durationText: "1:04:12",
            views: 12_400,
            likes: 940,
            commentsCount: 520,
            publishTimeAgo: "2 weeks ago",
            visibility: .isPublic,
            monetization: .monetized,
            estimatedRevenueUsd: 68.20,
            ctrPercent: 5.3,
            avgViewDuration: "18:15",
            rankingInTen: 4,
            startColorHex: 0xCB2D3E,
            endColorHex: 0xEF473A
        )
    ]

    @Published var comments: [CommentItem] = [
        CommentItem(
            id: "c1",
            authorName: "Rohan Sharma",
            authorHandle: "@rohandev",
            text: "Bhai ye tutorial bahut clear tha! Next part kab aayega?",
            timeAgo: "2 hours ago",
            videoTitle: "Build a Full iOS App in 10 Minutes!",
            likes: 18
        ),
        CommentItem(
            id: "c2",
            authorName: "Priya Verma",
            authorHandle: "@priyatech",
            text: "Thanks for comparing all the AI tools honestly. Super helpful!",
            timeAgo: "5 hours ago",
            videoTitle: "Top 5 AI Coding Tools in 2026",
            likes: 9
        ),
        CommentItem(
            id: "c3",
            authorName: "Karan Patel",
            authorHandle: "@karan_codes",
            text: "Can you share the GitHub link for this project?",
            timeAgo: "1 day ago",
            videoTitle: "Build a Full iOS App in 10 Minutes!",
            likes: 12
        )
    ]

    let realtimeBars: [RealtimeBar] = (0..<24).map { idx in
        let base = [120, 145, 130, 190, 240, 210, 180, 260, 310, 285, 340, 390,
                    360, 410, 380, 450, 420, 490, 460, 510, 470, 530, 495, 560][idx]
        return RealtimeBar(id: idx, views: Double(base))
    }

    var theme: StudioTheme { StudioTheme(isDark: isDarkMode) }

    func formatCount(_ count: Int) -> String {
        if count >= 1_000_000 {
            return String(format: "%.1fM", Double(count) / 1_000_000.0)
        } else if count >= 1_000 {
            return String(format: "%.1fK", Double(count) / 1_000.0)
        }
        return "\(count)"
    }

    func formatCurrency(_ usdAmount: Double) -> String {
        let converted = usdAmount * selectedCurrency.rateFromUsd
        return String(format: "%@%.2f", selectedCurrency.symbol, converted)
    }

    func generateSuggestedReply(for comment: CommentItem) -> String {
        if comment.text.lowercased().contains("github") || comment.text.lowercased().contains("link") {
            return "Thanks for watching, \(comment.authorName)! Link is pinned in the description."
        } else if comment.text.lowercased().contains("next") || comment.text.lowercased().contains("kab") {
            return "Bahut shukriya \(comment.authorName)! Next part jald hi aa raha hai, stay tuned!"
        }
        return "Thank you so much for the support, \(comment.authorName)! Really appreciate it."
    }

    func toggleHeart(for commentId: String) {
        if let idx = comments.firstIndex(where: { $0.id == commentId }) {
            comments[idx].isHearted.toggle()
        }
    }

    func reply(to commentId: String, text: String) {
        if let idx = comments.firstIndex(where: { $0.id == commentId }) {
            comments[idx].replyText = text
        }
    }

    func addVideo(title: String, type: VideoType, visibility: Visibility) {
        let newVideo = VideoItem(
            id: UUID().uuidString,
            title: title,
            description: "Added from YT Studio iOS app",
            type: type,
            durationText: type == .short ? "0:45" : "8:30",
            views: 0,
            likes: 0,
            commentsCount: 0,
            publishTimeAgo: "Just now",
            visibility: visibility,
            monetization: .monetized,
            estimatedRevenueUsd: 0.0,
            ctrPercent: 0.0,
            avgViewDuration: "0:00",
            rankingInTen: 10,
            startColorHex: 0x1A2980,
            endColorHex: 0x26D0CE
        )
        videos.insert(newVideo, at: 0)
        channel.totalVideos += 1
    }
}
