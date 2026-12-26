import SwiftUI
import UIKit

// MARK: Exact Vector Icons ported from Android res/drawable/ic_*.xml

struct StudioImageView: View {
    let uri: String?
    let fallback: AnyView

    init(uri: String?, @ViewBuilder fallback: () -> some View) {
        self.uri = uri
        self.fallback = AnyView(fallback())
    }

    var body: some View {
        if let uri = uri, !uri.trimmingCharacters(in: .whitespaces).isEmpty {
            if uri.hasPrefix("http://") || uri.hasPrefix("https://"), let url = URL(string: uri) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        fallback
                    }
                }
            } else if let uiImg = UIImage(contentsOfFile: uri) {
                Image(uiImage: uiImg).resizable().scaledToFill()
            } else {
                fallback
            }
        } else {
            fallback
        }
    }
}

struct StudioHexagonLogo: View {
    var size: CGFloat = 105
    var innerColor: Color = .white

    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width
            let h = sz.height
            let cx = w / 2
            let cy = h / 2
            let outerR = w * 0.46

            var outer = Path()
            for i in 0..<6 {
                let angle = -Double.pi / 2.0 + Double(i) * (Double.pi / 3.0)
                let pt = CGPoint(x: cx + outerR * CGFloat(cos(angle)), y: cy + outerR * CGFloat(sin(angle)))
                if i == 0 { outer.move(to: pt) } else { outer.addLine(to: pt) }
            }
            outer.closeSubpath()
            ctx.fill(outer, with: .color(StudioTheme.red))

            let innerR = outerR * 0.72
            var inner = Path()
            for i in 0..<6 {
                let angle = -Double.pi / 2.0 + Double(i) * (Double.pi / 3.0)
                let pt = CGPoint(x: cx + innerR * CGFloat(cos(angle)), y: cy + innerR * CGFloat(sin(angle)))
                if i == 0 { inner.move(to: pt) } else { inner.addLine(to: pt) }
            }
            inner.closeSubpath()
            ctx.stroke(inner, with: .color(innerColor), style: StrokeStyle(lineWidth: max(2.5, size * 0.04), lineCap: .round, lineJoin: .round))

            let tri = outerR * 0.44
            var tPath = Path()
            tPath.move(to: CGPoint(x: cx - tri * 0.5, y: cy - tri * 0.65))
            tPath.addLine(to: CGPoint(x: cx + tri * 0.68, y: cy))
            tPath.addLine(to: CGPoint(x: cx - tri * 0.5, y: cy + tri * 0.65))
            tPath.closeSubpath()
            ctx.fill(tPath, with: .color(innerColor))
        }
        .frame(width: size, height: size)
    }
}

struct NavDashboardIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24.0
            let stroke = StrokeStyle(lineWidth: 2.0 * s, lineCap: .round, lineJoin: .round)
            let rects: [CGRect] = [
                CGRect(x: 3.5*s, y: 3.5*s, width: 7*s, height: 9*s),
                CGRect(x: 13.5*s, y: 3.5*s, width: 7*s, height: 5.5*s),
                CGRect(x: 3.5*s, y: 15*s, width: 7*s, height: 5.5*s),
                CGRect(x: 13.5*s, y: 11.5*s, width: 7*s, height: 9*s)
            ]
            for r in rects {
                ctx.stroke(Path(roundedRect: r, cornerRadius: 2*s), with: .color(color), style: stroke)
            }
        }.frame(width: size, height: size)
    }
}

