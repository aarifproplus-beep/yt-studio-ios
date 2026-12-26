import SwiftUI

struct StudioTopBar: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        HStack {
            // Left: Red YouTube Play Box + "Studio" (opens Profile)
            Button {
                vm.showAccountProfileScreen = true
            } label: {
                HStack(spacing: 6) {
                    if let logo = vm.customStudioLogoUri, !logo.isEmpty {
                        StudioImageView(uri: logo) {
                            defaultPlayBadge
                        }
                        .frame(width: 26, height: 26)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    } else {
                        defaultPlayBadge
                    }
                    Text("Studio")
                        .font(.system(size: 20, weight: .bold))
                        .tracking(-0.5)
                        .foregroundColor(vm.theme.textPrimary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            // Right: (+ in circle), Bell with red dot, Search, Profile Avatar
            HStack(spacing: 10) {
                Button {
                    vm.showCreateMenu = true
                } label: {
                    Circle()
                        .stroke(vm.theme.textPrimary, lineWidth: 1.5)
                        .frame(width: 27, height: 27)
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(vm.theme.textPrimary)
                        )
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)

                Button {
                    vm.showNotificationSheet = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell")
                            .font(.system(size: 20))
                            .foregroundColor(vm.theme.textPrimary)
                        if vm.unreadNotificationCount > 0 {
                            Circle()
                                .fill(StudioTheme.red)
                                .frame(width: 8, height: 8)
                                .offset(x: 2, y: -1)
                        }
                    }
                    .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)

                Button {
                    vm.showSearchDialog = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18))
                        .foregroundColor(vm.theme.textPrimary)
                        .frame(width: 32, height: 34)
                }
                .buttonStyle(.plain)

                Button {
                    vm.showAccountProfileScreen = true
                } label: {
                    ChannelAvatarView(
                        initials: vm.currentChannel.avatarInitials,
                        colorHex: vm.currentChannel.avatarColorHex,
                        imageUri: vm.currentChannel.avatarImageUri,
                        size: 32
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(vm.theme.surface)
    }

    private var defaultPlayBadge: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(StudioTheme.red)
            .frame(width: 30, height: 22)
            .overlay(
                Image(systemName: "play.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white)
            )
    }
}

struct StudioBottomNavBar: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        HStack(spacing: 0) {
            navItem(tab: .dashboard, label: vm.customDashboardLabel, customUri: vm.customDashboardIconUri) { c in
                NavDashboardIcon(color: c, size: 22)
            }
            navItem(tab: .content, label: vm.customContentLabel, customUri: vm.customContentIconUri) { c in
                NavContentIcon(color: c, size: 22)
            }
            navItem(tab: .analytics, label: vm.customAnalyticsLabel, customUri: vm.customAnalyticsIconUri) { c in
                NavAnalyticsIcon(color: c, size: 22)
            }
            navItem(tab: .comments, label: vm.customCommunityLabel, customUri: vm.customCommunityIconUri) { c in
                NavCommunityIcon(color: c, size: 22)
            }
            navItem(tab: .earn, label: vm.customEarnLabel, customUri: vm.customEarnIconUri) { c in
                NavEarnIcon(color: c, size: 22)
            }
        }
        .frame(height: 60)
        .background(vm.theme.surface)
        .overlay(
            Rectangle()
                .frame(height: 0.7)
                .foregroundColor(vm.theme.divider.opacity(0.7)),
            alignment: .top
        )
    }

    private func navItem(tab: StudioTab, label: String, customUri: String?, @ViewBuilder icon: (Color) -> some View) -> some View {
        let isSelected = vm.selectedTab == tab
        let color = isSelected ? vm.theme.textPrimary : vm.theme.textSecondary
        return Button {
            vm.activeDetailScreen = nil
            withAnimation(.easeInOut(duration: 0.12)) {
                vm.selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                if let uri = customUri, !uri.isEmpty {
                    StudioImageView(uri: uri) {
                        icon(color)
                    }
                    .frame(width: 22, height: 22)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                } else {
                    icon(color)
                }
                Text(label)
                    .font(.system(size: 10.5, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(color)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
