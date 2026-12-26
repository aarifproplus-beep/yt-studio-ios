import SwiftUI

struct ContentListView: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var selectedFilter: VideoType? = nil

    var filteredVideos: [VideoItem] {
        vm.videos.filter { video in
            let matchesType = (selectedFilter == nil) || (video.type == selectedFilter)
            let matchesSearch = vm.searchQuery.isEmpty ||
                video.title.localizedCaseInsensitiveContains(vm.searchQuery)
            return matchesType && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(vm.theme.textSecondary)
                TextField("Search videos...", text: $vm.searchQuery)
                    .foregroundColor(vm.theme.textPrimary)
                if !vm.searchQuery.isEmpty {
                    Button { vm.searchQuery = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(vm.theme.textSecondary)
                    }
                }
            }
            .padding(10)
            .background(vm.theme.surfaceVariant)
            .cornerRadius(10)
            .padding(.horizontal, 16)
            .padding(.top, 12)

            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isSelected: selectedFilter == nil) {
                        selectedFilter = nil
                    }
                    ForEach(VideoType.allCases) { type in
                        FilterChip(title: type.rawValue, isSelected: selectedFilter == type) {
                            selectedFilter = type
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(filteredVideos) { video in
                        Button {
                            vm.selectedVideo = video
                        } label: {
                            VideoRowCard(video: video)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
    }
}

struct FilterChip: View {
    @EnvironmentObject var vm: StudioViewModel
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? vm.theme.background : vm.theme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? vm.theme.textPrimary : vm.theme.surfaceVariant)
                .cornerRadius(18)
        }
    }
}