struct NavContentIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24.0
            let stroke = StrokeStyle(lineWidth: 2.0 * s, lineCap: .round, lineJoin: .round)
            var back = Path()
            back.move(to: CGPoint(x: 18.5*s, y: 3.5*s))
            back.addLine(to: CGPoint(x: 5.5*s, y: 3.5*s))
            back.addQuadCurve(to: CGPoint(x: 3.5*s, y: 5.5*s), control: CGPoint(x: 3.5*s, y: 3.5*s))
            back.addLine(to: CGPoint(x: 3.5*s, y: 18.5*s))
            ctx.stroke(back, with: .color(color), style: stroke)

            let front = CGRect(x: 7*s, y: 7.5*s, width: 14*s, height: 13*s)
            ctx.stroke(Path(roundedRect: front, cornerRadius: 1.5*s), with: .color(color), style: stroke)

            var play = Path()
            play.move(to: CGPoint(x: 12.5*s, y: 11.5*s))
            play.addLine(to: CGPoint(x: 17*s, y: 14*s))
            play.addLine(to: CGPoint(x: 12.5*s, y: 16.5*s))
            play.closeSubpath()
            ctx.fill(play, with: .color(color))
        }.frame(width: size, height: size)
    }
}

struct NavAnalyticsIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24.0
            let stroke = StrokeStyle(lineWidth: 2.0 * s, lineCap: .round, lineJoin: .round)
            ctx.stroke(Path(roundedRect: CGRect(x: 3*s, y: 3.5*s, width: 18*s, height: 17*s), cornerRadius: 2*s), with: .color(color), style: stroke)
            var bars = Path()
            bars.move(to: CGPoint(x: 8*s, y: 16.5*s)); bars.addLine(to: CGPoint(x: 8*s, y: 8.5*s))
            bars.move(to: CGPoint(x: 12*s, y: 16.5*s)); bars.addLine(to: CGPoint(x: 12*s, y: 12.5*s))
            bars.move(to: CGPoint(x: 16*s, y: 16.5*s)); bars.addLine(to: CGPoint(x: 16*s, y: 10.5*s))
            ctx.stroke(bars, with: .color(color), style: stroke)
        }.frame(width: size, height: size)
    }
}

struct NavCommunityIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24.0
            let stroke = StrokeStyle(lineWidth: 1.9 * s, lineCap: .round, lineJoin: .round)
            // Center
            ctx.stroke(Path(ellipseIn: CGRect(x: 9.5*s, y: 6*s, width: 5*s, height: 5*s)), with: .color(color), style: stroke)
            var cb = Path()
            cb.move(to: CGPoint(x: 7.5*s, y: 19.5*s))
            cb.addQuadCurve(to: CGPoint(x: 12*s, y: 15*s), control: CGPoint(x: 7.5*s, y: 15*s))
            cb.addQuadCurve(to: CGPoint(x: 16.5*s, y: 19.5*s), control: CGPoint(x: 16.5*s, y: 15*s))
            ctx.stroke(cb, with: .color(color), style: stroke)
            // Left
            ctx.stroke(Path(ellipseIn: CGRect(x: 3.5*s, y: 8*s, width: 4*s, height: 4*s)), with: .color(color), style: stroke)
            var lb = Path()
            lb.move(to: CGPoint(x: 2*s, y: 19*s))
            lb.addQuadCurve(to: CGPoint(x: 5.5*s, y: 15.5*s), control: CGPoint(x: 2*s, y: 15.5*s))
            lb.addQuadCurve(to: CGPoint(x: 7.5*s, y: 16.2*s), control: CGPoint(x: 6.5*s, y: 15.5*s))
            ctx.stroke(lb, with: .color(color), style: stroke)
            // Right
            ctx.stroke(Path(ellipseIn: CGRect(x: 16.5*s, y: 8*s, width: 4*s, height: 4*s)), with: .color(color), style: stroke)
            var rb = Path()
            rb.move(to: CGPoint(x: 16.5*s, y: 16.2*s))
            rb.addQuadCurve(to: CGPoint(x: 18.5*s, y: 15.5*s), control: CGPoint(x: 17.5*s, y: 15.5*s))
            rb.addQuadCurve(to: CGPoint(x: 22*s, y: 19*s), control: CGPoint(x: 22*s, y: 15.5*s))
            ctx.stroke(rb, with: .color(color), style: stroke)
        }.frame(width: size, height: size)
    }
}

