import SwiftUI

struct VideoDetailSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    @Environment(\.dismiss) var dismiss
    let video: VideoItem

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    LinearGradient(
                        colors: [Color(hex: video.startColorHex), Color(hex: video.endColorHex)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 190)
                    .cornerRadius(12)
                    .overlay(
                        Text(video.durationText)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.75))
                            .cornerRadius(6)
                            .padding(10),
                        alignment: .bottomTrailing
                    )

                    Text(video.title)
                        .font(.system(size: 20, weight: .bold))

                    Text(video.description)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatBox(label: "Views", value: vm.formatCount(video.views))
                        StatBox(label: "Likes", value: vm.formatCount(video.likes))
                        StatBox(label: "CTR", value: String(format: "%.1f%%", video.ctrPercent))
                        StatBox(label: "Avg duration", value: video.avgViewDuration)
                        StatBox(label: "Ranking", value: "#\(video.rankingInTen) of 10")
                        StatBox(label: "Revenue", value: vm.formatCurrency(video.estimatedRevenueUsd))
                    }
                }
                .padding()
            }
            .navigationTitle("Video analytics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct StatBox: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 18, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.gray.opacity(0.12))
        .cornerRadius(10)
    }
}

struct CreateVideoSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    @Environment(\.dismiss) var dismiss
    @State private var title: String = ""
    @State private var type: VideoType = .video
    @State private var visibility: Visibility = .isPublic

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Video title", text: $title)
                    Picker("Type", selection: $type) {
                        ForEach(VideoType.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    Picker("Visibility", selection: $visibility) {
                        Text("Public").tag(Visibility.isPublic)
                        Text("Unlisted").tag(Visibility.unlisted)
                        Text("Private").tag(Visibility.isPrivate)
                    }
                }
            }
            .navigationTitle("New content")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Publish") {
                        vm.addVideo(title: title, type: type, visibility: visibility)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct ProfileSettingsSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Channel") {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(vm.channel.name).foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Handle")
                        Spacer()
                        Text(vm.channel.handle).foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Email")
                        Spacer()
                        Text(vm.channel.email).foregroundColor(.secondary)
                    }
                }
                Section("Appearance") {
                    Toggle("Dark mode", isOn: $vm.isDarkMode)
                    Picker("Currency", selection: $vm.selectedCurrency) {
                        ForEach(CurrencyType.allCases) { c in
                            Text(c.rawValue).tag(c)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct NotificationsSheet: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Label("Your Short crossed 84K views!", systemImage: "flame.fill")
                Label("Rohan Sharma commented on your video", systemImage: "bubble.left.fill")
                Label("Monthly revenue summary is ready", systemImage: "dollarsign.circle.fill")
            }
            .navigationTitle("Notifications")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
