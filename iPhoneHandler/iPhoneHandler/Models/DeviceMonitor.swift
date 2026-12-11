import Combine
import Darwin
import Foundation
import Network
import UIKit

struct StorageSnapshot: Equatable {
    let totalBytes: Int64
    let availableBytes: Int64

    init(totalBytes: Int64, availableBytes: Int64) {
        self.totalBytes = max(0, totalBytes)
        self.availableBytes = min(max(0, availableBytes), max(0, totalBytes))
    }

    var usedBytes: Int64 { max(0, totalBytes - availableBytes) }
    var usedFraction: Double { totalBytes > 0 ? Double(usedBytes) / Double(totalBytes) : 0 }
    var usedPercent: Int { Int((usedFraction * 100).rounded()) }

    var totalLabel: String { Self.format(totalBytes) }
    var availableLabel: String { Self.format(availableBytes) }
    var usedLabel: String { Self.format(usedBytes) }

    private static func format(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

enum BatteryConnectionState: Equatable {
    case charging
    case unplugged
    case full
    case unknown

    init(_ state: UIDevice.BatteryState) {
        switch state {
        case .charging: self = .charging
        case .unplugged: self = .unplugged
        case .full: self = .full
        case .unknown: self = .unknown
        @unknown default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .charging: return "Charging"
        case .unplugged: return "On battery"
        case .full: return "Fully charged"
        case .unknown: return "Status unavailable"
        }
    }

    var symbolName: String {
        switch self {
        case .charging: return "bolt.fill"
        case .unplugged: return "battery.75"
        case .full: return "battery.100"
        case .unknown: return "battery.0"
        }
    }
}

enum ThermalCondition: Equatable {
    case nominal
    case fair
    case serious
    case critical
    case unknown

    init(_ state: ProcessInfo.ThermalState) {
        switch state {
        case .nominal: self = .nominal
        case .fair: self = .fair
        case .serious: self = .serious
        case .critical: self = .critical
        @unknown default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .nominal: return "Normal"
        case .fair: return "Elevated"
        case .serious: return "High"
        case .critical: return "Critical"
        case .unknown: return "Unavailable"
        }
    }

    var detail: String {
        switch self {
        case .nominal: return "iOS reports no thermal pressure."
        case .fair: return "iOS reports some thermal pressure."
        case .serious, .critical: return "iOS reports significant thermal pressure. Let the phone cool naturally."
        case .unknown: return "The system did not provide a thermal reading."
        }
    }

    var symbolName: String {
        switch self {
        case .nominal: return "thermometer.medium"
        case .fair: return "thermometer.high"
        case .serious, .critical: return "thermometer.high"
        case .unknown: return "thermometer"
        }
    }

    var isElevated: Bool { self == .fair || self == .serious || self == .critical }
}

struct NetworkSnapshot: Equatable {
    let title: String
    let detail: String
    let symbolName: String
    let hasRoute: Bool

    static let checking = NetworkSnapshot(
        title: "Checking",
        detail: "Waiting for iOS network status.",
        symbolName: "network",
        hasRoute: false
    )

    static let unavailable = NetworkSnapshot(
        title: "No connection",
        detail: "iOS reports no active network path.",
        symbolName: "wifi.slash",
        hasRoute: false
    )

    init(path: NWPath) {
        guard path.status == .satisfied else {
            self = .unavailable
            return
        }

        let interface: String
        let symbol: String
        if path.usesInterfaceType(.wifi) {
            interface = "Wi-Fi"
            symbol = "wifi"
        } else if path.usesInterfaceType(.cellular) {
            interface = "Cellular"
            symbol = "antenna.radiowaves.left.and.right"
        } else if path.usesInterfaceType(.wiredEthernet) {
            interface = "Ethernet"
            symbol = "cable.connector"
        } else {
            interface = "Network"
            symbol = "network"
        }

        self.init(
            title: "Connected · \(interface)",
            detail: "An active route is available. Internet access is not tested.",
            symbolName: symbol,
            hasRoute: true
        )
    }

    private init(title: String, detail: String, symbolName: String, hasRoute: Bool) {
        self.title = title
        self.detail = detail
        self.symbolName = symbolName
        self.hasRoute = hasRoute
    }
}

struct DeviceIdentity {
    let name: String
    let detail: String

    static func current() -> DeviceIdentity {
        #if targetEnvironment(simulator)
        return DeviceIdentity(
            name: "\(UIDevice.current.model) Simulator",
            detail: "The simulator may not match your physical iPhone model."
        )
        #else
        let identifier = hardwareIdentifier()
        if let identifier, let knownName = knownModels[identifier] {
            return DeviceIdentity(name: knownName, detail: "Matched from hardware identifier · \(identifier)")
        }
        if let identifier {
            return DeviceIdentity(
                name: UIDevice.current.model,
                detail: "Hardware identifier · \(identifier). UIKit does not provide a friendly model name."
            )
        }
        return DeviceIdentity(
            name: UIDevice.current.model,
            detail: "Exact model name is not available through UIKit."
        )
        #endif
    }

    private static let knownModels: [String: String] = [
        "iPhone14,3": "iPhone 13 Pro Max",
        "iPhone14,2": "iPhone 13 Pro",
        "iPhone14,5": "iPhone 13",
        "iPhone14,4": "iPhone 13 mini",
        "iPhone13,4": "iPhone 12 Pro Max",
        "iPhone13,3": "iPhone 12 Pro",
        "iPhone13,2": "iPhone 12",
        "iPhone13,1": "iPhone 12 mini",
        "iPhone14,7": "iPhone 14",
        "iPhone14,8": "iPhone 14 Plus",
        "iPhone15,2": "iPhone 14 Pro",
        "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone15,4": "iPhone 15",
        "iPhone15,5": "iPhone 15 Plus",
        "iPhone16,1": "iPhone 15 Pro",
        "iPhone16,2": "iPhone 15 Pro Max"
    ]

    private static func hardwareIdentifier() -> String? {
        var size = 0
        guard sysctlbyname("hw.machine", nil, &size, nil, 0) == 0, size > 0 else { return nil }

        var machine = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.machine", &machine, &size, nil, 0) == 0 else { return nil }
        let identifier = String(cString: machine)
        return identifier.isEmpty ? nil : identifier
    }
}

final class DeviceMonitor: ObservableObject {
    @Published private(set) var batteryLevel: Int?
    @Published private(set) var batteryConnection: BatteryConnectionState = .unknown
    @Published private(set) var storage: StorageSnapshot?
    @Published private(set) var thermalCondition = ThermalCondition(ProcessInfo.processInfo.thermalState)
    @Published private(set) var network = NetworkSnapshot.checking
    @Published private(set) var deviceName: String
    @Published private(set) var deviceDetail: String
    @Published private(set) var iosVersion = UIDevice.current.systemVersion
    @Published private(set) var lastUpdated = Date()
    @Published private(set) var isRefreshing = false

    private let pathMonitor = NWPathMonitor()
    private let pathQueue = DispatchQueue(label: "com.arenaai.iphonehandler.network-monitor")
    private var cancellables = Set<AnyCancellable>()

    init() {
        let identity = DeviceIdentity.current()
        deviceName = identity.name
        deviceDetail = identity.detail

        UIDevice.current.isBatteryMonitoringEnabled = true
        observeSystemChanges()
        pathMonitor.pathUpdateHandler = { [weak self] path in
            let snapshot = NetworkSnapshot(path: path)
            DispatchQueue.main.async {
                self?.network = snapshot
                self?.lastUpdated = Date()
            }
        }
        pathMonitor.start(queue: pathQueue)
        refresh()
    }

    deinit {
        pathMonitor.cancel()
        UIDevice.current.isBatteryMonitoringEnabled = false
    }

    func refresh() {
        isRefreshing = true
        updateBattery()
        updateStorage()
        updateThermalCondition()
        lastUpdated = Date()
        isRefreshing = false
    }

    private func observeSystemChanges() {
        NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .merge(with: NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateBattery() }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: ProcessInfo.thermalStateDidChangeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateThermalCondition() }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
    }

    private func updateBattery() {
        let level = UIDevice.current.batteryLevel
        batteryLevel = level >= 0 ? Int((level * 100).rounded()) : nil
        batteryConnection = BatteryConnectionState(UIDevice.current.batteryState)
        lastUpdated = Date()
    }

    private func updateStorage() {
        let homeURL = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        let keys: Set<URLResourceKey> = [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey
        ]

        do {
            let values = try homeURL.resourceValues(forKeys: keys)
            guard let total = values.volumeTotalCapacity, total > 0 else {
                storage = nil
                return
            }

            let available: Int64?
            if let importantCapacity = values.volumeAvailableCapacityForImportantUsage {
                available = importantCapacity
            } else if let capacity = values.volumeAvailableCapacity {
                available = Int64(capacity)
            } else {
                available = nil
            }

            guard let available else {
                storage = nil
                return
            }
            storage = StorageSnapshot(totalBytes: Int64(total), availableBytes: available)
        } catch {
            storage = nil
        }
    }

    private func updateThermalCondition() {
        thermalCondition = ThermalCondition(ProcessInfo.processInfo.thermalState)
        lastUpdated = Date()
    }
}
