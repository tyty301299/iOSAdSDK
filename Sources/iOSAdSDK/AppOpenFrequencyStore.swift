import Foundation

/// Stores last shown time for App Open frequency capping. Uses UserDefaults; for tests, use short interval or reset.
enum AppOpenFrequencyStore {
    private static let key = "iOSAdSDK.AppOpen.lastShownDate"

    static func lastShownDate() -> Date? {
        UserDefaults.standard.object(forKey: key) as? Date
    }

    static func recordShown() {
        UserDefaults.standard.set(Date(), forKey: key)
    }

    /// Resets last shown time. For testing only.
    static func resetForTesting() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
