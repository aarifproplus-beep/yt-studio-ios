import SwiftUI
import PhotosUI

// MARK: Create Options Sheet
struct CreateOptionsSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    var body: some View {
        NavigationStack {
            List {
                Button { vm.openAddVideo() } label: { Label("Upload Video / Short", systemImage: "video.badge.plus") }
                Button { vm.openAddComment() } label: { Label("Add Comment / Viewer Post", systemImage: "bubble.left.and.text.bubble.right") }
                Button { vm.showCreateMenu = false; vm.showAddChannelDialog = true } label: { Label("Add / Import YouTube Channel", systemImage: "person.crop.circle.badge.plus") }
            }
            .navigationTitle("Create")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { vm.showCreateMenu = false } } }
        }.presentationDetents([.fraction(0.35)])
    }
}

// MARK: Live Subscriber Counter Dialog
struct LiveSubCounterDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                ChannelAvatarView(initials: vm.currentChannel.avatarInitials, colorHex: vm.currentChannel.avatarColorHex, imageUri: vm.currentChannel.avatarImageUri, size: 84)
                Text(vm.currentChannel.name).font(.system(size: 22, weight: .bold))
                Text(FormatUtils.formatWithCommas(vm.liveSubCount))
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundColor(StudioTheme.blueLight)
                Text("Subscribers · Live").font(.system(size: 14)).foregroundColor(.secondary)
                ProgressView(value: min(1.0, Double(vm.liveSubCount) / Double(max(1, vm.currentChannel.nextMilestone))))
                    .padding(.horizontal, 28)
                Text("Next milestone: \(FormatUtils.formatWithCommas(vm.currentChannel.nextMilestone))")
                    .font(.system(size: 12)).foregroundColor(.secondary)
                Button {
                    vm.simulateSubscriberBoost()
                } label: {
                    Label("Boost Subscribers + Confetti", systemImage: "sparkles")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24).padding(.vertical, 12)
                        .background(StudioTheme.red).cornerRadius(24)
                }
            }
            .padding()
            .navigationTitle("Live count")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showLiveSubModal = false } } }
        }.presentationDetents([.medium])
    }
}

