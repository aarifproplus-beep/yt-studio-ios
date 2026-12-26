import SwiftUI

// MARK: Smooth Line / Area Chart with interactive drag scrubber & benchmark band
struct StudioLineChartView: View {
    let points: [Float]
    var lineColor: Color = StudioTheme.blueLight
    var showBenchmarkBand: Bool = true
    var xLabels: [String] = []
    var valueFormatter: ((Float) -> String)? = nil
    var isDark: Bool = true

    @State private var selectedIndex: Int? = nil

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let safePts = points.count >= 2 ? points : [0.3, 0.5, 0.45, 0.7]
                let minV: Float = 0.0
                let maxV: Float = max(1.0, safePts.max() ?? 1.0)
                let stepX = w / CGFloat(max(1, safePts.count - 1))

                ZStack(alignment: .topLeading) {
                    Canvas { ctx, size in
                        // Grid lines
                        for i in 0...3 {
                            let y = h * CGFloat(i) / 3.0
                            var grid = Path()
                            grid.move(to: CGPoint(x: 0, y: y))
                            grid.addLine(to: CGPoint(x: w, y: y))
                            ctx.stroke(grid, with: .color(Color.gray.opacity(0.18)), lineWidth: 0.7)
                        }

                        // Typical benchmark band
                        if showBenchmarkBand {
                            let bandTop = h * 0.35
                            let bandBottom = h * 0.65
                            let rect = CGRect(x: 0, y: bandTop, width: w, height: bandBottom - bandTop)
                            ctx.fill(Path(rect), with: .color(Color.gray.opacity(isDark ? 0.14 : 0.12)))
                        }

                        func pt(_ i: Int) -> CGPoint {
                            let norm = CGFloat((safePts[i] - minV) / max(0.01, maxV - minV))
                            return CGPoint(x: CGFloat(i) * stepX, y: h - norm * (h - 16) - 8)
                        }

                        var linePath = Path()
                        var areaPath = Path()
                        let first = pt(0)
                        linePath.move(to: first)
                        areaPath.move(to: CGPoint(x: first.x, y: h))
                        areaPath.addLine(to: first)

                        for i in 1..<safePts.count {
                            let prev = pt(i - 1)
                            let curr = pt(i)
                            let midX = (prev.x + curr.x) / 2
                            linePath.addCurve(to: curr, control1: CGPoint(x: midX, y: prev.y), control2: CGPoint(x: midX, y: curr.y))
                            areaPath.addCurve(to: curr, control1: CGPoint(x: midX, y: prev.y), control2: CGPoint(x: midX, y: curr.y))
                        }
                        let last = pt(safePts.count - 1)
                        areaPath.addLine(to: CGPoint(x: last.x, y: h))
                        areaPath.closeSubpath()

                        ctx.fill(areaPath, with: .linearGradient(
                            Gradient(colors: [lineColor.opacity(0.26), lineColor.opacity(0.02)]),
                            startPoint: CGPoint(x: 0, y: 0),
                            endPoint: CGPoint(x: 0, y: h)
                        ))
                        ctx.stroke(linePath, with: .color(lineColor), style: StrokeStyle(lineWidth: 2.3, lineCap: .round, lineJoin: .round))

                        // Scrubber dot
                        if let idx = selectedIndex, idx >= 0, idx < safePts.count {
                            let p = pt(idx)
                            var vline = Path()
                            vline.move(to: CGPoint(x: p.x, y: 0))
                            vline.addLine(to: CGPoint(x: p.x, y: h))
                            ctx.stroke(vline, with: .color(lineColor.opacity(0.55)), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                            ctx.fill(Path(ellipseIn: CGRect(x: p.x - 5.5, y: p.y - 5.5, width: 11, height: 11)), with: .color(lineColor))
                            ctx.stroke(Path(ellipseIn: CGRect(x: p.x - 5.5, y: p.y - 5.5, width: 11, height: 11)), with: .color(.white), lineWidth: 2)
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                let raw = Int((val.location.x / max(1, stepX)).rounded())
                                selectedIndex = min(safePts.count - 1, max(0, raw))
                            }
                            .onEnded { _ in
                                selectedIndex = nil
                            }
                    )

                    if let idx = selectedIndex, idx < safePts.count {
                        let txt = valueFormatter?(safePts[idx]) ?? String(format: "%.0f%%", safePts[idx] * 100)
                        Text(txt)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.8))
                            .cornerRadius(6)
                            .padding(6)
                    }
                }
            }

            if !xLabels.isEmpty {
                HStack {
                    ForEach(xLabels.indices, id: \.self) { i in
                        Text(xLabels[i])
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                        if i < xLabels.count - 1 { Spacer() }
                    }
                }
            }
        }
    }
}

// MARK: Realtime Bar Histogram
struct StudioRealtimeBarChart: View {
    let bars: [Float]
    var barColor: Color = StudioTheme.blueLight
    var height: CGFloat = 76

    var body: some View {
        let safe = bars.isEmpty ? [0.2, 0.4, 0.6, 0.5] : bars
        let maxV = max(0.01, safe.max() ?? 1.0)
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(safe.indices, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(idx == safe.count - 1 ? barColor : barColor.opacity(0.82))
                    .frame(maxWidth: .infinity)
                    .frame(height: max(4, CGFloat(safe[idx] / maxV) * height))
            }
        }
        .frame(height: height)
    }
}

// MARK: Sparkline mini chart
struct StudioSparklineView: View {
    let points: [Float]
    var color: Color = StudioTheme.blueLight

    var body: some View {
        Canvas { ctx, size in
            guard points.count >= 2 else { return }
            let maxV = max(0.01, points.max() ?? 1)
            let minV = points.min() ?? 0
            let stepX = size.width / CGFloat(points.count - 1)
            var p = Path()
            for i in points.indices {
                let norm = CGFloat((points[i] - minV) / max(0.01, maxV - minV))
                let pt = CGPoint(x: CGFloat(i) * stepX, y: size.height - norm * (size.height - 4) - 2)
                if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

// MARK: Audience Retention Chart
struct StudioRetentionChart: View {
    let points: [Float]
    var isDark: Bool = true

    var body: some View {
        VStack(spacing: 4) {
            StudioLineChartView(
                points: points,
                lineColor: StudioTheme.blueLight,
                showBenchmarkBand: true,
                xLabels: ["0:00", "25%", "50%", "75%", "End"],
                valueFormatter: { String(format: "%.0f%% still watching", $0 * 100) },
                isDark: isDark
            )
            .frame(height: 150)
        }
    }
}
