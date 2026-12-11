import SwiftUI

struct BatteryView: View {
    @EnvironmentObject private var deviceMonitor: DeviceMonitor
    @State private var activeGuide: SettingsGuide?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("A clear reading, plus practical habits. Your iPhone stays in charge of its battery controls.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                BatterySnapshotCard(
                    level: deviceMonitor.batteryLevel,
                    connection: deviceMonitor.batteryConnection
                )

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "What iOS shares", subtitle: "A current charge reading is not a battery-health diagnosis.")
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(HandlerPalette.mint)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Charge level and charging state")
                                    .font(.subheadline.weight(.semibold))
                                Text("Read locally from UIDevice. The reading can be unavailable in Simulator or when iOS does not report it.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Divider()
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(HandlerPalette.accent)
                                .font(.subheadline)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Battery health and per-app use")
                                    .font(.subheadline.weight(.semibold))
                                Text("iOS keeps maximum capacity, battery usage history, and app-by-app details in Settings. This app cannot read those values.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .handlerCard()
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Find Apple's battery tools", subtitle: "Use the system pages; iPhone Handler does not change them for you.")
                    VStack(spacing: 3) {
                        GuideActionRow(guide: .batteryUsage) { activeGuide = .batteryUsage }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .batteryHealth) { activeGuide = .batteryHealth }
                        Divider().padding(.leading, 55)
                        GuideActionRow(guide: .charging) { activeGuide = .charging }
                    }
                    .handlerCard(padding: 12)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Small changes that may help", subtitle: "These are general suggestions, not guarantees.")
                    AdviceCard(
                        icon: "sun.max.fill",
                        title: "Adjust brightness when comfortable",
                        detail: "The display can be a major source of drain. Lowering brightness or using Auto-Brightness may help in your situation.",
                        source: .general
                    )
                    AdviceCard(
                        icon: "battery.25",
                        title: "Use Low Power Mode when useful",
                        detail: "Find it in Settings › Battery or Control Center. It reduces some background activity; some tasks and visual effects may be limited while it is on.",
                        source: .general
                    )
                    AdviceCard(
                        icon: "arrow.clockwise.circle",
                        title: "Review background activity",
                        detail: "In Background App Refresh, turn off refresh only for apps that do not need it. Updates may wait until you open those apps.",
                        source: .general
                    )
                }

                Text("iPhone Handler does not set a charging limit, slow charging, or promise a fixed battery-life improvement. Charging behavior is controlled by iOS and the connected power source.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 2)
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
