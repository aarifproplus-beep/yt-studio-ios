import SwiftUI

struct CommentsView: View {
    @EnvironmentObject var vm: StudioViewModel
    @State private var replyingComment: CommentItem? = nil
    @State private var replyDraft: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Comments")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(vm.theme.textPrimary)
                    .padding(.top, 4)

                ForEach(vm.comments) { comment in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(StudioTheme.blue.opacity(0.25))
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Text(String(comment.authorName.prefix(1)))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(StudioTheme.blueLight)
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(comment.authorName) • \(comment.timeAgo)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(vm.theme.textSecondary)
                                Text(comment.videoTitle)
                                    .font(.system(size: 11))
                                    .foregroundColor(vm.theme.textMuted)
                                    .lineLimit(1)
                            }
                            Spacer()
                        }

                        Text(comment.text)
                            .font(.system(size: 14))
                            .foregroundColor(vm.theme.textPrimary)

                        if let reply = comment.replyText {
                            HStack(spacing: 8) {
                                Rectangle()
                                    .fill(StudioTheme.blueLight)
                                    .frame(width: 2)
                                Text("You: \(reply)")
                                    .font(.system(size: 13))
                                    .foregroundColor(vm.theme.textSecondary)
                            }
                            .padding(.vertical, 2)
                        }

                        HStack(spacing: 18) {
                            Button {
                                vm.toggleHeart(for: comment.id)
                            } label: {
                                Label(
                                    comment.isHearted ? "Hearted" : "Heart",
                                    systemImage: comment.isHearted ? "heart.fill" : "heart"
                                )
                                .foregroundColor(comment.isHearted ? StudioTheme.red : vm.theme.textSecondary)
                            }

                            Button {
                                replyingComment = comment
                                replyDraft = vm.generateSuggestedReply(for: comment)
                            } label: {
                                Label("AI Reply", systemImage: "sparkles")
                                    .foregroundColor(StudioTheme.blueLight)
                            }
                        }
                        .font(.system(size: 12, weight: .medium))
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
            .padding(16)
        }
        .sheet(item: $replyingComment) { comment in
            NavigationStack {
                VStack(alignment: .leading, spacing: 16) {
                    Text(comment.text)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    TextEditor(text: $replyDraft)
                        .frame(height: 120)
                        .padding(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.3))
                        )
                    Spacer()
                }
                .padding()
                .navigationTitle("Reply to \(comment.authorName)")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { replyingComment = nil }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Send") {
                            vm.reply(to: comment.id, text: replyDraft)
                            replyingComment = nil
                        }
                        .disabled(replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
