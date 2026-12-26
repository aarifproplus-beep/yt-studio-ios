import SwiftUI
import PhotosUI
import UIKit

struct ProfileScreen: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Channel Header
                    HStack(spacing: 16) {
                        ChannelAvatarView(
                            initials: vm.currentChannel.avatarInitials,
                            colorHex: vm.currentChannel.avatarColorHex,
                            imageUri: vm.currentChannel.avatarImageUri,
                            size: 72
                        )
                        VStack(alignment: .leading, spacing: 3) {
                            Text(vm.currentChannel.name)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            Text(vm.currentChannel.handle)
                                .font(.system(size: 14))
                                .foregroundColor(vm.theme.textSecondary)
                        }
                        Spacer()
                        Button { vm.showChannelEditor = true } label: {
                            Image(systemName: "pencil").font(.system(size: 20)).foregroundColor(vm.theme.textPrimary)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                    // Two Action Pill Buttons: Switch account & Google Account
                    HStack(spacing: 12) {
                        Button { vm.showChannelSwitcher = true } label: {
                            Label("Switch account", systemImage: "person.2")
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(vm.theme.textPrimary)
                                .padding(.horizontal, 14).padding(.vertical, 9)
                                .background(vm.theme.surfaceVariant)
                                .cornerRadius(24)
                        }
                        Button { vm.showGoogleAccountDialog = true } label: {
                            Label("Google Account", systemImage: "g.circle")
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(vm.theme.textPrimary)
                                .padding(.horizontal, 14).padding(.vertical, 9)
                                .background(vm.theme.surfaceVariant)
                                .cornerRadius(24)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                    Divider().background(vm.theme.divider).padding(.vertical, 6)

                    profileRow(icon: "gearshape", title: "Settings") { vm.showSettingsScreen = true }
                    profileRow(icon: "checkmark.shield", title: "Account status") { vm.showAccountStatusDialog = true }
                    profileRow(icon: "bubble.left.and.exclamationmark", title: "Send feedback") { vm.showSendFeedbackDialog = true }
                    profileRow(icon: "questionmark.circle", title: "Help") { vm.showHelpCenterDialog = true }
                    profileRow(icon: "play.rectangle", title: "YouTube") {
                        if let u = URL(string: vm.currentChannel.youtubeChannelUrl ?? "https://www.youtube.com/\(vm.currentChannel.handle)") {
                            UIApplication.shared.open(u)
                        }
                    }

                    Divider().background(vm.theme.divider).padding(.vertical, 10)

                    HStack {
                        Button("Privacy Policy") { vm.showPrivacyPolicyDialog = true }
                        Text("·")
                        Button("Terms of Service") { vm.showTermsDialog = true }
                    }
                    .font(.system(size: 12))
                    .foregroundColor(vm.theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
            .background(vm.theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { vm.showAccountProfileScreen = false } label: {
                        Image(systemName: "arrow.left").foregroundColor(vm.theme.textPrimary)
                    }
                }
            }
        }
    }

    private func profileRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon).font(.system(size: 20)).foregroundColor(vm.theme.textPrimary).frame(width: 28)
                Text(title).font(.system(size: 16)).foregroundColor(vm.theme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(vm.theme.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

struct SettingsScreen: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var showDevInfo = false
    @State private var rateText = ""
    @State private var dashLabel = ""
    @State private var contentLabel = ""
    @State private var analyticsLabel = ""
    @State private var communityLabel = ""
    @State private var earnLabel = ""
    @State private var logoPickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    sectionHeader("Account")
                    navRow(icon: "bell", title: "Push notifications", subtitle: "Choose your preferences") { vm.showPushNotifSettingsDialog = true }

                    sectionHeader("Channel")
                    navRow(icon: "photo", title: "Audience", subtitle: vm.audienceSetting) { vm.showAudienceDialog = true }
                    navRow(icon: "mappin.and.ellipse", title: "Country of residence", subtitle: vm.countryResidence) { vm.showCountryDialog = true }
                    navRow(icon: "person.2", title: "Permissions", subtitle: "Add or change permissions for your channel") { vm.showPermissionsDialog = true }
                    navRow(icon: "person.crop.square", title: "Creator demographics", subtitle: "Customize app icons & footer navigation") {
                        dashLabel = vm.customDashboardLabel
                        contentLabel = vm.customContentLabel
                        analyticsLabel = vm.customAnalyticsLabel
                        communityLabel = vm.customCommunityLabel
                        earnLabel = vm.customEarnLabel
                        vm.showDemographicsDialog = true
                    }

                    sectionHeader("Content")
                    switchRow(icon: "film", title: "Clips", subtitle: "Viewers can clip and share my videos", isOn: Binding(get: { vm.clipsEnabled }, set: { vm.clipsEnabled = $0; vm.storage.saveClipsEnabled($0) }))
                    switchRow(icon: "sparkles", title: "Hype", subtitle: "Let viewers hype my videos", isOn: Binding(get: { vm.hypeEnabled }, set: { vm.hypeEnabled = $0; vm.storage.saveHypeEnabled($0) }))
                    switchRow(icon: "hand.raised", title: "Censor Auto-Captions", subtitle: "Hide inappropriate words", isOn: Binding(get: { vm.censorCaptionsEnabled }, set: { vm.censorCaptionsEnabled = $0; vm.storage.saveCensorCaptionsEnabled($0) }))
                    navRow(icon: "waveform", title: "Automatic dubbing", subtitle: "Translate your videos into other languages") { vm.showAutoDubbingDialog = true }

                    sectionHeader("Community")
                    navRow(icon: "slider.horizontal.3", title: "Content controls", subtitle: "Growth multiplier & data reset") { vm.showContentControlsDialog = true }

                    sectionHeader("Earn")
                    navRow(icon: "dollarsign.circle", title: "Currency", subtitle: vm.currencyType == .inr ? "INR - Indian Rupee (₹)" : "USD - US Dollar") {
                        rateText = String(format: "%.2f", vm.usdToInrRate)
                        vm.showCurrencyDialog = true
                    }
                    switchRow(icon: "bag", title: "Tag products automatically", subtitle: nil, isOn: Binding(get: { vm.tagProductsEnabled }, set: { vm.tagProductsEnabled = $0; vm.storage.saveTagProductsEnabled($0) }))
                    navRow(icon: "chart.line.uptrend.xyaxis", title: "Brand partner access", subtitle: "Manage brand partners") { vm.showBrandPartnerDialog = true }

                    sectionHeader("Device")
                    navRow(icon: "moon", title: "Appearance", subtitle: vm.appearanceTheme) { vm.showAppearanceDialog = true }

                    // Exact Footer: Developed by MrAarif
                    HStack(spacing: 0) {
                        Text("Developed by ").foregroundColor(StudioTheme.devGrey).font(.system(size: 13, weight: .medium))
                        Button("MrAarif") { showDevInfo = true }
                            .foregroundColor(StudioTheme.devRed)
                            .font(.system(size: 13, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 26)
                }
            }
            .background(vm.theme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { vm.showSettingsScreen = false } label: {
                        Image(systemName: "arrow.left").foregroundColor(vm.theme.textPrimary)
                    }
                }
            }
            .alert("Developed by MrAarif", isPresented: $showDevInfo) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("YT Studio Creator App — iOS SwiftUI Edition built identically from MrAarif's Android Studio project.")
            }
            .sheet(isPresented: $vm.showCurrencyDialog) {
                NavigationStack {
                    Form {
                        Section("Active Currency") {
                            Picker("Currency", selection: Binding(get: { vm.currencyType }, set: { vm.setCurrency($0) })) {
                                ForEach(CurrencyType.allCases) { c in Text(c.displayName).tag(c) }
                            }
                        }
                        Section("Monetization Status") {
                            Toggle("Channel is monetized", isOn: Binding(get: { vm.currentChannel.isMonetized }, set: { vm.updateCurrentChannelMonetization($0) }))
                        }
                        Section("USD to INR Rate") {
                            TextField("94.90", text: $rateText).keyboardType(.decimalPad)
                            Button("Update rate") {
                                if let r = Double(rateText) { vm.updateUsdToInrRate(r) }
                            }
                        }
                    }
                    .navigationTitle("Currency & Monetization")
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showCurrencyDialog = false } } }
                }.presentationDetents([.medium])
            }
            .sheet(isPresented: $vm.showAppearanceDialog) {
                NavigationStack {
                    Form {
                        Section("Theme") {
                            ForEach(["Use device theme", "Dark theme", "Light theme"], id: \.self) { t in
                                Button {
                                    vm.updateAppearanceTheme(t)
                                } label: {
                                    HStack {
                                        Text(t).foregroundColor(vm.theme.textPrimary)
                                        Spacer()
                                        if vm.appearanceTheme == t { Image(systemName: "checkmark").foregroundColor(StudioTheme.blueLight) }
                                    }
                                }
                            }
                        }
                        Section("Manual Date Simulation") {
                            Toggle("Enable custom date offset", isOn: Binding(get: { vm.manualDateEnabled }, set: { vm.toggleManualDate($0) }))
                            Stepper("Offset: \(vm.dateOffsetDays) days", value: Binding(
                                get: { Int(vm.dateOffsetDays) },
                                set: { vm.updateDateOffset(Int64($0)) }
                            ), in: -365...365)
                            Text("Reference date: \(FormatUtils.formatDate(vm.getReferenceTimestamp()))")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .navigationTitle("Appearance")
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showAppearanceDialog = false } } }
                }.presentationDetents([.medium])
            }
            .sheet(isPresented: $vm.showDemographicsDialog) {
                NavigationStack {
                    Form {
                        Section("Footer Tab Labels") {
                            TextField("Tab 1", text: $dashLabel)
                            TextField("Tab 2", text: $contentLabel)
                            TextField("Tab 3", text: $analyticsLabel)
                            TextField("Tab 4", text: $communityLabel)
                            TextField("Tab 5", text: $earnLabel)
                        }
                        Section("Custom Studio Logo") {
                            PhotosPicker(selection: $logoPickerItem, matching: .images) {
                                Label("Pick logo from Photos", systemImage: "photo")
                            }
                            if vm.customStudioLogoUri != nil {
                                Button("Reset default logo", role: .destructive) { vm.saveCustomIcon(key: "app_logo", path: nil) }
                            }
                        }
                    }
                    .onChange(of: logoPickerItem) { item in
                        Task {
                            if let data = try? await item?.loadTransferable(type: Data.self),
                               let path = vm.storage.saveImageData(data, prefix: "logo") {
                                vm.saveCustomIcon(key: "app_logo", path: path)
                            }
                        }
                    }
                    .navigationTitle("Customize UI")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showDemographicsDialog = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                vm.saveCustomNavLabel(key: "dashboard", label: dashLabel.isEmpty ? "Dashboard" : dashLabel)
                                vm.saveCustomNavLabel(key: "content", label: contentLabel.isEmpty ? "Content" : contentLabel)
                                vm.saveCustomNavLabel(key: "analytics", label: analyticsLabel.isEmpty ? "Analytics" : analyticsLabel)
                                vm.saveCustomNavLabel(key: "community", label: communityLabel.isEmpty ? "Community" : communityLabel)
                                vm.saveCustomNavLabel(key: "earn", label: earnLabel.isEmpty ? "Earn" : earnLabel)
                                vm.showDemographicsDialog = false
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $vm.showContentControlsDialog) {
                NavigationStack {
                    Form {
                        Section("Growth Simulation") {
                            Slider(value: Binding(
                                get: { Double(vm.currentChannel.growthMultiplier) },
                                set: { vm.updateCurrentChannelGrowth(Float($0)) }
                            ), in: 0.1...5.0, step: 0.1)
                            Text("Current: \(String(format: "%.1f", vm.currentChannel.growthMultiplier))x")
                        }
                        Section("Danger Zone") {
                            Button("Reset channel data to defaults", role: .destructive) {
                                vm.resetCurrentChannelData()
                                vm.showContentControlsDialog = false
                            }
                        }
                    }
                    .navigationTitle("Content controls")
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showContentControlsDialog = false } } }
                }.presentationDetents([.medium])
            }
            .alert("Audience", isPresented: $vm.showAudienceDialog) {
                Button("Yes, made for kids") { vm.audienceSetting = "Yes, set this channel as made for kids"; vm.storage.saveAudienceSetting(vm.audienceSetting) }
                Button("No, not made for kids") { vm.audienceSetting = "No, set this channel as not made for kids"; vm.storage.saveAudienceSetting(vm.audienceSetting) }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Country of residence", isPresented: $vm.showCountryDialog) {
                Button("India") { vm.countryResidence = "India"; vm.storage.saveCountryResidence("India") }
                Button("United States") { vm.countryResidence = "United States"; vm.storage.saveCountryResidence("United States") }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13.5, weight: .semibold))
            .foregroundColor(vm.theme.textSecondary)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 6)
    }

    private func navRow(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon).font(.system(size: 19)).foregroundColor(vm.theme.textPrimary).frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15.5)).foregroundColor(vm.theme.textPrimary)
                    Text(subtitle).font(.system(size: 12.5)).foregroundColor(vm.theme.textSecondary).lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }.buttonStyle(.plain)
    }

    private func switchRow(icon: String, title: String, subtitle: String?, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon).font(.system(size: 19)).foregroundColor(vm.theme.textPrimary).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15.5)).foregroundColor(vm.theme.textPrimary)
                if let s = subtitle {
                    Text(s).font(.system(size: 12.5)).foregroundColor(vm.theme.textSecondary)
                }
            }
            Spacer()
            Toggle("", isOn: isOn).labelsHidden()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
}
