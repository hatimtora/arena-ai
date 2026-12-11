import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var deviceMonitor: DeviceMonitor
    @Binding var selection: AppTab

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                intro

                BatterySnapshotCard(
                    level: deviceMonitor.batteryLevel,
                    connection: deviceMonitor.batteryConnection
                )

                if deviceMonitor.thermalCondition.isElevated {
                    StatusNotice(
                        icon: deviceMonitor.thermalCondition.symbolName,
                        title: "iOS reports elevated thermal pressure",
                        detail: "\(deviceMonitor.thermalCondition.detail) This is an in-app notice based on the current system state, not a temperature reading.",
                        tint: HandlerPalette.amber
                    )
                }

                DeviceReadoutCard(
                    model: deviceMonitor.deviceName,
                    modelDetail: deviceMonitor.deviceDetail,
                    iosVersion: deviceMonitor.iosVersion,
                    network: deviceMonitor.network,
                    thermal: deviceMonitor.thermalCondition
                )

                Button {
                    selection = .storage
                } label: {
                    StorageOverviewCard(storage: deviceMonitor.storage)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens the Storage section for details and an iOS Settings guide.")

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "A little guidance", subtitle: "Safe next steps, with the source made clear.")
                    HStack(spacing: 10) {
                        QuickActionTile(title: "Battery care", icon: "bolt.heart.fill", tint: HandlerPalette.mint) {
                            selection = .battery
                        }
                        QuickActionTile(title: "Smoothness", icon: "waveform.path", tint: HandlerPalette.violet) {
                            selection = .smoothness
                        }
                    }
                }

                LimitationsNote()

                Text("Snapshot updated \(deviceMonitor.lastUpdated.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(HandlerPalette.pageBackground.ignoresSafeArea())
        .refreshable { deviceMonitor.refresh() }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                HandlerMark(size: 30)
                Text("ON-DEVICE OVERVIEW")
                    .font(.caption.weight(.bold))
                    .tracking(1.0)
                    .foregroundStyle(.secondary)
                Spacer()
                SourceBadge(source: .device)
            }
            Text("A calmer way to\nunderstand your iPhone.")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 1)
    }
}

struct BatterySnapshotCard: View {
    let level: Int?
    let connection: BatteryConnectionState

    var body: some View {
        HStack(spacing: 17) {
            BatteryRing(level: level, size: 112)
                .padding(.vertical, 2)
            VStack(alignment: .leading, spacing: 9) {
                Text("BATTERY SNAPSHOT")
                    .font(.caption2.weight(.bold))
                    .tracking(1.0)
                    .foregroundStyle(.white.opacity(0.72))
                Text(connection.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Label(level == nil ? "iOS isn't reporting a reading" : "Read directly from iOS", systemImage: level == nil ? "info.circle" : connection.symbolName)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.86))
                    .labelStyle(.titleAndIcon)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Charge level only; battery health and per-app usage stay in iOS Settings.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.74))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 26, style: .continuous).fill(HandlerPalette.heroGradient)
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 170, height: 170)
                    .offset(x: 60, y: -80)
                Circle()
                    .fill(HandlerPalette.mint.opacity(0.10))
                    .frame(width: 120, height: 120)
                    .offset(x: -185, y: 100)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .accessibilityElement(children: .contain)
    }
}

private struct DeviceReadoutCard: View {
    let model: String
    let modelDetail: String
    let iosVersion: String
    let network: NetworkSnapshot
    let thermal: ThermalCondition

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                SectionHeading(title: "Device details")
                Spacer()
                SourceBadge(source: .device)
            }

            HStack(spacing: 12) {
                Image(systemName: "iphone")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(HandlerPalette.accent)
                    .frame(width: 46, height: 46)
                    .background(HandlerPalette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(model).font(.headline).foregroundStyle(.primary)
                    Text(modelDetail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Divider()

            HStack(alignment: .top, spacing: 12) {
                ReadoutValue(title: "iOS VERSION", value: iosVersion, detail: "Software version", symbol: "gearshape.2.fill")
                Spacer(minLength: 8)
                ReadoutValue(title: "NETWORK", value: network.title, detail: network.detail, symbol: network.symbolName)
            }

            Divider()

            HStack(spacing: 10) {
                Image(systemName: thermal.symbolName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(thermal.isElevated ? HandlerPalette.amber : HandlerPalette.mint)
                    .frame(width: 30, height: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("System thermal state")
                        .font(.subheadline.weight(.medium))
                    Text("A system status, not a temperature reading")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 6)
                Text(thermal.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.trailing)
            }
            .accessibilityElement(children: .combine)
        }
        .handlerCard()
    }
}

private struct ReadoutValue: View {
    let title: String
    let value: String
    let detail: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: symbol)
                .font(.caption2.weight(.bold))
                .tracking(0.55)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct StorageOverviewCard: View {
    let storage: StorageSnapshot?

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Storage")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("Overall capacity from the system volume")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(HandlerPalette.accent)
                    .padding(9)
                    .background(HandlerPalette.accent.opacity(0.10), in: Circle())
                    .accessibilityHidden(true)
            }

            StorageMeter(storage: storage)

            Text("Category details are available in iOS Settings, not to third-party apps.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .handlerCard()
    }
}

private struct QuickActionTile: View {
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 34, height: 34)
                    .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(HandlerPalette.cardBackground, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .stroke(Color.primary.opacity(0.045), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the \(title) section.")
    }
}

struct LimitationsNote: View {
    var body: some View {
        Label {
            Text("iOS manages performance and multitasking. iPhone Handler cannot boost CPU/GPU speed, force-close other apps, or guarantee that lag will never happen.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "hand.raised.square.on.square.fill")
                .foregroundStyle(HandlerPalette.accent)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(HandlerPalette.accent.opacity(0.07), in: RoundedRectangle(cornerRadius: 19, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
