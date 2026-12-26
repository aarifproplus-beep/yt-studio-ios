import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                vm.theme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    TopHeaderBar()

                    Group {
                        switch vm.selectedTab {
                        case .dashboard:
                            DashboardView()
                        case .content:
                            ContentListView()
                        case .analytics:
                            AnalyticsView()
                        case .comments:
                            CommentsView()
                        case .earn:
                            EarnView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    BottomTabBar()
                }
            }
            .sheet(isPresented: $vm.showCreateSheet) {
                CreateVideoSheet()
            }
            .sheet(isPresented: $vm.showProfileSheet) {
                ProfileSettingsSheet()
            }
            .sheet(isPresented: $vm.showNotificationsSheet) {
                NotificationsSheet()
            }
            .sheet(item: $vm.selectedVideo) { video in
                VideoDetailSheet(video: video)
            }
        }
    }
}

struct TopHeaderBar: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(StudioTheme.red)
                Text("Studio")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
            }

            Spacer()

            Button {
                vm.showCreateSheet = true
            } label: {
                Image(systemName: "plus.circle")
                    .font(.system(size: 20))
                    .foregroundColor(vm.theme.textPrimary)
            }

            Button {
                vm.showNotificationsSheet = true
            } label: {
                Image(systemName: "bell")
                    .font(.system(size: 19))
                    .foregroundColor(vm.theme.textPrimary)
            }

            Button {
                vm.showProfileSheet = true
            } label: {
                Text(vm.channel.avatarInitials)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .background(Color(hex: vm.channel.avatarColorHex))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(vm.theme.background)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(vm.theme.border),
            alignment: .bottom
        )
    }
}

struct BottomTabBar: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(StudioTab.allCases) { tab in
                let isSelected = vm.selectedTab == tab
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        vm.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    }
                    .foregroundColor(isSelected ? vm.theme.textPrimary : vm.theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .background(vm.theme.background)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(vm.theme.border),
            alignment: .top
        )
    }
}
