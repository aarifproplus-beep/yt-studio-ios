import Foundation
import UIKit

final class StudioStorage {
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private var docsDir: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func fileURL(_ name: String) -> URL {
        docsDir.appendingPathComponent("ytstudio_\(name).json")
    }

    private func saveJSON<T: Encodable>(_ value: T, key: String) {
        if let data = try? encoder.encode(value) {
            try? data.write(to: fileURL(key), options: .atomic)
        }
    }

    private func loadJSON<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = try? Data(contentsOf: fileURL(key)) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    // Save custom image from UIImage / Data to Documents and return file path string
    func saveImageData(_ data: Data, prefix: String = "img") -> String? {
        let filename = "\(prefix)_\(UUID().uuidString).jpg"
        let url = docsDir.appendingPathComponent(filename)
        if let img = UIImage(data: data), let jpeg = img.jpegData(compressionQuality: 0.85) {
            try? jpeg.write(to: url, options: .atomic)
            return url.path
        }
        try? data.write(to: url, options: .atomic)
        return url.path
    }

    // MARK: Channels
    func saveChannels(_ channels: [ChannelInfo]) { saveJSON(channels, key: "channels") }
    func loadChannels() -> [ChannelInfo]? { loadJSON([ChannelInfo].self, key: "channels") }

    func saveActiveChannelId(_ id: String) { defaults.set(id, forKey: "active_channel_id") }
    func loadActiveChannelId() -> String? { defaults.string(forKey: "active_channel_id") }

    // MARK: Per-channel Data
    func saveVideos(_ channelId: String, _ videos: [VideoItem]) { saveJSON(videos, key: "videos_\(channelId)") }
    func loadVideos(_ channelId: String) -> [VideoItem]? { loadJSON([VideoItem].self, key: "videos_\(channelId)") }

    func saveComments(_ channelId: String, _ comments: [CommentItem]) { saveJSON(comments, key: "comments_\(channelId)") }
    func loadComments(_ channelId: String) -> [CommentItem]? { loadJSON([CommentItem].self, key: "comments_\(channelId)") }

    func saveChannelAnalytics(_ channelId: String, _ data: ChannelAnalyticsData) { saveJSON(data, key: "analytics_\(channelId)") }
    func loadChannelAnalytics(_ channelId: String) -> ChannelAnalyticsData? { loadJSON(ChannelAnalyticsData.self, key: "analytics_\(channelId)") }

    func saveIsManualAnalytics(_ channelId: String, _ manual: Bool) { defaults.set(manual, forKey: "manual_analytics_\(channelId)") }
    func loadIsManualAnalytics(_ channelId: String) -> Bool { defaults.bool(forKey: "manual_analytics_\(channelId)") }

    func saveNotifications(_ items: [NotificationItem]) { saveJSON(items, key: "notifications") }
    func loadNotifications() -> [NotificationItem]? { loadJSON([NotificationItem].self, key: "notifications") }

    func saveGeographies(_ channelId: String, _ items: [GeographyItem]) { saveJSON(items, key: "geo_\(channelId)") }
    func loadGeographies(_ channelId: String) -> [GeographyItem]? { loadJSON([GeographyItem].self, key: "geo_\(channelId)") }

    func saveBreakdown(_ channelId: String, _ name: String, _ items: [AnalyticsBreakdownItem]) {
        saveJSON(items, key: "bd_\(channelId)_\(name)")
    }
    func loadBreakdown(_ channelId: String, _ name: String) -> [AnalyticsBreakdownItem]? {
        loadJSON([AnalyticsBreakdownItem].self, key: "bd_\(channelId)_\(name)")
    }

    func saveMonthlyEarnings(_ channelId: String, _ items: [MonthlyEarningItem]) {
        saveJSON(items, key: "monthly_earn_\(channelId)")
    }
    func loadMonthlyEarnings(_ channelId: String) -> [MonthlyEarningItem]? {
        loadJSON([MonthlyEarningItem].self, key: "monthly_earn_\(channelId)")
    }

    func saveChartPoints(_ channelId: String, _ key: String, _ points: [Float]) {
        saveJSON(points, key: "chart_\(channelId)_\(key)")
    }
    func loadChartPoints(_ channelId: String, _ key: String) -> [Float]? {
        loadJSON([Float].self, key: "chart_\(channelId)_\(key)")
    }

    func saveEnabledContentSections(_ sections: [String]) { defaults.set(sections, forKey: "enabled_content_sections") }
    func loadEnabledContentSections() -> [String]? { defaults.stringArray(forKey: "enabled_content_sections") }

    // MARK: Settings & Preferences
    func saveCurrencyType(_ currency: CurrencyType) { defaults.set(currency.rawValue, forKey: "currency_type") }
    func loadCurrencyType() -> CurrencyType {
        CurrencyType(rawValue: defaults.string(forKey: "currency_type") ?? "") ?? .usd
    }

