import SwiftUI

struct ConfettiOverlay: View {
    let isActive: Bool
    @State private var animate = false

    private struct Piece: Identifiable {
        let id: Int
        let xFrac: CGFloat
        let color: Color
        let size: CGFloat
        let delay: Double
        let speed: Double
        let rotation: Double
    }

    private let pieces: [Piece] = (0..<42).map { i in
        let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink]
        return Piece(
            id: i,
            xFrac: CGFloat((i * 37) % 100) / 100.0,
            color: colors[i % colors.count],
            size: CGFloat(6 + (i % 6)),
            delay: Double(i % 10) * 0.06,
            speed: 1.6 + Double(i % 5) * 0.25,
            rotation: Double((i * 53) % 360)
        )
    }

    var body: some View {
        if isActive {
            GeometryReader { geo in
                ZStack {
                    ForEach(pieces) { p in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(p.color)
                            .frame(width: p.size, height: p.size * 1.6)
                            .rotationEffect(.degrees(animate ? p.rotation + 540 : p.rotation))
                            .position(
                                x: p.xFrac * geo.size.width,
                                y: animate ? geo.size.height + 30 : -30
                            )
                            .opacity(animate ? 0.0 : 1.0)
                            .animation(
                                .easeIn(duration: p.speed).delay(p.delay),
                                value: animate
                            )
                    }
                }
            }
            .allowsHitTesting(false)
            .ignoresSafeArea()
            .onAppear {
                animate = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                    animate = true
                }
            }
        }
    }
}
