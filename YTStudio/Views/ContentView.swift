import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: StudioViewModel
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        ZStack {
            vm.theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                StudioTopBar()

                Group {
                    switch vm.selectedTab {
                    case .dashboard: DashboardTab()
                    case .content: ContentTab()
                    case .analytics: AnalyticsTab()
                    case .comments: CommentsTab()
                    case .earn: EarnTab()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                StudioBottomNavBar()
            }

            // Full-screen overlays (matching MainActivity.kt stack)
            if vm.showAccountProfileScreen {
                ProfileScreen()
                    .transition(.move(edge: .trailing))
                    .zIndex(10)
            }
            if vm.showSettingsScreen {
                SettingsScreen()
                    .transition(.move(edge: .trailing))
                    .zIndex(11)
            }
            if let detail = vm.activeDetailScreen {
                AnalyticsDetailScreenHost(type: detail)
                    .transition(.move(edge: .trailing))
                    .zIndex(12)
            }
            if let vid = vm.selectedVideoForDetails {
                VideoDetailsScreen(video: vid)
                    .transition(.move(edge: .trailing))
                    .zIndex(13)
            }
            if let vid = vm.selectedVideoForAnalytics {
                VideoAnalyticsScreen(video: vid, initialTab: vm.videoAnalyticsInitialTab)
                    .transition(.move(edge: .trailing))
                    .zIndex(14)
            }

            // Toast / Snackbar
            if let msg = vm.snackbarMessage {
                VStack {
                    Spacer()
                    Text(msg)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.88))
                        .cornerRadius(22)
                        .padding(.bottom, 74)
                }
                .transition(.opacity)
                .zIndex(30)
            }

            // Confetti celebration overlay
            ConfettiOverlay(isActive: vm.showConfettiCelebration)
                .zIndex(40)

            // Exact 2-stage Android Launch Flow (Logo -> Skeleton -> Dashboard)
            if !vm.isAppOpeningCompleted {
                StudioSplashScreen(isDarkMode: vm.isDarkMode) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        vm.isAppOpeningCompleted = true
                    }
                }
                .zIndex(100)
            }
        }
        .onAppear {
            vm.syncSystemDarkMode(systemScheme == .dark)
        }
        .onChange(of: systemScheme) { newScheme in
            vm.syncSystemDarkMode(newScheme == .dark)
        }
        // Modal Sheets
        .sheet(isPresented: $vm.showCreateMenu) { CreateOptionsSheet() }
        .sheet(isPresented: $vm.showLiveSubModal) { LiveSubCounterDialog() }
        .sheet(isPresented: $vm.showVideoEditor) { VideoUploadDialog(initialVideo: vm.editingVideo) }
        .sheet(isPresented: $vm.showChannelAnalyticsEditor) { ChannelAnalyticsEditDialog() }
        .sheet(isPresented: $vm.showChannelEditor) { ChannelEditDialog() }
        .sheet(isPresented: $vm.showAddCommentDialog) { AddCommentDialog() }
        .sheet(isPresented: $vm.showChannelSwitcher) { AccountsBottomSheet() }
        .sheet(isPresented: $vm.showAddChannelDialog) { AddChannelDialog() }
        .sheet(isPresented: $vm.showNotificationSheet) { NotificationSheet() }
        .sheet(isPresented: $vm.showSearchDialog) { StudioSearchDialog() }
        .sheet(item: $vm.activeEqualizer) { eq in AnalyticsGraphEqualizerSheet(state: eq) }
        .alert("Playing Preview", isPresented: Binding(
            get: { vm.showVideoPlayerPreview != nil },
            set: { if !$0 { vm.showVideoPlayerPreview = nil } }
        )) {
            Button("Close", role: .cancel) { vm.showVideoPlayerPreview = nil }
        } message: {
            if let v = vm.showVideoPlayerPreview {
                Text("\(v.title)\n\(FormatUtils.formatViews(v.views)) · Duration: \(v.durationText)")
            }
        }
        .alert("Account Status", isPresented: $vm.showAccountStatusDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("\(vm.currentChannel.name)\nNo Community Guidelines strikes\nNo Copyright strikes\nMonetization: \(vm.currentChannel.isMonetized ? "Active" : "Not enrolled")")
        }
        .alert("Google Account", isPresented: $vm.showGoogleAccountDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Signed in as \(vm.currentChannel.email)")
        }
        .alert("Send Feedback", isPresented: $vm.showSendFeedbackDialog) {
            Button("Submit") { vm.showToast("Feedback sent! Thank you.") }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Share your suggestions for YT Studio iOS.")
        }
        .alert("Help Center", isPresented: $vm.showHelpCenterDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tips:\n• Long-press Channel Header to edit channel\n• Long-press Channel Analytics to edit stats\n• Long-press any Graph to open Equalizer\n• Long-press any Video card to edit metrics")
        }
        .alert("Push Notifications", isPresented: $vm.showPushNotifSettingsDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Alerts enabled for comments, milestones, and revenue updates.")
        }
        .alert("Channel Permissions", isPresented: $vm.showPermissionsDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Owner: \(vm.currentChannel.email)")
        }
        .alert("Automatic Dubbing", isPresented: $vm.showAutoDubbingDialog) {
            Button(vm.autoDubbingEnabled ? "Disable" : "Enable") {
                vm.autoDubbingEnabled.toggle()
                vm.storage.saveAutoDubbingEnabled(vm.autoDubbingEnabled)
            }
            Button("Close", role: .cancel) {}
        } message: {
            Text("Status: \(vm.autoDubbingEnabled ? "Enabled" : "Disabled")")
        }
        .alert("Brand Partner Access", isPresented: $vm.showBrandPartnerDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("No external brand partners currently linked.")
        }
        .alert("Privacy Policy", isPresented: $vm.showPrivacyPolicyDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("All channel edits, videos, comments, and custom images are stored locally on your iPhone.")
        }
        .alert("Terms of Service", isPresented: $vm.showTermsDialog) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Creator Studio iOS app built from MrAarif's Android Studio project.")
        }
    }
}
