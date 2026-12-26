import SwiftUI

struct EarnTab: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var showCriteriaEditor = false
    @State private var subsInput = ""
    @State private var watchInput = ""
    @State private var shortsInput = ""
    @State private var dateInput = ""

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                if vm.currentChannel.isMonetized {
                    monetizedView
                } else {
                    nonMonetizedView
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .sheet(isPresented: $showCriteriaEditor) {
            NavigationStack {
                Form {
                    Section("Partner Eligibility (Manual Override)") {
                        TextField("Subscribers", text: $subsInput).keyboardType(.numberPad)
                        TextField("Watch hours (365 days)", text: $watchInput).keyboardType(.decimalPad)
                        TextField("Shorts views (90 days)", text: $shortsInput).keyboardType(.numberPad)
                        TextField("Showing data as of", text: $dateInput)
                    }
                }
                .navigationTitle("Adjust Eligibility")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showCriteriaEditor = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            vm.updateCriteria(
                                subs: Int64(subsInput) ?? vm.criteriaSubs,
                                watchHours: Double(watchInput) ?? vm.criteriaWatchHours,
                                shortsViews: Int64(shortsInput) ?? vm.criteriaShortsViews,
                                date: dateInput.isEmpty ? vm.criteriaDataDate : dateInput
                            )
                            showCriteriaEditor = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    // MARK: MONETIZED VIEW
    private var monetizedView: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hello, \(vm.currentChannel.name)")
                        .font(.system(size: 14))
                        .foregroundColor(vm.theme.textSecondary)
                    Text("You're a YouTube Partner")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                }
                Spacer()
                Picker("", selection: Binding(get: { vm.currencyType }, set: { vm.setCurrency($0) })) {
                    Text("USD").tag(CurrencyType.usd)
                    Text("INR").tag(CurrencyType.inr)
                }
                .pickerStyle(.segmented)
                .frame(width: 100)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Estimated revenue · \(vm.timeRange.label)")
                    .font(.system(size: 13))
                    .foregroundColor(vm.theme.textSecondary)
                Text(vm.channelAnalytics.metric4Value)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill").foregroundColor(StudioTheme.greenLight)
                    Text("Monetization active · Payout threshold \(FormatUtils.formatCurrency(100, currency: vm.currencyType, rate: vm.usdToInrRate))")
                        .font(.system(size: 12))
                        .foregroundColor(StudioTheme.greenLight)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(vm.theme.card)
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(vm.theme.border, lineWidth: 1))
            .onTapGesture { vm.activeDetailScreen = .revenue }

            Text("Ways to earn")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(vm.theme.textPrimary)

            earnWayRow(icon: "play.rectangle.fill", title: "Watch Page Ads", subtitle: "Active · Earning from ads & YouTube Premium", active: true)
            earnWayRow(icon: "bolt.fill", title: "Shorts Feed Ads", subtitle: "Active · Earning from Shorts ad sharing", active: true)
            earnWayRow(icon: "star.circle.fill", title: "Memberships", subtitle: "Build a fan club with monthly perks", active: false)
            earnWayRow(icon: "sparkles", title: "Supers", subtitle: "Super Chat, Super Stickers & Super Thanks", active: false)
            earnWayRow(icon: "bag.fill", title: "Shopping", subtitle: "Share products from your store", active: false)

            Text("Creator support & tools")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(vm.theme.textPrimary)
            VStack(spacing: 0) {
                resourceRow(icon: "bubble.left.and.bubble.right", title: "Chat & email support")
                Divider().background(vm.theme.divider)
                resourceRow(icon: "doc.text.magnifyingglass", title: "Copyright Match Tool")
                Divider().background(vm.theme.divider)
                resourceRow(icon: "gift", title: "Giving fundraisers")
            }
            .background(vm.theme.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
        }
    }

    // MARK: NON-MONETIZED "Become a YouTube Partner" VIEW (Exact match)
    private var nonMonetizedView: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Become a YouTube\nPartner")
                .font(.system(size: 28, weight: .bold))
                .lineSpacing(4)
                .foregroundColor(vm.theme.textPrimary)
                .onLongPressGesture(perform: openCriteria)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Text("Next milestone").font(.system(size: 13)).foregroundColor(vm.theme.textSecondary)
                    Image(systemName: "lock").font(.system(size: 11)).foregroundColor(vm.theme.textSecondary)
                }
                Text("Start your earning journey")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                Text("Earn income while connecting with your fans and gain access to support forums and creator tools")
                    .font(.system(size: 13.5))
                    .foregroundColor(vm.theme.textSecondary)
            }
            .onLongPressGesture(perform: openCriteria)

            // Carousel Cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    partnerCard(icon: "star.fill", color: .orange, title: "Memberships", desc: "Create a fan club of members paying monthly for access to exclusive perks")
                    partnerCard(icon: "heart.circle.fill", color: .pink, title: "Supers", desc: "Engage with fans who support through one-time interactive purchases")
                    partnerCard(icon: "bag.fill", color: .blue, title: "Shopping", desc: "Share products across your channel from your own store")
                }
            }

            // Eligibility section (hold to edit)
            VStack(alignment: .leading, spacing: 14) {
                Text("Eligibility")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)

                HStack(spacing: 10) {
                    Image(systemName: "info.circle").foregroundColor(vm.theme.textSecondary)
                    Text("Showing data as of: \(vm.criteriaDataDate)")
                        .font(.system(size: 13))
                        .foregroundColor(vm.theme.textPrimary)
                    Spacer()
                }
                .padding(12)
                .background(vm.theme.surfaceVariant)
                .cornerRadius(10)

                eligibilityBar(title: "subscribers", current: Double(vm.criteriaSubs), target: 1000, currentLabel: "\(FormatUtils.formatCompact(vm.criteriaSubs))", targetLabel: "1,000")
                Text("and one of the following").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
                eligibilityBar(title: "valid public watch hours", current: vm.criteriaWatchHours, target: 4000, currentLabel: FormatUtils.formatWatchTime(vm.criteriaWatchHours), targetLabel: "4,000")
                eligibilityBar(title: "valid public Shorts views", current: Double(vm.criteriaShortsViews), target: 10_000_000, currentLabel: FormatUtils.formatCompact(vm.criteriaShortsViews), targetLabel: "10M")
            }
            .onLongPressGesture(perform: openCriteria)
        }
    }

    private func openCriteria() {
        subsInput = "\(vm.criteriaSubs)"
        watchInput = String(format: "%.0f", vm.criteriaWatchHours)
        shortsInput = "\(vm.criteriaShortsViews)"
        dateInput = vm.criteriaDataDate
        showCriteriaEditor = true
    }

    private func partnerCard(icon: String, color: Color, title: String, desc: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(vm.theme.textPrimary)
            Text(desc)
                .font(.system(size: 12.5))
                .foregroundColor(vm.theme.textSecondary)
                .lineLimit(3)
        }
        .frame(width: 220, alignment: .leading)
        .padding(16)
        .background(vm.theme.card)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(vm.theme.border, lineWidth: 1))
    }

    private func eligibilityBar(title: String, current: Double, target: Double, currentLabel: String, targetLabel: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(currentLabel) \(title)").font(.system(size: 13.5, weight: .semibold)).foregroundColor(vm.theme.textPrimary)
                Spacer()
                Text(targetLabel).font(.system(size: 12.5)).foregroundColor(vm.theme.textSecondary)
            }
            ProgressView(value: min(1.0, max(0.0, current / target)))
                .tint(StudioTheme.blueLight)
        }
    }

    private func earnWayRow(icon: String, title: String, subtitle: String, active: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(active ? StudioTheme.greenLight : vm.theme.textSecondary)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14.5, weight: .semibold)).foregroundColor(vm.theme.textPrimary)
                Text(subtitle).font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
            }
            Spacer()
            Text(active ? "Active" : "Learn")
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundColor(active ? StudioTheme.greenLight : vm.theme.accentBlue)
        }
        .padding(14)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
    }

    private func resourceRow(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundColor(vm.theme.textPrimary).frame(width: 24)
            Text(title).font(.system(size: 14)).foregroundColor(vm.theme.textPrimary)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
        }
        .padding(14)
    }
}