struct NavEarnIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            Circle().stroke(color, lineWidth: size * 0.083)
            Text("$")
                .font(.system(size: size * 0.56, weight: .semibold))
                .foregroundColor(color)
        }.frame(width: size * 0.82, height: size * 0.82)
         .frame(width: size, height: size)
    }
}

struct MetricViewsIcon: View {
    var color: Color
    var size: CGFloat = 17
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24.0
            let stroke = StrokeStyle(lineWidth: 2.0 * s, lineCap: .round, lineJoin: .round)
            var p = Path()
            p.move(to: CGPoint(x: 4.5*s, y: 4.5*s))
            p.addLine(to: CGPoint(x: 4.5*s, y: 18.5*s))
            p.addQuadCurve(to: CGPoint(x: 5.5*s, y: 19.5*s), control: CGPoint(x: 4.5*s, y: 19.5*s))
            p.addLine(to: CGPoint(x: 19.5*s, y: 19.5*s))
            p.move(to: CGPoint(x: 8.5*s, y: 16.5*s)); p.addLine(to: CGPoint(x: 8.5*s, y: 8.5*s))
            p.move(to: CGPoint(x: 12.5*s, y: 16.5*s)); p.addLine(to: CGPoint(x: 12.5*s, y: 11.5*s))
            p.move(to: CGPoint(x: 16.5*s, y: 16.5*s)); p.addLine(to: CGPoint(x: 16.5*s, y: 14*s))
            ctx.stroke(p, with: .color(color), style: stroke)
        }.frame(width: size, height: size)
    }
}

struct MetricTrendBadge: View {
    let trend: MetricTrend
    var size: CGFloat = 18
    var onTap: (() -> Void)? = nil

    @ViewBuilder
    private var badgeContent: some View {
        switch trend {
        case .up:
            Circle()
                .fill(StudioTheme.statusGreen)
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: "arrow.up")
                        .font(.system(size: size * 0.56, weight: .bold))
                        .foregroundColor(.white)
                )
        case .check:
            Circle()
                .stroke(StudioTheme.statusGreen, lineWidth: 1.6)
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.54, weight: .bold))
                        .foregroundColor(StudioTheme.statusGreen)
                )
        case .down:
            Circle()
                .fill(StudioTheme.statusSlate)
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: "arrow.down")
                        .font(.system(size: size * 0.56, weight: .bold))
                        .foregroundColor(.white)
                )
        case .none:
            EmptyView()
        }
    }

    var body: some View {
        if let onTap = onTap {
            Button(action: onTap) { badgeContent }.buttonStyle(.plain)
        } else {
            badgeContent
        }
    }
}

struct VideoThumbnailView: View {
    let video: VideoItem
    var width: CGFloat = 78
    var height: CGFloat = 44
    var cornerRadius: CGFloat = 6

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(argb: video.thumbnailStartColor), Color(argb: video.thumbnailEndColor)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            if let uri = video.thumbnailUri, !uri.isEmpty {
                StudioImageView(uri: uri) {
                    thumbnailLabel
                }
            } else {
                thumbnailLabel
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }

    private var thumbnailLabel: some View {
        VStack(spacing: 1) {
            Text(video.thumbnailCategory)
                .font(.system(size: max(6, width * 0.088), weight: .heavy))
                .foregroundColor(.white.opacity(0.95))
                .lineLimit(1)
            if let badge = video.thumbnailBadge, !badge.isEmpty, width >= 60 {
                Text(badge)
                    .font(.system(size: max(5, width * 0.068), weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 3)
                    .padding(.vertical, 1)
                    .background(Color.black.opacity(0.4))
                    .cornerRadius(2)
                    .lineLimit(1)
            }
        }
        .padding(2)
    }
}

struct ChannelAvatarView: View {
    let initials: String
    let colorHex: UInt64
    let imageUri: String?
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(argb: colorHex), Color(argb: colorHex).opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            StudioImageView(uri: imageUri) {
                Text(initials)
                    .font(.system(size: size * 0.36, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