    func saveUsdToInrRate(_ rate: Double) { defaults.set(rate, forKey: "usd_inr_rate") }
    func loadUsdToInrRate() -> Double {
        let r = defaults.double(forKey: "usd_inr_rate")
        return r > 0 ? r : FormatUtils.defaultUsdToInrRate
    }

    func saveAppearanceTheme(_ theme: String) { defaults.set(theme, forKey: "appearance_theme") }
    func loadAppearanceTheme() -> String { defaults.string(forKey: "appearance_theme") ?? "Use device theme" }

    func saveDarkMode(_ isDark: Bool) { defaults.set(isDark, forKey: "is_dark_mode") }
    func loadDarkMode() -> Bool {
        if defaults.object(forKey: "is_dark_mode") == nil { return true }
        return defaults.bool(forKey: "is_dark_mode")
    }

    func saveClipsEnabled(_ v: Bool) { defaults.set(v, forKey: "clips_enabled") }
    func loadClipsEnabled() -> Bool { defaults.object(forKey: "clips_enabled") == nil ? true : defaults.bool(forKey: "clips_enabled") }

    func saveHypeEnabled(_ v: Bool) { defaults.set(v, forKey: "hype_enabled") }
    func loadHypeEnabled() -> Bool { defaults.object(forKey: "hype_enabled") == nil ? true : defaults.bool(forKey: "hype_enabled") }

    func saveCensorCaptionsEnabled(_ v: Bool) { defaults.set(v, forKey: "censor_captions") }
    func loadCensorCaptionsEnabled() -> Bool { defaults.bool(forKey: "censor_captions") }

    func saveAutoDubbingEnabled(_ v: Bool) { defaults.set(v, forKey: "auto_dubbing") }
    func loadAutoDubbingEnabled() -> Bool { defaults.bool(forKey: "auto_dubbing") }

    func saveTagProductsEnabled(_ v: Bool) { defaults.set(v, forKey: "tag_products") }
    func loadTagProductsEnabled() -> Bool { defaults.bool(forKey: "tag_products") }

    func saveAudienceSetting(_ v: String) { defaults.set(v, forKey: "audience_setting") }
    func loadAudienceSetting() -> String { defaults.string(forKey: "audience_setting") ?? "No, set this channel as not made for kids" }

    func saveCountryResidence(_ v: String) { defaults.set(v, forKey: "country_residence") }
    func loadCountryResidence() -> String { defaults.string(forKey: "country_residence") ?? "India" }

    func saveManualDateEnabled(_ v: Bool) { defaults.set(v, forKey: "manual_date_enabled") }
    func loadManualDateEnabled() -> Bool { defaults.bool(forKey: "manual_date_enabled") }

    func saveDateOffsetDays(_ v: Int64) { defaults.set(v, forKey: "date_offset_days") }
    func loadDateOffsetDays() -> Int64 { Int64(defaults.integer(forKey: "date_offset_days")) }

    func saveCustomIcon(_ key: String, path: String?) {
        if let path = path { defaults.set(path, forKey: "custom_icon_\(key)") }
        else { defaults.removeObject(forKey: "custom_icon_\(key)") }
    }
    func loadCustomIcon(_ key: String) -> String? { defaults.string(forKey: "custom_icon_\(key)") }

    func saveCustomNavLabel(_ key: String, label: String) { defaults.set(label, forKey: "custom_nav_label_\(key)") }
    func loadCustomNavLabel(_ key: String, fallback: String) -> String {
        defaults.string(forKey: "custom_nav_label_\(key)") ?? fallback
    }

    // Non-monetized eligibility overrides
    func saveCriteriaSubs(_ v: Int64) { defaults.set(v, forKey: "criteria_subs") }
    func loadCriteriaSubs() -> Int64? { defaults.object(forKey: "criteria_subs") == nil ? nil : Int64(defaults.integer(forKey: "criteria_subs")) }

    func saveCriteriaWatchHours(_ v: Double) { defaults.set(v, forKey: "criteria_watch_hours") }
    func loadCriteriaWatchHours() -> Double? { defaults.object(forKey: "criteria_watch_hours") == nil ? nil : defaults.double(forKey: "criteria_watch_hours") }

    func saveCriteriaShortsViews(_ v: Int64) { defaults.set(v, forKey: "criteria_shorts_views") }
    func loadCriteriaShortsViews() -> Int64? { defaults.object(forKey: "criteria_shorts_views") == nil ? nil : Int64(defaults.integer(forKey: "criteria_shorts_views")) }

    func saveCriteriaDate(_ v: String) { defaults.set(v, forKey: "criteria_date") }
    func loadCriteriaDate() -> String? { defaults.string(forKey: "criteria_date") }
}