// MARK: Video Upload / Full Editor Dialog
struct VideoUploadDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    let initialVideo: VideoItem?

    @State private var title = ""
    @State private var desc = ""
    @State private var type: VideoType = .video
    @State private var visibility: Visibility = .isPublic
    @State private var monetization: MonetizationStatus = .monetized
    @State private var viewsText = "1200"
    @State private var likesText = "85"
    @State private var commentsText = "14"
    @State private var ctrText = "8.5"
    @State private var avgDur = "3:20"
    @State private var durationText = "8:15"
    @State private var ranking = 1
    @State private var thumbUri: String? = nil
    @State private var pickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Thumbnail") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Pick thumbnail from Photos", systemImage: "photo")
                    }
                    if let u = thumbUri {
                        StudioImageView(uri: u) { Color.gray }
                            .frame(height: 120).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $desc)
                    Picker("Type", selection: $type) {
                        ForEach(VideoType.allCases) { t in Text(t.rawValue).tag(t) }
                    }
                    Picker("Visibility", selection: $visibility) {
                        ForEach(Visibility.allCases) { v in Text(v.rawValue).tag(v) }
                    }
                    Picker("Monetization", selection: $monetization) {
                        ForEach(MonetizationStatus.allCases) { m in Text(m.rawValue).tag(m) }
                    }
                }
                Section("Performance Metrics") {
                    TextField("Views", text: $viewsText).keyboardType(.numberPad)
                    TextField("Likes", text: $likesText).keyboardType(.numberPad)
                    TextField("Comments", text: $commentsText).keyboardType(.numberPad)
                    TextField("CTR %", text: $ctrText).keyboardType(.decimalPad)
                    TextField("Avg view duration (e.g. 3:20)", text: $avgDur)
                    TextField("Video duration (e.g. 8:15)", text: $durationText)
                    Stepper("Ranking: \(ranking) of 10", value: $ranking, in: 1...10)
                }
            }
            .onAppear {
                if let v = initialVideo {
                    title = v.title; desc = v.description; type = v.type
                    visibility = v.visibility; monetization = v.monetization
                    viewsText = "\(v.views)"; likesText = "\(v.likes)"; commentsText = "\(v.commentsCount)"
                    ctrText = String(format: "%.1f", v.ctrPercent); avgDur = v.avgViewDuration
                    durationText = v.durationText; ranking = v.rankingInTen; thumbUri = v.thumbnailUri
                }
            }
            .onChange(of: pickerItem) { item in
                Task {
                    if let d = try? await item?.loadTransferable(type: Data.self),
                       let p = vm.storage.saveImageData(d, prefix: "thumb") {
                        thumbUri = p
                    }
                }
            }
            .navigationTitle(initialVideo == nil ? "Upload video" : "Edit video")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showVideoEditor = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let views = Int64(viewsText) ?? 0
                        let isShort = type == .short
                        let id = initialVideo?.id ?? "v_\(UUID().uuidString.prefix(8))"
                        let item = VideoItem(
                            id: id, title: title.isEmpty ? "Untitled Video" : title, description: desc,
                            type: type, durationText: durationText, views: views,
                            likes: Int64(likesText) ?? 0, commentsCount: Int(commentsText) ?? 0,
                            publishTimeAgo: initialVideo?.publishTimeAgo ?? "Just now",
                            publishDate: initialVideo?.publishDate ?? FormatUtils.formatDate(vm.getReferenceTimestamp()),
                            visibility: visibility, monetization: monetization,
                            estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: id, views: views, isShort: isShort, isMonetized: monetization == .monetized, region: vm.currentChannel.audienceRegion),
                            ctrPercent: Double(ctrText) ?? 5.0, avgViewDuration: avgDur, rankingInTen: ranking,
                            thumbnailStartColor: initialVideo?.thumbnailStartColor ?? 0xFF1565C0,
                            thumbnailEndColor: initialVideo?.thumbnailEndColor ?? 0xFF0D47A1,
                            thumbnailCategory: initialVideo?.thumbnailCategory ?? (isShort ? "SHORTS" : "VIDEO"),
                            viewsTrend: initialVideo?.viewsTrend ?? .up,
                            ctrTrend: initialVideo?.ctrTrend ?? .check,
                            durationTrend: initialVideo?.durationTrend ?? .up,
                            isShort: isShort, thumbnailUri: thumbUri,
                            publishTimestamp: initialVideo?.publishTimestamp ?? Int64(Date().timeIntervalSince1970 * 1000)
                        )
                        vm.saveVideoFull(item)
                    }
                }
            }
        }
    }
}

// MARK: Channel Analytics Editor Dialog
struct ChannelAnalyticsEditDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var data = ChannelAnalyticsData()

    var body: some View {
        NavigationStack {
            Form {
                Section("Header") { TextField("Range label", text: $data.timeRangeLabel) }
                metricSection("Metric 1 (Views)", title: $data.metric1Title, val: $data.metric1Value, sub: $data.metric1Subtitle, trend: $data.metric1Trend)
                metricSection("Metric 2 (Watch time)", title: $data.metric2Title, val: $data.metric2Value, sub: $data.metric2Subtitle, trend: $data.metric2Trend)
                metricSection("Metric 3 (Subscribers)", title: $data.metric3Title, val: $data.metric3Value, sub: $data.metric3Subtitle, trend: $data.metric3Trend)
                metricSection("Metric 4 (Revenue)", title: $data.metric4Title, val: $data.metric4Value, sub: $data.metric4Subtitle, trend: $data.metric4Trend)
                Section {
                    Button("Reset to automatic stats", role: .destructive) {
                        vm.resetChannelAnalyticsToAuto()
                        vm.showChannelAnalyticsEditor = false
                    }
                }
            }
            .onAppear { data = vm.channelAnalytics }
            .navigationTitle("Edit analytics")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showChannelAnalyticsEditor = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        vm.updateChannelAnalytics(data)
                        vm.showChannelAnalyticsEditor = false
                    }
                }
            }
        }
    }

    private func metricSection(_ header: String, title: Binding<String>, val: Binding<String>, sub: Binding<String>, trend: Binding<MetricTrend>) -> some View {
        Section(header) {
            TextField("Title", text: title)
            TextField("Value", text: val)
            TextField("Subtitle", text: sub)
            Picker("Trend", selection: trend) {
                ForEach(MetricTrend.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
            }
        }
    }
}

