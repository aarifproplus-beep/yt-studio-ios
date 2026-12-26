import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Channel summary card
                HStack(spacing: 14) {
                    Text(vm.channel.avatarInitials)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 58, height: 58)
                        .background(Color(hex: vm.channel.avatarColorHex))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Text(vm.channel.name)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            if vm.channel.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(vm.theme.textSecondary)
                            }
                        }
                        Text("\(vm.formatCount(vm.channel.subscriberCount))")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        Text("Total subscribers")
                            .font(.system(size: 12))
                            .foregroundColor(vm.theme.textSecondary)
                    }
                    Spacer()
                }
                .padding(.top, 8)

                // Channel analytics header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Channel analytics")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(vm.theme.textPrimary)
                    Text(vm.selectedTimeRange.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(vm.theme.textSecondary)
                }

                // 2x2 Metrics Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(vm.analyticsMetrics) { metric in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(metric.title)
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textSecondary)
                            HStack(spacing: 6) {
                                Text(metric.value)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(vm.theme.textPrimary)
                                TrendBadge(trend: metric.trend)
                            }
                            Text(metric.subtitle)
                                .font(.system(size: 11))
                                .foregroundColor(vm.theme.textMuted)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(vm.theme.card)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(vm.theme.border, lineWidth: 1)
                        )
                    }
                }

                // Latest published content
                Text("Latest published content")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(vm.theme.textPrimary)
                    .padding(.top, 4)

                ForEach(vm.videos.prefix(3)) { video in
                    Button {
                        vm.selectedVideo = video
                    } label: {
                        VideoRowCard(video: video)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
    }
}

struct TrendBadge: View {
    let trend: MetricTrend

    var body: some View {
        switch trend {
        case .up:
            Image(systemName: "arrow.up.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(StudioTheme.green)
        case .check:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(StudioTheme.statusGreen)
        case .down:
            Image(systemName: "arrow.down.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(StudioTheme.statusSlate)
        case .none:
            EmptyView()
        }
    }
}

struct VideoRowCard: View {
    @EnvironmentObject var vm: StudioViewModel
    let video: VideoItem

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(
                    colors: [Color(hex: video.startColorHex), Color(hex: video.endColorHex)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(width: 112, height: 64)
                .cornerRadius(8)

                Text(video.durationText)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.75))
                    .cornerRadius(4)
                    .padding(4)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(vm.theme.textPrimary)
                    .lineLimit(2)

                Text("\(vm.formatCount(video.views)) views • \(video.publishTimeAgo)")
                    .font(.system(size: 12))
                    .foregroundColor(vm.theme.textSecondary)

                HStack(spacing: 10) {
                    Label(video.visibility.rawValue, systemImage: "globe")
                    Label(video.monetization.rawValue, systemImage: "dollarsign.circle")
                        .foregroundColor(StudioTheme.green)
                }
                .font(.system(size: 11))
                .foregroundColor(vm.theme.textSecondary)
            }
            Spacer()
        }
        .padding(10)
        .background(vm.theme.card)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(vm.theme.border, lineWidth: 1)
        )
    }
}
