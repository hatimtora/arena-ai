import SwiftUI

enum AppTab: Hashable {
    case overview
    case battery
    case smoothness
    case storage
    case settings
}

enum AppearancePreference: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct RootTabView: View {
    @StateObject private var deviceMonitor = DeviceMonitor()
    @State private var selection: AppTab = .overview
    @AppStorage("appearanceMode") private var appearanceMode = AppearancePreference.system.rawValue

    private var preferredScheme: ColorScheme? {
        (AppearancePreference(rawValue: appearanceMode) ?? .system).colorScheme
    }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                DashboardView(selection: $selection)
                    .navigationTitle("iPhone Handler")
                    .navigationBarTitleDisplayMode(.large)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                deviceMonitor.refresh()
                            } label: {
                                if deviceMonitor.isRefreshing {
                                    ProgressView().controlSize(.small)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .accessibilityLabel("Refresh device snapshot")
                            .accessibilityHint("Reads the latest information available from iOS.")
                        }
                    }
            }
            .tabItem { Label("Overview", systemImage: "square.grid.2x2.fill") }
            .tag(AppTab.overview)

            NavigationStack {
                BatteryView()
                    .navigationTitle("Battery")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem { Label("Battery", systemImage: "battery.100") }
            .tag(AppTab.battery)

            NavigationStack {
                SmoothnessView()
                    .navigationTitle("Smoothness")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem { Label("Smoothness", systemImage: "waveform.path") }
            .tag(AppTab.smoothness)

            NavigationStack {
                StorageView()
                    .navigationTitle("Storage")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem { Label("Storage", systemImage: "internaldrive") }
            .tag(AppTab.storage)

            NavigationStack {
                SettingsView()
                    .navigationTitle("Settings")
                    .navigationBarTitleDisplayMode(.large)
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            .tag(AppTab.settings)
        }
        .environmentObject(deviceMonitor)
        .tint(HandlerPalette.accent)
        .preferredColorScheme(preferredScheme)
    }
}
