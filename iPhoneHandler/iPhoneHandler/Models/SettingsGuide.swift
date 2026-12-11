import Foundation

enum SettingsGuide: String, CaseIterable, Identifiable {
    case batteryUsage
    case batteryHealth
    case charging
    case storage
    case backgroundRefresh
    case reduceMotion

    var id: String { rawValue }

    var title: String {
        switch self {
        case .batteryUsage: return "Review battery usage"
        case .batteryHealth: return "Battery health"
        case .charging: return "Charging options"
        case .storage: return "iPhone Storage"
        case .backgroundRefresh: return "Background App Refresh"
        case .reduceMotion: return "Reduce Motion"
        }
    }

    var subtitle: String {
        switch self {
        case .batteryUsage: return "See which apps and activities used battery."
        case .batteryHealth: return "Check the system's battery-health information."
        case .charging: return "Find Apple's built-in charging care option."
        case .storage: return "Review Apple's storage categories and recommendations."
        case .backgroundRefresh: return "Choose which apps may refresh in the background."
        case .reduceMotion: return "Reduce interface animations; this does not raise game frame rates."
        }
    }

    var iconName: String {
        switch self {
        case .batteryUsage: return "chart.bar.fill"
        case .batteryHealth: return "heart.text.square.fill"
        case .charging: return "bolt.badge.clock.fill"
        case .storage: return "internaldrive.fill"
        case .backgroundRefresh: return "arrow.clockwise.circle.fill"
        case .reduceMotion: return "figure.walk.motion"
        }
    }

    var route: String {
        switch self {
        case .batteryUsage:
            return "Settings  ›  Battery"
        case .batteryHealth, .charging:
            return "Settings  ›  Battery  ›  Battery Health & Charging"
        case .storage:
            return "Settings  ›  General  ›  iPhone Storage"
        case .backgroundRefresh:
            return "Settings  ›  General  ›  Background App Refresh"
        case .reduceMotion:
            return "Settings  ›  Accessibility  ›  Motion  ›  Reduce Motion"
        }
    }

    var steps: [String] {
        switch self {
        case .batteryUsage:
            return [
                "Open the Settings app on your iPhone.",
                "Tap Battery.",
                "Review the battery-use chart and the app list for the time period you choose."
            ]
        case .batteryHealth:
            return [
                "Open Settings, then tap Battery.",
                "Tap Battery Health & Charging.",
                "Review Maximum Capacity and any Peak Performance Capability message shown by iOS."
            ]
        case .charging:
            return [
                "Open Settings, then tap Battery.",
                "Tap Battery Health & Charging.",
                "Review Optimized Battery Charging and leave the choice to iOS if you are unsure."
            ]
        case .storage:
            return [
                "Open Settings, then tap General.",
                "Tap iPhone Storage and wait for iOS to calculate its category breakdown.",
                "Review an item before choosing any delete or offload action."
            ]
        case .backgroundRefresh:
            return [
                "Open Settings, then tap General.",
                "Tap Background App Refresh.",
                "Review individual apps. Turning this off may delay updates until you open an app."
            ]
        case .reduceMotion:
            return [
                "Open Settings, then tap Accessibility.",
                "Tap Motion.",
                "Turn on Reduce Motion if you prefer fewer interface transitions. It does not control in-game FPS."
            ]
        }
    }

    var note: String {
        switch self {
        case .batteryUsage:
            return "iOS keeps per-app battery details in Settings. Third-party apps cannot read that breakdown."
        case .batteryHealth:
            return "Battery health and cycle details are not exposed to this app. Labels and details may vary by iOS version."
        case .charging:
            return "iPhone 13 Pro Max does not provide a public third-party API for a custom charge limit. Optimized Battery Charging is controlled by iOS; this app cannot change it or stop charging at a chosen percentage."
        case .storage:
            return "iPhone Handler does not delete photos, files, or app data. The complete category view belongs to iOS Settings."
        case .backgroundRefresh:
            return "This app cannot change another app's background behavior. Make any changes yourself in Settings."
        case .reduceMotion:
            return "This changes interface animation preferences only. It is not a CPU/GPU boost and cannot promise smoother gameplay."
        }
    }
}
