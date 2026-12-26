import SwiftUI

struct DashboardTab: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var expandedVideoId: String? = nil

    private var latestVideos: [VideoItem] {
        Array(vm.videos.sorted { $0.publishTimestamp > $1.publishTimestamp }.prefix(3))
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                // 1. Channel Profile Header (Tap = Live Sub Counter, Long-press = Edit Channel)
                HStack(spacing: 16) {
                    ChannelAvatarView(
                        initials: vm.currentChannel.avatarInitials,
                        colorHex: vm.currentChannel.avatarColorHex,
                        imageUri: vm.currentChannel.avatarImageUri,
                        size: 72
                    )
                    .overlay(Circle().stroke(vm.theme.border, lineWidth: 2))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(vm.currentChannel.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        Text(FormatUtils.formatWithCommas(vm.liveSubCount))
                            .font(.system(size: 26, weight: .bold))
                            .tracking(-0.5)
                            .foregroundColor(vm.theme.textPrimary)
                        Text("Total subscribers")
                            .font(.system(size: 13))
                            .foregroundColor(vm.theme.textSecondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
                .contentShape(Rectangle())
                .onTapGesture { vm.showLiveSubModal = true }
                .onLongPressGesture { vm.showChannelEditor = true }

                // 2. Channel Analytics Section (Hold to edit!)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Channel analytics")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        Spacer()
                        Text(vm.channelAnalytics.timeRangeLabel)
                            .font(.system(size: 13))
                            .foregroundColor(vm.theme.textSecondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { vm.selectedTab = .analytics }
                    .onLongPressGesture { vm.showChannelAnalyticsEditor = true }

                    HStack(spacing: 8) {
                        dashboardMetricCard(
                            title: vm.channelAnalytics.metric1Title,
                            value: vm.channelAnalytics.metric1Value,
                            trend: vm.channelAnalytics.metric1Trend,
                            index: 1,
                            detail: .views
                        )
                        dashboardMetricCard(
                            title: vm.channelAnalytics.metric2Title,
                            value: vm.channelAnalytics.metric2Value,
                            trend: vm.channelAnalytics.metric2Trend,
                            index: 2,
                            detail: .watchTime
                        )
                    }

                    if vm.currentChannel.isMonetized {
                        HStack(spacing: 8) {
                            dashboardMetricCard(
                                title: vm.channelAnalytics.metric3Title,
                                value: vm.channelAnalytics.metric3Value,
                                trend: vm.channelAnalytics.metric3Trend,
                                index: 3,
                                detail: .subscribers
                            )
                            dashboardMetricCard(
                                title: vm.channelAnalytics.metric4Title,
                                value: vm.channelAnalytics.metric4Value,
                                trend: vm.channelAnalytics.metric4Trend,
                                index: 4,
                                detail: .revenue
                            )
                        }
                    }
                }

                // 3. Latest Published Content (3 newest videos, first expanded by default)
                if !latestVideos.isEmpty {
                    Text("Latest published content")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                        .padding(.top, 4)

                    ForEach(latestVideos) { video in
                        let isExp = expandedVideoId == video.id || (expandedVideoId == nil && video.id == latestVideos.first?.id)
                        DashboardPublishedVideoCard(
                            video: video,
                            isExpanded: isExp,
                            onToggleExpand: {
                                withAnimation(.easeInOut(duration: 0.24)) {
                                    expandedVideoId = isExp ? "NONE" : video.id
                                }
                            }
                        )
                    }
                }

                // 4. Comments Section
                HStack {
                    Text("Comments")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    Spacer()
                    Button("View all") {
                        vm.selectedTab = .comments
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(vm.theme.accentBlue)
                }
                .padding(.top, 4)

                ForEach(vm.comments.prefix(3)) { comment in
                    DashboardCommentCard(comment: comment)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .refreshable {
            vm.refreshData()
        }
    }

    private func dashboardMetricCard(title: String, value: String, trend: MetricTrend, index: Int, detail: DetailScreenType) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(vm.theme.textSecondary)
                .lineLimit(1)
            HStack(spacing: 6) {
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                    .lineLimit(1)
                MetricTrendBadge(trend: trend, size: 17) {
                    vm.cycleMetricTrend(index)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
        .contentShape(Rectangle())
        .onTapGesture {
            vm.overviewCarouselPage = index - 1
            vm.activeDetailScreen = detail
        }
        .onLongPressGesture {
            vm.showChannelAnalyticsEditor = true
        }
    }
}

struct DashboardPublishedVideoCard: View {
    @EnvironmentObject var vm: StudioViewModel
    let video: VideoItem
    let isExpanded: Bool
    let onToggleExpand: () -> Void

    var body: some View {
        let isShort = video.isShort || video.type == .short
        VStack(alignment: .leading, spacing: 0) {
            // Top Row: Thumbnail + Title + First X days Y hours (Tap opens Video Details)
            HStack(spacing: 12) {
                BoxCenteredThumbnail(video: video, isShort: isShort)
                VStack(alignment: .leading, spacing: 3) {
                    Text(FormatUtils.truncateTitle(video.title, maxChars: 33))
                        .font(.system(size: 14.5))
                        .foregroundColor(vm.theme.textPrimary)
                        .lineLimit(1)
                    Text(FormatUtils.formatFirstDaysHours(publishTimestamp: video.publishTimestamp, nowMillis: vm.getReferenceTimestamp()))
                        .font(.system(size: 13.5))
                        .foregroundColor(vm.theme.textSecondary)
                        .lineLimit(1)
                }
                Spacer()
            }
            .contentShape(Rectangle())
            .onTapGesture {
                vm.openVideoDetails(video)
            }

            Divider()
                .background(vm.theme.divider)
                .padding(.vertical, 11)

            // Stats Row: Views, Likes, Comments, Rotating Chevron
            HStack {
                HStack(spacing: 20) {
                    HStack(spacing: 6) {
                        MetricViewsIcon(color: vm.theme.textPrimary, size: 16)
                        Text(FormatUtils.formatCompact(video.views))
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "hand.thumbsup")
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)
                        Text(FormatUtils.formatCompact(video.likes))
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)
                        Text(FormatUtils.formatCompact(video.commentsCount))
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(vm.theme.textSecondary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onToggleExpand)

            if isExpanded {
                VStack(spacing: 10) {
                    Divider()
                        .background(vm.theme.divider.opacity(0.6))
                        .padding(.top, 10)

                    // Ranking by views row
                    Button {
                        vm.openVideoAnalytics(video, initialTab: 0)
                    } label: {
                        HStack {
                            Text("Ranking by views")
                                .font(.system(size: 13))
                                .foregroundColor(vm.theme.textPrimary)
                            Spacer()
                            Text("\(video.rankingInTen) of 10")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)

                    statRow(title: "Views", value: FormatUtils.formatCompact(video.views), trend: video.viewsTrend) {
                        vm.cycleVideoTrend(video.id, kind: "views")
                    }
                    statRow(title: "Impressions click-through rate", value: String(format: "%.1f%%", video.ctrPercent), trend: video.ctrTrend) {
                        vm.cycleVideoTrend(video.id, kind: "ctr")
                    }
                    statRow(title: "Average view duration", value: video.avgViewDuration, trend: video.durationTrend) {
                        vm.cycleVideoTrend(video.id, kind: "duration")
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(12)
        .background(vm.theme.card)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(vm.theme.border, lineWidth: 1))
        .onLongPressGesture {
            vm.openEditVideo(video)
        }
    }

    private func statRow(title: String, value: String, trend: MetricTrend, onCycle: @escaping () -> Void) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(vm.theme.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(vm.theme.textPrimary)
            MetricTrendBadge(trend: trend, size: 17, onTap: onCycle)
        }
        .padding(.vertical, 2)
    }
}

private struct BoxCenteredThumbnail: View {
    let video: VideoItem
    let isShort: Bool
    var body: some View {
        ZStack {
            if isShort {
                VideoThumbnailView(video: video, width: 40, height: 66, cornerRadius: 6)
            } else {
                VideoThumbnailView(video: video, width: 78, height: 44, cornerRadius: 6)
            }
        }
        .frame(width: 78, alignment: .center)
    }
}

struct DashboardCommentCard: View {
    @EnvironmentObject var vm: StudioViewModel
    let comment: CommentItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ChannelAvatarView(
                initials: String(comment.authorName.replacingOccurrences(of: "@", with: "").prefix(1)).uppercased(),
                colorHex: comment.authorAvatarColor,
                imageUri: comment.authorAvatarUri,
                size: 36
            )
            VStack(alignment: .leading, spacing: 4) {
                Text("\(comment.authorName) · \(comment.timeAgo)")
                    .font(.system(size: 12))
                    .foregroundColor(vm.theme.textSecondary)
                Text(comment.text)
                    .font(.system(size: 14))
                    .foregroundColor(vm.theme.textPrimary)
                    .lineLimit(2)
                HStack(spacing: 16) {
                    Button { vm.toggleCommentLike(comment.id) } label: {
                        HStack(spacing: 4) {
                            Image(systemName: comment.isLiked ? "hand.thumbsup.fill" : "hand.thumbsup")
                            if comment.likesCount > 0 { Text("\(comment.likesCount)") }
                        }
                        .font(.system(size: 12))
                        .foregroundColor(comment.isLiked ? vm.theme.accentBlue : vm.theme.textSecondary)
                    }
                    Button { vm.toggleCommentHeart(comment.id) } label: {
                        Image(systemName: comment.hasCreatorHeart ? "heart.fill" : "heart")
                            .font(.system(size: 12))
                            .foregroundColor(comment.hasCreatorHeart ? StudioTheme.red : vm.theme.textSecondary)
                    }
                }
                .padding(.top, 2)
            }
            Spacer()
        }
        .padding(12)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
        .onTapGesture {
            vm.selectedTab = .comments
        }
    }
}
