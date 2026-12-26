import SwiftUI

struct CommentsTab: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var replyingTo: CommentItem? = nil
    @State private var replyDraft: String = ""
    @State private var menuComment: CommentItem? = nil

    var body: some View {
        Group {
        if vm.isViewingAllComments {
            VStack(spacing: 0) {
                HStack {
                    Button { vm.isViewingAllComments = false } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(vm.theme.textPrimary)
                    }
                    Text("Comments")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(vm.theme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(vm.comments) { comment in
                            communityCommentRow(comment)
                                .padding(14)
                                .background(vm.theme.card)
                                .cornerRadius(14)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 30)
                }
            }
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    // 1. Top Summary Metrics Row: Comments 28D & Monthly audience 28D
                    HStack(spacing: 12) {
                        summaryBox(title: "Comments", subtitle: "Last 28 days", value: "\(vm.comments.count)")
                        let audience = FormatUtils.formatCompact(Int64(Double(max(1, vm.currentChannel.totalViews)) * 0.65))
                        summaryBox(title: "Monthly audience", subtitle: "Last 28 days", value: audience)
                    }

                    // 2. Comments Grouped Card Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Comments")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(vm.theme.textPrimary)
                            Spacer()
                            Button("View all") { vm.isViewingAllComments = true }
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(vm.theme.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .overlay(Capsule().stroke(vm.theme.border, lineWidth: 1))
                        }

                        VStack(spacing: 0) {
                            let top3 = Array(vm.comments.prefix(3))
                            ForEach(Array(top3.enumerated()), id: \.element.id) { idx, c in
                                communityCommentRow(c)
                                if idx < top3.count - 1 {
                                    Divider().background(vm.theme.divider).padding(.vertical, 14)
                                }
                            }
                        }
                        .padding(16)
                        .background(vm.theme.card)
                        .cornerRadius(18)
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(vm.theme.border, lineWidth: 1))
                    }

                    // 3. Viewer posts section
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Viewer posts")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        let posts = vm.comments.filter { $0.isPost }
                        if posts.isEmpty {
                            Text("No viewer posts yet")
                                .font(.system(size: 13))
                                .foregroundColor(vm.theme.textSecondary)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(vm.theme.card)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(vm.theme.border, lineWidth: 1))
                        } else {
                            ForEach(posts) { p in
                                communityCommentRow(p)
                                    .padding(14)
                                    .background(vm.theme.card)
                                    .cornerRadius(16)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(vm.theme.border, lineWidth: 1))
                            }
                        }
                    }

                    // 4. Community spotlight horizontal strip
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Community spotlight")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(vm.theme.textPrimary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(vm.spotlightMembers) { m in
                                    VStack(spacing: 6) {
                                        ChannelAvatarView(initials: String(m.name.prefix(1)).uppercased(), colorHex: m.avatarColor, imageUri: m.avatarUri, size: 48)
                                        Text(m.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(vm.theme.textPrimary)
                                            .lineLimit(1)
                                        Text("\(m.commentsCount) comments")
                                            .font(.system(size: 11))
                                            .foregroundColor(vm.theme.textSecondary)
                                    }
                                    .frame(width: 110)
                                    .padding(.vertical, 12)
                                    .background(vm.theme.card)
                                    .cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
        }
        }
        .sheet(item: $replyingTo) { comment in
            NavigationStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(comment.authorName): \(comment.text)")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    TextEditor(text: $replyDraft)
                        .frame(height: 110)
                        .padding(6)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3)))
                    Button("Generate Smart Reply") {
                        replyDraft = vm.generateSmartReply(for: comment)
                    }
                    .font(.system(size: 13, weight: .semibold))
                    Spacer()
                }
                .padding()
                .navigationTitle("Reply")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { replyingTo = nil } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Send") {
                            vm.sendReply(commentId: comment.id, text: replyDraft)
                            replyingTo = nil
                        }
                        .disabled(replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .confirmationDialog("Comment options", isPresented: Binding(
            get: { menuComment != nil },
            set: { if !$0 { menuComment = nil } }
        )) {
            if let c = menuComment {
                Button(c.isPinned ? "Unpin" : "Pin comment") { vm.toggleCommentPin(c.id) }
                Button(c.isTranslated ? "Show original" : "Translate") { vm.toggleCommentTranslation(c.id) }
                Button("Remove", role: .destructive) { vm.deleteComment(c.id) }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func summaryBox(title: String, subtitle: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(vm.theme.textPrimary)
            Text(subtitle).font(.system(size: 11)).foregroundColor(vm.theme.textSecondary)
            Text(value).font(.system(size: 24, weight: .bold)).foregroundColor(vm.theme.textPrimary).padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(vm.theme.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(vm.theme.border, lineWidth: 1))
    }

    private func communityCommentRow(_ comment: CommentItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                ChannelAvatarView(
                    initials: String(comment.authorName.replacingOccurrences(of: "@", with: "").prefix(1)).uppercased(),
                    colorHex: comment.authorAvatarColor,
                    imageUri: comment.authorAvatarUri,
                    size: 36
                )
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        if comment.isPinned {
                            Image(systemName: "pin.fill").font(.system(size: 10)).foregroundColor(vm.theme.textSecondary)
                        }
                        Text("\(comment.authorName) · \(comment.timeAgo)")
                            .font(.system(size: 12))
                            .foregroundColor(vm.theme.textSecondary)
                    }
                    Text(comment.isTranslated ? (comment.translatedText ?? comment.text) : comment.text)
                        .font(.system(size: 14))
                        .foregroundColor(vm.theme.textPrimary)
                }
                Spacer()
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color(argb: comment.videoThumbnailColor), Color(argb: comment.videoThumbnailEndColor)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: comment.isShort ? 30 : 48, height: comment.isShort ? 48 : 30)
            }

            if !comment.quickReplies.isEmpty && comment.replies.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(comment.quickReplies, id: \.self) { qr in
                            Button(qr) { vm.sendReply(commentId: comment.id, text: qr) }
                                .font(.system(size: 12))
                                .foregroundColor(vm.theme.textPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(vm.theme.surfaceVariant)
                                .cornerRadius(16)
                        }
                    }
                }
            }

            ForEach(comment.replies, id: \.self) { r in
                HStack(spacing: 6) {
                    Rectangle().fill(vm.theme.accentBlue).frame(width: 2)
                    Text("\(vm.currentChannel.name): \(r)")
                        .font(.system(size: 12.5))
                        .foregroundColor(vm.theme.textSecondary)
                }
            }

            HStack(spacing: 18) {
                Button { vm.toggleCommentLike(comment.id) } label: {
                    HStack(spacing: 4) {
                        Image(systemName: comment.isLiked ? "hand.thumbsup.fill" : "hand.thumbsup")
                        if comment.likesCount > 0 { Text("\(comment.likesCount)") }
                    }
                    .foregroundColor(comment.isLiked ? vm.theme.accentBlue : vm.theme.textSecondary)
                }
                Button { vm.toggleCommentDislike(comment.id) } label: {
                    Image(systemName: comment.isDisliked ? "hand.thumbsdown.fill" : "hand.thumbsdown")
                        .foregroundColor(comment.isDisliked ? vm.theme.textPrimary : vm.theme.textSecondary)
                }
                Button { vm.toggleCommentHeart(comment.id) } label: {
                    Image(systemName: comment.hasCreatorHeart ? "heart.fill" : "heart")
                        .foregroundColor(comment.hasCreatorHeart ? StudioTheme.red : vm.theme.textSecondary)
                }
                Button {
                    replyingTo = comment
                    replyDraft = vm.generateSmartReply(for: comment)
                } label: {
                    Image(systemName: "arrowshape.turn.up.left")
                        .foregroundColor(vm.theme.textSecondary)
                }
                Button { vm.toggleCommentTranslation(comment.id) } label: {
                    Image(systemName: "globe")
                        .foregroundColor(comment.isTranslated ? vm.theme.accentBlue : vm.theme.textSecondary)
                }
                Spacer()
                Button { menuComment = comment } label: {
                    Image(systemName: "ellipsis").rotationEffect(.degrees(90)).foregroundColor(vm.theme.textSecondary)
                }
            }
            .font(.system(size: 14))
        }
    }
}
