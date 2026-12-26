import SwiftUI

struct EarnView: View {
    @EnvironmentObject var vm: StudioViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Earn on YouTube")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        Text(vm.channel.isMonetized ? "YouTube Partner Program: Active" : "Not enrolled yet")
                            .font(.system(size: 13))
                            .foregroundColor(vm.channel.isMonetized ? StudioTheme.greenLight : vm.theme.textSecondary)
                    }
                    Spacer()
                    Picker("Currency", selection: $vm.selectedCurrency) {
                        ForEach(CurrencyType.allCases) { currency in
                            Text(currency.rawValue).tag(currency)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 110)
                }

                // Revenue card
                VStack(alignment: .leading, spacing: 10) {
                    Text("Estimated revenue (28 days)")
                        .font(.system(size: 13))
                        .foregroundColor(vm.theme.textSecondary)
                    Text(vm.formatCurrency(384.50))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    Text("Next payout threshold: \(vm.formatCurrency(100.0)) • Eligible")
                        .font(.system(size: 12))
                        .foregroundColor(StudioTheme.greenLight)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(vm.theme.card)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(vm.theme.border, lineWidth: 1)
                )

                // Revenue sources
                Text("How you earn")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(vm.theme.textPrimary)

                EarnSourceRow(title: "Watch Page Ads", amount: vm.formatCurrency(268.20), icon: "play.rectangle.fill")
                EarnSourceRow(title: "Shorts Feed Ads", amount: vm.formatCurrency(48.10), icon: "bolt.fill")
                EarnSourceRow(title: "Memberships", amount: vm.formatCurrency(42.00), icon: "star.fill")
                EarnSourceRow(title: "Super Chat & Stickers", amount: vm.formatCurrency(26.20), icon: "gift.fill")

                // Milestone progress
                VStack(alignment: .leading, spacing: 8) {
                    Text("Subscriber milestone")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(vm.theme.textPrimary)
                    ProgressView(
                        value: Double(vm.channel.subscriberCount),
                        total: Double(vm.channel.nextMilestone)
                    )
                    .tint(StudioTheme.green)
                    Text("\(vm.formatCount(vm.channel.subscriberCount)) / \(vm.formatCount(vm.channel.nextMilestone)) subscribers")
                        .font(.system(size: 12))
                        .foregroundColor(vm.theme.textSecondary)
                }
                .padding(16)
                .background(vm.theme.card)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(vm.theme.border, lineWidth: 1)
                )
            }
            .padding(16)
        }
    }
}

struct EarnSourceRow: View {
    @EnvironmentObject var vm: StudioViewModel
    let title: String
    let amount: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(StudioTheme.greenLight)
                .frame(width: 28)
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(vm.theme.textPrimary)
            Spacer()
            Text(amount)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(vm.theme.textPrimary)
        }
        .padding(14)
        .background(vm.theme.card)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(vm.theme.border, lineWidth: 1)
        )
    }
}
