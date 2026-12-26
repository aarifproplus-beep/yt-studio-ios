import Foundation

enum FormatUtils {
    static let defaultUsdToInrRate: Double = 94.90

    static func formatCompact(_ count: Int64) -> String {
        if count < 0 { return "-\(formatCompact(-count))" }
        if count < 1_000 { return "\(count)" }
        if count < 1_000_000 {
            let inK = Double(count) / 1_000.0
            let formatted = String(format: "%.1f", inK)
            if formatted == "1000.0" { return "1M" }
            if formatted.hasSuffix(".0") { return "\(Int(inK))K" }
            return "\(formatted)K"
        }
        if count < 1_000_000_000 {
            let inM = Double(count) / 1_000_000.0
            let formatted = String(format: "%.1f", inM)
            if formatted == "1000.0" { return "1B" }
            if formatted.hasSuffix(".0") { return "\(Int(inM))M" }
            return "\(formatted)M"
        }
        let inB = Double(count) / 1_000_000_000.0
        let formatted = String(format: "%.1f", inB)
        if formatted.hasSuffix(".0") { return "\(Int(inB))B" }
        return "\(formatted)B"
    }

    static func formatCompact(_ count: Double) -> String {
        formatCompact(Int64(count))
    }

    static func formatCompact(_ count: Int) -> String {
        formatCompact(Int64(count))
    }

    static func formatViews(_ views: Int64) -> String {
        "\(formatCompact(views)) views"
    }

    static func formatWithCommas(_ number: Int64) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_US")
        return f.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    static func formatWatchTime(_ hours: Double) -> String {
        if hours >= 1000.0 {
            return formatCompact(Int64(hours))
        }
        return String(format: "%.1f", hours)
    }

    static func formatCurrency(_ amountInUsd: Double, currency: CurrencyType, rate: Double = defaultUsdToInrRate) -> String {
        switch currency {
        case .usd:
            let absVal = abs(amountInUsd)
            let third = Int64((absVal * 1000.0).rounded()) % 10
            if absVal > 0.0 && absVal < 0.10 && third != 0 {
                return String(format: "$%.3f", amountInUsd)
            }
            return String(format: "$%.2f", amountInUsd)
        case .inr:
            let inInr = amountInUsd * rate
            let f = NumberFormatter()
            f.numberStyle = .decimal
            f.minimumFractionDigits = 2
            f.maximumFractionDigits = 2
            f.locale = Locale(identifier: "en_US")
            let s = f.string(from: NSNumber(value: inInr)) ?? String(format: "%.2f", inInr)
            return "₹\(s)"
        }
    }

    static func formatCurrencyCompact(_ amountInUsd: Double, currency: CurrencyType, rate: Double = defaultUsdToInrRate) -> String {
        let converted = (currency == .inr) ? (amountInUsd * rate) : amountInUsd
        if converted >= 1000.0 {
            return "\(currency.symbol)\(formatCompact(converted))"
        }
        return String(format: "%@%.2f", currency.symbol, converted)
    }

