import SwiftUI

struct SettingsView: View {
    @AppStorage("appearanceMode") private var appearanceMode = AppearancePreference.system.rawValue
    @State private var activeGuide: SettingsGuide?

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeading(title: "Appearance", subtitle: "Choose a look or follow your iPhone's system setting.")
                    Picker("Appearance", selection: $appearanceMode) {
                        ForEach(AppearancePreference.allCases) { preference in
                            Text(preference.title).tag(preference.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("App appearance")
                }
                .handlerCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "iOS Settings guides", subtitle: "Step-by-step routes; no unsupported deep links.")
                    VStack(spacing: 3) {
                        GuideActionRow(guide: .batteryUsage) { activeGuide = .batteryUsage }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .batteryHealth) { activeGuide = .batteryHealth }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .charging) { activeGuide = .charging }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .storage) { activeGuide = .storage }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .backgroundRefresh) { activeGuide = .backgroundRefresh }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .reduceMotion) { activeGuide = .reduceMotion }
                    }
                    .handlerCard(padding: 12)
                }

                VStack(alignment: .leading, spacing: 13) {
                    HStack(spacing: 10) {
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(HandlerPalette.accent)
                        SectionHeading(title: "Privacy, by design")
                    }
                    Text("Battery, storage, thermal, device, and network-path details are read from local iOS APIs. The app makes no network requests and sends nothing to a server. It does not keep a device-data history; only your appearance preference is saved locally.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    Text("No account, advertising, analytics, or permission to access photos, location, contacts, or file contents is requested. Guidance and status notices appear only in-app; the app sends no push or local notifications and requests no notification permission. iOS Settings remains the source for private battery and storage breakdowns.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .handlerCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Honest limits", subtitle: "The app guides; iOS and each app keep control.")
                    LimitationsNote()
                    Text("No CPU/GPU boost, force-close controls, multitasking controls, custom charge cutoff, or guaranteed battery-life/FPS improvement. iPhone Handler also cannot promise a lag-free phone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 2)
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        HandlerMark(size: 46)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("iPhone Handler")
                                .font(.headline)
                            Text("Version \(appVersion)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text("An original SwiftUI project. No third-party app template or external runtime dependency is included.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .handlerCard()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(HandlerPalette.pageBackground.ignoresSafeArea())
        .sheet(item: $activeGuide) { guide in
            SettingsGuideSheet(guide: guide)
        }
    }
}
