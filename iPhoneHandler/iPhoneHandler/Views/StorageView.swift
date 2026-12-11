import SwiftUI

struct StorageView: View {
    @EnvironmentObject private var deviceMonitor: DeviceMonitor
    @State private var activeGuide: SettingsGuide?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("See the overall space iOS makes available to this app, then use Apple's own storage screen for the full breakdown.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    SourceBadge(source: deviceMonitor.storage == nil ? .general : .device)
                }

                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        SectionHeading(title: "Capacity snapshot", subtitle: "An estimate of used and available device storage.")
                        Spacer(minLength: 4)
                        Image(systemName: "internaldrive.fill")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(HandlerPalette.accent)
                            .accessibilityHidden(true)
                    }
                    StorageMeter(storage: deviceMonitor.storage)
                    if let storage = deviceMonitor.storage {
                        HStack(spacing: 7) {
                            Image(systemName: "info.circle")
                                .foregroundStyle(HandlerPalette.accent)
                            Text("About \(storage.usedPercent)% used. iOS can reserve space, so this may differ from Apple's category totals.")
                                .foregroundStyle(.secondary)
                        }
                        .font(.caption)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .handlerCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "What the app cannot break down", subtitle: "Category names and sizes are shown by iOS, not shared through a public third-party API.")
                    VStack(spacing: 0) {
                        StorageCategoryRow(icon: "app.fill", title: "Apps and app data", detail: "Review app sizes and offload choices in Settings.")
                        Divider().padding(.leading, 54)
                        StorageCategoryRow(icon: "photo.fill", title: "Photos and media", detail: "Your library remains private; this app does not inspect it.")
                        Divider().padding(.leading, 54)
                        StorageCategoryRow(icon: "gearshape.fill", title: "iOS and System Data", detail: "System-managed categories can change over time.")
                    }
                    .handlerCard(padding: 13)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Review storage in iOS", subtitle: "Nothing is deleted from this app.")
                    GuideActionRow(guide: .storage) { activeGuide = .storage }
                        .handlerCard(padding: 14, cornerRadius: 20)
                    Text("In iPhone Storage, review Apple's recommendations and each item yourself. iPhone Handler never removes photos, files, or app data.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 2)
                }

                if deviceMonitor.storage == nil {
                    Label {
                        Text("A storage snapshot could not be read. Pull down to retry, or check the live capacity view in Settings › General › iPhone Storage.")
                            .font(.footnote)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .foregroundStyle(HandlerPalette.accent)
                    }
                    .padding(15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(HandlerPalette.accent.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(HandlerPalette.pageBackground.ignoresSafeArea())
        .refreshable { deviceMonitor.refresh() }
        .sheet(item: $activeGuide) { guide in
            SettingsGuideSheet(guide: guide)
        }
    }
}

private struct StorageCategoryRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(HandlerPalette.accent)
                .frame(width: 40, height: 40)
                .background(HandlerPalette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}