// MARK: Channel Edit Dialog
struct ChannelEditDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var name = ""
    @State private var handle = ""
    @State private var subs = ""
    @State private var initials = ""
    @State private var avatarUri: String? = nil
    @State private var pickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Avatar") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Pick channel logo from Photos", systemImage: "photo")
                    }
                }
                Section("Channel Info") {
                    TextField("Name", text: $name)
                    TextField("Handle", text: $handle)
                    TextField("Subscribers", text: $subs).keyboardType(.numberPad)
                    TextField("Initials", text: $initials)
                }
                if vm.currentChannel.youtubeChannelUrl != nil {
                    Section("YouTube Sync") {
                        Button {
                            vm.manualRefreshCurrentChannel()
                        } label: {
                            HStack {
                                Text("Refresh from YouTube")
                                if vm.isChannelManualRefreshing { Spacer(); ProgressView() }
                            }
                        }
                        if let msg = vm.channelRefreshStatusMessage {
                            Text(msg).font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
            }
            .onAppear {
                name = vm.currentChannel.name
                handle = vm.currentChannel.handle
                subs = "\(vm.currentChannel.subscriberCount)"
                initials = vm.currentChannel.avatarInitials
                avatarUri = vm.currentChannel.avatarImageUri
            }
            .onChange(of: pickerItem) { item in
                Task {
                    if let d = try? await item?.loadTransferable(type: Data.self),
                       let p = vm.storage.saveImageData(d, prefix: "avatar") {
                        avatarUri = p
                    }
                }
            }
            .navigationTitle("Edit channel")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showChannelEditor = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        vm.updateChannelProfile(
                            name: name.isEmpty ? vm.currentChannel.name : name,
                            handle: handle.isEmpty ? vm.currentChannel.handle : handle,
                            subs: Int64(subs) ?? vm.currentChannel.subscriberCount,
                            avatarUri: avatarUri,
                            initials: initials.isEmpty ? vm.currentChannel.avatarInitials : initials,
                            colorHex: vm.currentChannel.avatarColorHex
                        )
                    }
                }
            }
        }
    }
}

// MARK: Add Comment Dialog
struct AddCommentDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var author = ""
    @State private var text = ""
    @State private var isPost = false
    @State private var selectedVideoIdx = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Comment") {
                    TextField("Author name", text: $author)
                    TextField("Comment text", text: $text)
                    Toggle("Viewer Post", isOn: $isPost)
                    if !isPost && !vm.videos.isEmpty {
                        Picker("Video", selection: $selectedVideoIdx) {
                            ForEach(vm.videos.indices, id: \.self) { i in Text(vm.videos[i].title).tag(i) }
                        }
                    }
                }
            }
            .navigationTitle("Add comment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showAddCommentDialog = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let v = vm.videos.indices.contains(selectedVideoIdx) ? vm.videos[selectedVideoIdx] : nil
                        vm.addNewComment(videoId: isPost ? "post_1" : (v?.id ?? "v1"), videoTitle: isPost ? "Community Post" : (v?.title ?? "Video"), authorName: author.isEmpty ? "Viewer" : author, text: text, isPost: isPost, authorAvatarUri: nil)
                    }.disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }.presentationDetents([.medium])
    }
}

