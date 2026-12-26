import SwiftUI

struct StudioSplashScreen: View {
    let isDarkMode: Bool
    let onFinished: () -> Void

    @State private var stage: Int = 1 // 1 = Logo, 2 = Skeleton

    var bgColor: Color { isDarkMode ? Color(hex: 0x0F0F0F) : Color(hex: 0xFFFFFF) }
    var skeletonColor: Color { isDarkMode ? Color(hex: 0x242424) : Color(hex: 0xE8E8E8) }
    var textColor: Color { isDarkMode ? .white : Color(hex: 0x0F0F0F) }

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            if stage == 1 {
                // SCREEN 1: Centered YouTube Studio Hexagon Icon (exact match from Android StudioSplashScreen.kt)
                StudioHexagonLogo(size: 105, innerColor: isDarkMode ? bgColor : .white)
            } else {
                // SCREEN 2: Exact Dashboard Skeleton Loading Screen
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        HStack(spacing: 7) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(StudioTheme.red)
                                .frame(width: 32, height: 23)
                                .overlay(
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white)
                                )
                            Text("Studio")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textColor)
                        }
                        Spacer()
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 26))
                            .foregroundColor(textColor)
                    }
                    .padding(.vertical, 6)

                    HStack(spacing: 16) {
                        Circle().fill(skeletonColor).frame(width: 76, height: 76)
                        VStack(alignment: .leading, spacing: 8) {
                            RoundedRectangle(cornerRadius: 8).fill(skeletonColor).frame(width: 135, height: 15)
                            RoundedRectangle(cornerRadius: 7).fill(skeletonColor).frame(width: 100, height: 13)
                            RoundedRectangle(cornerRadius: 7).fill(skeletonColor).frame(width: 100, height: 13)
                        }
                    }

                    RoundedRectangle(cornerRadius: 7).fill(skeletonColor).frame(width: 145, height: 13).padding(.top, 6)

                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 12).fill(skeletonColor).frame(height: 72)
                        RoundedRectangle(cornerRadius: 12).fill(skeletonColor).frame(height: 72)
                    }
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 12).fill(skeletonColor).frame(height: 72)
                        RoundedRectangle(cornerRadius: 12).fill(skeletonColor).frame(height: 72)
                    }

                    RoundedRectangle(cornerRadius: 7).fill(skeletonColor).frame(width: 205, height: 13).padding(.top, 6)

                    RoundedRectangle(cornerRadius: 14).fill(skeletonColor).frame(height: 130)
                    RoundedRectangle(cornerRadius: 14).fill(skeletonColor).frame(height: 130)
                    RoundedRectangle(cornerRadius: 14).fill(skeletonColor).frame(height: 70)

                    Spacer()
                }
                .padding(.horizontal, 16)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 950_000_000)
            stage = 2
            try? await Task.sleep(nanoseconds: 850_000_000)
            onFinished()
        }
    }
}
