import SwiftUI

struct ContentTab: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var sortOption: ContentSortOption = .mostRecent
    @State private var selectedTypeFilter: VideoType? = nil
    @State private var selectedVisibilityFilter: String = "All"
    @State private var selectedMonetizationFilter: String = "All"
    @State private var searchQuery: String = ""
    @State private var showCustomizeSections = false
    @State private var actionVideo: VideoItem? = nil
    @State private var deleteTarget: VideoItem? = nil

    private var filteredVideos: [VideoItem] {
        let base = vm.videos.filter { v in
            let matchesType = (selectedTypeFilter == nil) || (v.type == selectedTypeFilter)
            let matchesVis = (selectedVisibilityFilter == "All") || (v.visibility.rawValue == selectedVisibilityFilter)
            let matchesMon = (selectedMonetizationFilter == "All") || (v.monetization.rawValue == selectedMonetizationFilter)
            let matchesQ = searchQuery.isEmpty ||
                v.title.localizedCaseInsensitiveContains(searchQuery) ||
                v.description.localizedCaseInsensitiveContains(searchQuery)
            return matchesType && matchesVis && matchesMon && matchesQ
        }
        switch sortOption {
        case .mostRecent: return base.sorted { $0.publishTimestamp > $1.publishTimestamp }
        case .mostViewed: return base.sorted { $0.views > $1.views }
        case .highestLikes: return base.sorted { $0.likes > $1.likes }
        case .highestRevenue: return base.sorted { $0.estimatedRevenue > $1.estimatedRevenue }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let section = vm.activeContentViewAllSection {
                // Dedicated "View all" list screen
                HStack {
                    Button {
                        vm.activeContentViewAllSection = nil
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(vm.theme.textPrimary)
                    }
                    Text(section.rawValue)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                filterToolbar

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredVideos.filter { $0.type == section }) { video in
                            contentListRow(video)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
            } else {
                // Main Content landing view with filter chips + carousels
                filterToolbar

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        if !searchQuery.isEmpty || selectedTypeFilter != nil || selectedVisibilityFilter != "All" || selectedMonetizationFilter != "All" {
                            ForEach(filteredVideos) { video in
                                contentListRow(video)
                            }
                        } else {
                            if vm.enabledContentSections.contains("VIDEOS") {
                                sectionCarousel(title: "Videos", type: .video, isShort: false)
                            }
                            if vm.enabledContentSections.contains("SHORTS") {
                                sectionCarousel(title: "Shorts", type: .short, isShort: true)
                            }
                            if vm.enabledContentSections.contains("LIVE") {
                                sectionCarousel(title: "Live", type: .live, isShort: false)
                            }
                            if vm.enabledContentSections.contains("COLLABORATIONS") {
                                sectionCarousel(title: "Collaborations", type: .collaboration, isShort: false)
                            }
                            if vm.enabledContentSections.contains("PLAYLISTS") {
                                sectionCarousel(title: "Playlists", type: .playlist, isShort: false)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
            }
        }
        .confirmationDialog(actionVideo?.title ?? "", isPresented: Binding(
            get: { actionVideo != nil },
            set: { if !$0 { actionVideo = nil } }
        ), titleVisibility: .visible) {
            if let v = actionVideo {
                Button("View details") { vm.openVideoDetails(v) }
                Button("View analytics") { vm.openVideoAnalytics(v, initialTab: 0) }
                Button("Edit video") { vm.openEditVideo(v) }
                Button("Preview player") { vm.showVideoPlayerPreview = v }
                if let url = URL(string: v.resolvedYoutubeUrl()) {
                    Link("Open on YouTube", destination: url)
                }
                Button("Delete", role: .destructive) { deleteTarget = v }
                Button("Cancel", role: .cancel) {}
            }
        }
        .alert("Delete video?", isPresented: Binding(
            get: { deleteTarget != nil },
            set: { if !$0 { deleteTarget = nil } }
        )) {
            Button("Delete", role: .destructive) {
                if let t = deleteTarget { vm.deleteVideo(t) }
                deleteTarget = nil
            }
            Button("Cancel", role: .cancel) { deleteTarget = nil }
        } message: {
            Text(deleteTarget?.title ?? "")
        }
        .sheet(isPresented: $showCustomizeSections) {
            NavigationStack {
                List {
                    ForEach(["VIDEOS", "SHORTS", "LIVE", "COLLABORATIONS", "PLAYLISTS"], id: \.self) { key in
                        Toggle(key.capitalized, isOn: Binding(
                            get: { vm.enabledContentSections.contains(key) },
                            set: { _ in vm.toggleContentSection(key) }
                        ))
                    }
                }
                .navigationTitle("Customize sections")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showCustomizeSections = false }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    private var filterToolbar: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(vm.theme.textSecondary)
                TextField("Search content", text: $searchQuery)
                    .foregroundColor(vm.theme.textPrimary)
                if !searchQuery.isEmpty {
                    Button { searchQuery = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(vm.theme.textSecondary)
                    }
                }
            }
            .padding(9)
            .background(vm.theme.surfaceVariant)
            .cornerRadius(10)
            .padding(.horizontal, 14)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button { showCustomizeSections = true } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(vm.theme.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(vm.theme.surfaceVariant)
                            .cornerRadius(8)
                    }

                    Menu {
                        ForEach(ContentSortOption.allCases) { opt in
                            Button(opt.rawValue) { sortOption = opt }
                        }
                    } label: {
                        chipLabel(sortOption.rawValue, active: sortOption != .mostRecent)
                    }

                    Menu {
                        Button("All") { selectedTypeFilter = nil }
                        ForEach(VideoType.allCases) { t in
                            Button(t.rawValue) { selectedTypeFilter = t }
                        }
                    } label: {
                        chipLabel(selectedTypeFilter?.rawValue ?? "Type", active: selectedTypeFilter != nil)
                    }

                    Menu {
                        ForEach(["All", "Public", "Unlisted", "Private", "Draft", "Scheduled"], id: \.self) { vis in
                            Button(vis) { selectedVisibilityFilter = vis }
                        }
                    } label: {
                        chipLabel(selectedVisibilityFilter == "All" ? "Visibility" : selectedVisibilityFilter, active: selectedVisibilityFilter != "All")
                    }

                    Menu {
                        ForEach(["All", "Monetized", "Limited", "Off"], id: \.self) { m in
                            Button(m) { selectedMonetizationFilter = m }
                        }
                    } label: {
                        chipLabel(selectedMonetizationFilter == "All" ? "Monetization" : selectedMonetizationFilter, active: selectedMonetizationFilter != "All")
                    }
                }
                .padding(.horizontal, 14)
            }
        }
        .padding(.vertical, 8)
    }

    private func chipLabel(_ text: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Text(text).font(.system(size: 13, weight: .medium))
            Image(systemName: "chevron.down").font(.system(size: 10))
        }
        .foregroundColor(active ? vm.theme.background : vm.theme.textPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(active ? vm.theme.textPrimary : vm.theme.surfaceVariant)
        .cornerRadius(8)
    }

    private func sectionCarousel(title: String, type: VideoType, isShort: Bool) -> some View {
        let items = filteredVideos.filter { $0.type == type }
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                Spacer()
                Button("View all") {
                    vm.activeContentViewAllSection = type
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(vm.theme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .overlay(Capsule().stroke(vm.theme.border, lineWidth: 1))
            }

            if items.isEmpty {
                HStack {
                    Text("No \(title.lowercased()) yet")
                        .font(.system(size: 13))
                        .foregroundColor(vm.theme.textSecondary)
                    Spacer()
                    Button("+ Add") { vm.openAddVideo() }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(vm.theme.accentBlue)
                }
                .padding(14)
                .background(vm.theme.card)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.theme.border, lineWidth: 1))
            } else if isShort {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(items) { video in
                            VStack(alignment: .leading, spacing: 6) {
                                VideoThumbnailView(video: video, width: 126, height: 210, cornerRadius: 10)
                                Text(video.title)
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundColor(vm.theme.textPrimary)
                                    .lineLimit(2)
                                Text(FormatUtils.formatViews(video.views))
                                    .font(.system(size: 11))
                                    .foregroundColor(vm.theme.textSecondary)
                            }
                            .frame(width: 126)
                            .contentShape(Rectangle())
                            .onTapGesture { vm.openVideoDetails(video) }
                            .onLongPressGesture { actionVideo = video }
                        }
                    }
                }
            } else {
                ForEach(items.prefix(3)) { video in
                    contentListRow(video)
                }
            }
        }
    }

    private func contentListRow(_ video: VideoItem) -> some View {
        let isShort = video.isShort || video.type == .short
        return HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                VideoThumbnailView(video: video, width: isShort ? 52 : 112, height: isShort ? 82 : 64, cornerRadius: 8)
                Text(video.durationText)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.75))
                    .cornerRadius(3)
                    .padding(4)
            }
            .frame(width: isShort ? 60 : 112, alignment: .center)

            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(vm.theme.textPrimary)
                    .lineLimit(2)
                Text("\(FormatUtils.formatCompact(video.views)) views · \(video.publishTimeAgo)")
                    .font(.system(size: 12))
                    .foregroundColor(vm.theme.textSecondary)
                HStack(spacing: 10) {
                    Label(video.visibility.rawValue, systemImage: video.visibility == .isPublic ? "globe" : "lock")
                    if video.monetization == .monetized {
                        Label(FormatUtils.formatCurrency(video.estimatedRevenue, currency: vm.currencyType, rate: vm.usdToInrRate), systemImage: "dollarsign.circle.fill")
                            .foregroundColor(StudioTheme.green)
                    }
                }
                .font(.system(size: 11))
                .foregroundColor(vm.theme.textSecondary)
            }
            Spacer()
            Button {
                actionVideo = video
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .foregroundColor(vm.theme.textSecondary)
                    .padding(8)
            }
        }
        .padding(10)
        .background(vm.theme.card)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(vm.theme.border, lineWidth: 1))
        .contentShape(Rectangle())
        .onTapGesture { vm.openVideoDetails(video) }
        .onLongPressGesture { vm.openEditVideo(video) }
    }
}