// MARK: Accounts Bottom Sheet & Add/Import YouTube Channel Dialog
struct AccountsBottomSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.channelList) { ch in
                    Button { vm.switchChannel(ch) } label: {
                        HStack(spacing: 12) {
                            ChannelAvatarView(initials: ch.avatarInitials, colorHex: ch.avatarColorHex, imageUri: ch.avatarImageUri, size: 42)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ch.name).font(.system(size: 15, weight: .semibold)).foregroundColor(vm.theme.textPrimary)
                                Text("\(ch.handle) · \(FormatUtils.formatCompact(ch.subscriberCount)) subs").font(.system(size: 12)).foregroundColor(vm.theme.textSecondary)
                            }
                            Spacer()
                            if ch.id == vm.currentChannel.id {
                                Image(systemName: "checkmark").foregroundColor(StudioTheme.blueLight)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Delete", role: .destructive) { vm.deleteChannel(ch) }
                    }
                }
                Button {
                    vm.showChannelSwitcher = false
                    vm.showAddChannelDialog = true
                } label: {
                    Label("Add / Import YouTube channel", systemImage: "plus.circle.fill")
                }
            }
            .navigationTitle("Accounts")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showChannelSwitcher = false } } }
        }.presentationDetents([.medium, .large])
    }
}

struct AddChannelDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var ytUrl = ""
    @State private var isImporting = false
    @State private var importError: String? = nil
    @State private var name = ""
    @State private var handle = ""
    @State private var subs = "1000"
    @State private var isMonetized = true
    @State private var region: AudienceRegion = .india

    var body: some View {
        NavigationStack {
            Form {
                Section("Import Real YouTube Channel") {
                    TextField("Paste YouTube URL or @handle", text: $ytUrl)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Button {
                        importChannel()
                    } label: {
                        HStack {
                            Text("Import from YouTube")
                            if isImporting { Spacer(); ProgressView() }
                        }
                    }
                    .disabled(ytUrl.trimmingCharacters(in: .whitespaces).isEmpty || isImporting)
                    if let err = importError { Text(err).font(.caption).foregroundColor(.red) }
                }
                Section("Or Create Manually") {
                    TextField("Channel name", text: $name)
                    TextField("Handle (@name)", text: $handle)
                    TextField("Subscribers", text: $subs).keyboardType(.numberPad)
                    Toggle("Monetized channel", isOn: $isMonetized)
                    Picker("Audience region", selection: $region) {
                        ForEach(AudienceRegion.allCases) { r in Text(r.displayName).tag(r) }
                    }
                }
            }
            .navigationTitle("Add channel")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.showAddChannelDialog = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        vm.addChannel(
                            name: name.isEmpty ? "New Channel" : name,
                            handle: handle.isEmpty ? "@newchannel" : handle,
                            subs: Int64(subs) ?? 0,
                            colorHex: 0xFF1E88E5, growth: 1.0, email: "aarifproplus@gmail.com",
                            isMonetized: isMonetized, contentFocus: .both, region: region,
                            manualRevUsd: nil, manualViews28: nil
                        )
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func importChannel() {
        isImporting = true
        importError = nil
        Task {
            do {
                let imp = try await YouTubeChannelImporter.fetchChannel(from: ytUrl)
                vm.addChannel(
                    name: imp.name, handle: imp.handle, subs: imp.subscriberCount,
                    colorHex: 0xFF1E88E5, growth: 1.0, email: "aarifproplus@gmail.com",
                    isMonetized: isMonetized, contentFocus: .both, region: region,
                    manualRevUsd: nil, manualViews28: nil, avatarUrl: imp.avatarUrl,
                    youtubeUrl: imp.channelUrl, youtubeId: imp.channelId, importedVideos: imp.videos
                )
            } catch {
                importError = error.localizedDescription
            }
            isImporting = false
        }
    }
}

// MARK: Notification Sheet, Search Dialog, and Graph Equalizer Sheet
struct NotificationSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    var body: some View {
        NavigationStack {
            List(vm.notifications) { n in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(n.title).font(.system(size: 14, weight: n.isRead ? .regular : .bold))
                        Spacer()
                        Text(n.timeAgo).font(.caption).foregroundColor(.secondary)
                    }
                    Text(n.message).font(.system(size: 13)).foregroundColor(.secondary)
                }
            }
            .navigationTitle("Notifications")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Mark read") { vm.markAllNotificationsRead() } }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { vm.showNotificationSheet = false } }
            }
        }.presentationDetents([.medium, .large])
    }
}

