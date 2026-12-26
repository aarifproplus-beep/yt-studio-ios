import Foundation

enum YouTubeChannelImporter {
    static func normalizeChannelURL(_ raw: String) -> String {
        let clean = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.isEmpty { return "" }
        if clean.hasPrefix("@") {
            return "https://www.youtube.com/\(clean)"
        }
        if !clean.lowercased().hasPrefix("http") {
            if clean.lowercased().contains("youtube.com") || clean.lowercased().contains("youtu.be") {
                return "https://\(clean)"
            }
            return "https://www.youtube.com/@\(clean.replacingOccurrences(of: " ", with: ""))"
        }
        return clean
    }

    static func fetchChannel(from rawInput: String) async throws -> ImportedYouTubeChannel {
        let normalized = normalizeChannelURL(rawInput)
        guard let url = URL(string: normalized) else {
            throw NSError(domain: "YouTubeImporter", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid YouTube URL or handle"])
        }

        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")

        let (data, _) = try await URLSession.shared.data(for: request)
        guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            throw NSError(domain: "YouTubeImporter", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not read YouTube page"])
        }

        let name = extractMeta(html: html, property: "og:title")
            ?? extractRegex(html: html, pattern: "<title>([^<]+)</title>")?.replacingOccurrences(of: " - YouTube", with: "")
            ?? "Imported Channel"

        let avatar = extractMeta(html: html, property: "og:image")
        let channelId = extractRegex(html: html, pattern: "\"channelId\":\"(UC[a-zA-Z0-9_-]{20,})\"")
            ?? extractRegex(html: html, pattern: "youtube\\.com/channel/(UC[a-zA-Z0-9_-]{20,})")
            ?? UUID().uuidString

        let handleRaw = extractRegex(html: html, pattern: "\"canonicalBaseUrl\":\"(/@[^\"]+)\"")?.replacingOccurrences(of: "/", with: "")
            ?? (rawInput.hasPrefix("@") ? rawInput : "@\(name.replacingOccurrences(of: " ", with: ""))")

        var subs: Int64 = 1250
        if let subStr = extractRegex(html: html, pattern: "([0-9.,]+\\s*[KMB]?)\\s+subscribers") {
            subs = max(0, FormatUtils.parseCompactNumber(subStr))
        }

        let sampleVideos = buildImportedVideos(channelName: name, channelId: channelId, html: html)

        return ImportedYouTubeChannel(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            handle: handleRaw,
            channelId: channelId,
            channelUrl: normalized,
            subscriberCount: subs,
            totalVideos: max(sampleVideos.count, 10),
            avatarUrl: avatar,
            videos: sampleVideos
        )
    }

    private static func extractMeta(html: String, property: String) -> String? {
        let p1 = "<meta[^>]*property=\"\(NSRegularExpression.escapedPattern(for: property))\"[^>]*content=\"([^\"]+)\""
        let p2 = "<meta[^>]*content=\"([^\"]+)\"[^>]*property=\"\(NSRegularExpression.escapedPattern(for: property))\""
        return (extractRegex(html: html, pattern: p1) ?? extractRegex(html: html, pattern: p2))?
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&quot;", with: "\"")
    }

    private static func extractRegex(html: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(html.startIndex..., in: html)
        guard let match = regex.firstMatch(in: html, options: [], range: range), match.numberOfRanges > 1 else { return nil }
        guard let r = Range(match.range(at: 1), in: html) else { return nil }
        return String(html[r])
    }

    private static func buildImportedVideos(channelName: String, channelId: String, html: String) -> [VideoItem] {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        // Extract up to 6 real videoIds if visible in HTML
        var seen = Set<String>()
        var ids: [String] = []
        if let regex = try? NSRegularExpression(pattern: "\"videoId\":\"([a-zA-Z0-9_-]{11})\"") {
            let matches = regex.matches(in: html, range: NSRange(html.startIndex..., in: html))
            for m in matches {
                if let r = Range(m.range(at: 1), in: html) {
                    let vid = String(html[r])
                    if !seen.contains(vid) {
                        seen.insert(vid)
                        ids.append(vid)
                        if ids.count >= 6 { break }
                    }
                }
            }
        }
        guard !ids.isEmpty else { return [] }
        return ids.enumerated().map { idx, vid in
            let isShort = idx >= 4
            let views = Int64((6 - idx) * 840)
            return VideoItem(
                id: "\(channelId)_\(vid)",
                title: isShort ? "\(channelName) Short #\(idx - 3) #shorts" : "\(channelName) Video #\(idx + 1)",
                description: "Imported from \(channelName)",
                type: isShort ? .short : .video,
                durationText: isShort ? "0:48" : "8:15",
                views: views,
                likes: views / 14,
                commentsCount: Int(views / 120),
                publishTimeAgo: "\(idx + 1) days ago",
                publishDate: FormatUtils.formatDate(now - Int64(idx + 1) * 86_400_000),
                visibility: .isPublic,
                monetization: .monetized,
                estimatedRevenue: FormatUtils.calculateVideoRevenue(videoId: vid, views: views, isShort: isShort, isMonetized: true, region: .india),
                ctrPercent: 6.4 + Double(idx) * 0.4,
                avgViewDuration: isShort ? "0:41" : "3:28",
                rankingInTen: min(10, idx + 1),
                thumbnailStartColor: isShort ? 0xFF6A1B9A : 0xFF1565C0,
                thumbnailEndColor: isShort ? 0xFF311B92 : 0xFF0D47A1,
                thumbnailCategory: isShort ? "SHORTS" : "VIDEO",
                viewsTrend: .up,
                ctrTrend: .check,
                durationTrend: .up,
                isShort: isShort,
                thumbnailUri: "https://i.ytimg.com/vi/\(vid)/hqdefault.jpg",
                publishTimestamp: now - Int64(idx + 1) * 86_400_000,
                youtubeUrl: isShort ? "https://www.youtube.com/shorts/\(vid)" : "https://youtu.be/\(vid)",
                youtubeVideoId: vid
            )
        }
    }
}