    static func parseCompactNumber(_ input: String) -> Int64 {
        let clean = input
            .replacingOccurrences(of: "+", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        if clean.hasSuffix("B") {
            return Int64((Double(clean.dropLast()) ?? 0) * 1_000_000_000)
        } else if clean.hasSuffix("M") {
            return Int64((Double(clean.dropLast()) ?? 0) * 1_000_000)
        } else if clean.hasSuffix("K") {
            return Int64((Double(clean.dropLast()) ?? 0) * 1_000)
        }
        return Int64(clean) ?? Int64(Double(clean) ?? 0)
    }

    static func parseWatchTimeHours(_ input: String) -> Double {
        let clean = input
            .lowercased()
            .replacingOccurrences(of: "hours", with: "")
            .replacingOccurrences(of: "hrs", with: "")
            .replacingOccurrences(of: "hr", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        if clean.hasSuffix("B") { return (Double(clean.dropLast()) ?? 0) * 1_000_000_000 }
        if clean.hasSuffix("M") { return (Double(clean.dropLast()) ?? 0) * 1_000_000 }
        if clean.hasSuffix("K") { return (Double(clean.dropLast()) ?? 0) * 1_000 }
        return Double(clean) ?? 0
    }

    static func parseCurrencyToUsd(_ input: String, currency: CurrencyType, rate: Double = defaultUsdToInrRate) -> Double {
        let clean = input
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let val: Double
        if clean.hasSuffix("B") { val = (Double(clean.dropLast()) ?? 0) * 1_000_000_000 }
        else if clean.hasSuffix("M") { val = (Double(clean.dropLast()) ?? 0) * 1_000_000 }
        else if clean.hasSuffix("K") { val = (Double(clean.dropLast()) ?? 0) * 1_000 }
        else { val = Double(clean) ?? 0 }
        return currency == .inr ? (val / max(rate, 0.01)) : val
    }

    static func parseCurrencyAmount(_ input: String) -> Double {
        parseCurrencyToUsd(input, currency: .usd, rate: 1.0)
    }

    static func truncateTitle(_ title: String, maxChars: Int = 33) -> String {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        if clean.isEmpty || maxChars <= 0 { return clean }
        if clean.count <= maxChars { return clean }
        let idx = clean.index(clean.startIndex, offsetBy: maxChars)
        return String(clean[..<idx]) + "..."
    }

    static func formatTimeAgo(timestampMillis: Int64, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> String {
        let diff = max(0, nowMillis - timestampMillis)
        let minutes = diff / 60_000
        let hours = diff / 3_600_000
        let days = diff / 86_400_000
        let weeks = diff / 604_800_000
        let months = diff / 2_592_000_000
        let years = diff / 31_536_000_000
        if diff < 45_000 { return "Just now" }
        if minutes < 60 { return "\(minutes) minute\(minutes == 1 ? "" : "s") ago" }
        if hours < 24 { return "\(hours) hour\(hours == 1 ? "" : "s") ago" }
        if days < 7 { return "\(days) day\(days == 1 ? "" : "s") ago" }
        if weeks < 4 { return "\(weeks) week\(weeks == 1 ? "" : "s") ago" }
        if months < 12 { return "\(months) month\(months == 1 ? "" : "s") ago" }
        return "\(years) year\(years == 1 ? "" : "s") ago"
    }

    static func formatFirstDaysHours(publishTimestamp: Int64, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> String {
        let ageMs = max(0, nowMillis - publishTimestamp)
        let totalHours = Int(ageMs / 3_600_000)
        let days = totalHours / 24
        let hours = totalHours % 24
        return days > 0 ? "First \(days) days \(hours) hours" : "First \(hours) hours"
    }

    static func formatDate(_ timestampMillis: Int64) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US")
        df.dateFormat = "MMM d, yyyy"
        return df.string(from: Date(timeIntervalSince1970: Double(timestampMillis) / 1000.0))
    }

    static func formatDateShort(_ timestampMillis: Int64) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US")
        df.dateFormat = "MMM d"
        return df.string(from: Date(timeIntervalSince1970: Double(timestampMillis) / 1000.0))
    }

    static func getDateRangeFull(referenceTimestamp: Int64, days: Int) -> String {
        let start = referenceTimestamp - Int64(max(1, days - 1)) * 86_400_000
        return "\(formatDate(start)) – \(formatDate(referenceTimestamp))"
    }

    static func getLast6Months(referenceTimestamp: Int64) -> [String] {
        let cal = Calendar.current
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US")
        df.dateFormat = "MMMM"
        var d = Date(timeIntervalSince1970: Double(referenceTimestamp) / 1000.0)
        var list: [String] = []
        for _ in 0..<6 {
            list.append(df.string(from: d))
            d = cal.date(byAdding: .month, value: -1, to: d) ?? d
        }
        return list
    }

    static func getChartXLabels(referenceTimestamp: Int64, days: Int = 28) -> [String] {
        let span = Int64(max(days, 1)) * 86_400_000
        let p1 = referenceTimestamp - (span * 24 / 28)
        let p2 = referenceTimestamp - (span * 15 / 28)
        let p3 = referenceTimestamp - (span * 6 / 28)
        return [formatDateShort(p1), formatDateShort(p2), formatDateShort(p3), formatDateShort(referenceTimestamp)]
    }

    static func parseDurationToSeconds(_ duration: String) -> Double {
        if duration.lowercased().contains("video") { return 120.0 }
        let parts = duration.split(separator: ":").compactMap { Double($0) }
        switch parts.count {
        case 1: return parts[0]
        case 2: return parts[0] * 60 + parts[1]
        case 3: return parts[0] * 3600 + parts[1] * 60 + parts[2]
        default: return 120.0
        }
    }

    static func calculateVideoWatchTimeHours(_ video: VideoItem) -> Double {
        let dur = parseDurationToSeconds(video.durationText)
        let watchSec = (video.isShort || video.type == .short) ? max(15.0, dur * 0.75) : max(60.0, dur * 0.40)
        return (Double(video.views) * watchSec) / 3600.0
    }

    static func calculateVideoSubscribers(_ video: VideoItem) -> Int {
        if video.views >= 350 { return max(1, Int(video.views / 300)) }
        if video.views >= 60 { return 1 }
        return 0
    }

    static func calculateVideoRpm(videoId: String, isShort: Bool, region: AudienceRegion) -> Double {
        let seed = abs(videoId.hashValue % 100)
        if isShort {
            return region == .usa ? (0.09 + Double(seed) * 0.0014) : (0.012 + Double(seed) * 0.00025)
        } else {
            return region == .usa ? (2.80 + Double(seed) * 0.032) : (0.45 + Double(seed) * 0.0075)
        }
    }

    static func calculateVideoRevenue(videoId: String, views: Int64, isShort: Bool, isMonetized: Bool, region: AudienceRegion) -> Double {
        guard isMonetized, views > 0 else { return 0.0 }
        let rpm = calculateVideoRpm(videoId: videoId, isShort: isShort, region: region)
        return (Double(views) / 1000.0) * rpm
    }

    static func computeRankingsInTen(_ videos: [VideoItem]) -> [VideoItem] {
        let sorted = videos.sorted { $0.publishTimestamp > $1.publishTimestamp }
        let top10Views = sorted.prefix(10).map { $0.views }.sorted(by: >)
        return sorted.enumerated().map { idx, v in
            var copy = v
            if idx < 10, let rankIdx = top10Views.firstIndex(of: v.views) {
                copy.rankingInTen = min(10, rankIdx + 1)
            } else {
                copy.rankingInTen = min(10, max(1, (idx % 10) + 1))
            }
            return copy
        }
    }
}