struct StudioSearchDialog: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                let matchedVids = vm.videos.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }
                Section("Videos (\(matchedVids.count))") {
                    ForEach(matchedVids) { v in
                        Button {
                            vm.showSearchDialog = false
                            vm.openVideoDetails(v)
                        } label: {
                            HStack(spacing: 10) {
                                VideoThumbnailView(video: v, width: 58, height: 34, cornerRadius: 5)
                                VStack(alignment: .leading) {
                                    Text(v.title).font(.system(size: 13.5)).foregroundColor(vm.theme.textPrimary).lineLimit(1)
                                    Text(FormatUtils.formatViews(v.views)).font(.caption).foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search videos, Shorts...")
            .navigationTitle("Search Studio")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Close") { vm.showSearchDialog = false } } }
        }
    }
}

struct AnalyticsGraphEqualizerSheet: View {
    @EnvironmentObject var vm: StudioViewModel
    let state: ActiveEqualizerState
    @State private var points: [Float] = []
    @State private var totalText: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Drag bars vertically to sculpt the \(state.title) graph")
                    .font(.system(size: 13)).foregroundColor(.secondary)

                HStack {
                    Text("Total value:").font(.system(size: 14, weight: .semibold))
                    TextField("Total", text: $totalText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }

                StudioLineChartView(points: points, lineColor: Color(argb: state.accentColorHex), isDark: vm.isDarkMode)
                    .frame(height: 150)

                // Interactive vertical sliders
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(points.indices, id: \.self) { i in
                            VStack {
                                GeometryReader { g in
                                    ZStack(alignment: .bottom) {
                                        RoundedRectangle(cornerRadius: 4).fill(Color.gray.opacity(0.2))
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color(argb: state.accentColorHex))
                                            .frame(height: max(8, g.size.height * CGFloat(points[i])))
                                    }
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { val in
                                                let pct = 1.0 - Float(val.location.y / max(1, g.size.height))
                                                points[i] = min(1.0, max(0.05, pct))
                                            }
                                    )
                                }
                                .frame(width: 22, height: 140)
                                Text("\(i+1)").font(.system(size: 9)).foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                }

                HStack(spacing: 12) {
                    Button("Upward Trend") {
                        points = points.indices.map { min(0.95, 0.2 + 0.72 * Float($0) / Float(max(1, points.count - 1))) }
                    }.buttonStyle(.bordered)
                    Button("Viral Spike") {
                        points = points.indices.map { $0 == points.count / 2 ? 0.96 : ($0 == points.count / 2 - 1 || $0 == points.count / 2 + 1 ? 0.72 : 0.28) }
                    }.buttonStyle(.bordered)
                }
                Spacer()
            }
            .padding()
            .onAppear {
                points = state.initialPoints.isEmpty ? Array(repeating: 0.5, count: 14) : Array(state.initialPoints.prefix(16))
                totalText = String(format: "%.2f", state.baseTotalValue)
            }
            .navigationTitle("Graph Equalizer")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { vm.activeEqualizer = nil } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        vm.updateChartPoints(metricKey: state.metricKey, points: points, updatedTotal: Double(totalText))
                        vm.activeEqualizer = nil
                    }
                }
            }
        }
    }
}
