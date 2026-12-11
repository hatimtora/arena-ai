import SwiftUI

struct SmoothnessView: View {
    @EnvironmentObject private var deviceMonitor: DeviceMonitor
    @State private var activeGuide: SettingsGuide?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                introCard

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Signals iOS shares", subtitle: "Useful context, not a benchmark or a diagnosis.")
                    storageSignal
                    thermalSignal
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Safe things to try", subtitle: "Each suggestion is optional and stays under your control.")
                    AdviceCard(
                        icon: "internaldrive.fill",
                        title: "Review space if storage is getting tight",
                        detail: "Very little free space can make updates and app tasks harder. iOS does not define one free-space number that guarantees smoothness; review Apple's storage view and decide what, if anything, to remove.",
                        source: .general
                    )
                    GuideActionRow(guide: .storage) { activeGuide = .storage }
                        .handlerCard(padding: 14, cornerRadius: 20)
                    AdviceCard(
                        icon: "thermometer.medium",
                        title: "Let a warm phone cool naturally",
                        detail: "If iOS reports elevated thermal pressure, pause demanding use, move out of direct sun, and let the phone cool. Do not put it in a fridge or freezer.",
                        source: .general
                    )
                    AdviceCard(
                        icon: "arrow.down.app.fill",
                        title: "Check the app or game's own settings",
                        detail: "Update the app when appropriate and review its graphics or frame-rate controls. Each app or game manages its own quality and FPS.",
                        source: .general
                    )
                    AdviceCard(
                        icon: "figure.walk",
                        title: "Reduce interface motion if you prefer",
                        detail: "Reduce Motion can make system transitions feel simpler. It does not increase processor speed or promise higher in-game frame rates.",
                        source: .general
                    )
                    GuideActionRow(guide: .reduceMotion) { activeGuide = .reduceMotion }
                        .handlerCard(padding: 14, cornerRadius: 20)
                }

                VStack(alignment: .leading, spacing: 9) {
                    Label("What this app cannot do", systemImage: "hand.raised.fill")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("iOS does not let third-party apps boost CPU/GPU performance, force-close other apps, or take over multitasking. iPhone Handler cannot measure another app's frame rate, guarantee that lag will stop, or change game settings for you.")
                        .font(.subheadline)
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

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "waveform.path")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                Text("SMOOTHNESS, WITHOUT HYPE")
                    .font(.caption.weight(.bold))
                    .tracking(0.85)
                    .foregroundStyle(.white.opacity(0.78))
            }
            Text("Understand the conditions. Keep expectations realistic.")
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("A storage and thermal snapshot can offer context, but neither predicts every frame drop.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(19)
        .background(HandlerPalette.heroGradient, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
    }

    private var storageSignal: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "internaldrive.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(HandlerPalette.accent)
                    .frame(width: 42, height: 42)
                    .background(HandlerPalette.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Available storage")
                        .font(.headline)
                    if let storage = deviceMonitor.storage {
                        Text("\(storage.availableLabel) free of \(storage.totalLabel)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text("Overall volume estimate from iOS. It is not a performance test.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Not available from iOS right now. Check the Storage tab for guidance.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            SourceBadge(source: deviceMonitor.storage == nil ? .general : .device)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .handlerCard()
    }

    private var thermalSignal: some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: deviceMonitor.thermalCondition.symbolName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(deviceMonitor.thermalCondition.isElevated ? HandlerPalette.amber : HandlerPalette.mint)
                .frame(width: 42, height: 42)
                .background((deviceMonitor.thermalCondition.isElevated ? HandlerPalette.amber : HandlerPalette.mint).opacity(0.13), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("System thermal state").font(.headline)
                    Spacer(minLength: 4)
                    Text(deviceMonitor.thermalCondition.title)
                        .font(.subheadline.weight(.semibold))
                }
                Text(deviceMonitor.thermalCondition.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("iOS reports a state, not the phone's temperature in degrees.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                SourceBadge(source: .device)
            }
        }
        .handlerCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("System thermal state, \(deviceMonitor.thermalCondition.title). \(deviceMonitor.thermalCondition.detail)")
    }
}
