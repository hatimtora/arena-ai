import SwiftUI
import UIKit

enum HandlerPalette {
    static let accent = Color(red: 0.29, green: 0.38, blue: 0.96)
    static let accentLight = Color(red: 0.48, green: 0.59, blue: 1.00)
    static let mint = Color(red: 0.31, green: 0.84, blue: 0.71)
    static let amber = Color(red: 0.95, green: 0.68, blue: 0.28)
    static let violet = Color(red: 0.66, green: 0.48, blue: 0.98)
    static let pageBackground = Color(uiColor: .systemGroupedBackground)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    static let secondaryText = Color.secondary

    static let heroGradient = LinearGradient(
        colors: [Color(red: 0.17, green: 0.22, blue: 0.55), Color(red: 0.30, green: 0.30, blue: 0.75), Color(red: 0.35, green: 0.48, blue: 0.91)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private struct HandlerCardModifier: ViewModifier {
    var padding: CGFloat = 18
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(HandlerPalette.cardBackground)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.primary.opacity(0.045), lineWidth: 1)
            }
    }
}

extension View {
    func handlerCard(padding: CGFloat = 18, cornerRadius: CGFloat = 24) -> some View {
        modifier(HandlerCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

enum DataSource: Equatable {
    case device
    case general
}

struct SourceBadge: View {
    let source: DataSource

    private var title: String {
        source == .device ? "ON THIS DEVICE" : "GENERAL GUIDANCE"
    }

    private var tint: Color {
        source == .device ? HandlerPalette.accent : Color.secondary
    }

    var body: some View {
        Text(title)
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .tracking(0.65)
            .foregroundStyle(tint)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(tint.opacity(0.11), in: Capsule())
            .accessibilityLabel(source == .device ? "Based on information from this iPhone" : "General guidance")
    }
}

struct SectionHeading: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(.primary)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct HandlerMark: View {
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(HandlerPalette.heroGradient)
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: size * 0.43, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct BatteryRing: View {
    let level: Int?
    var size: CGFloat = 116

    private var fraction: CGFloat {
        guard let level else { return 0 }
        return CGFloat(min(max(level, 0), 100)) / 100
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.18), lineWidth: 10)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(
                    AngularGradient(
                        colors: [HandlerPalette.mint, Color.white, HandlerPalette.accentLight],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            VStack(spacing: 1) {
                Text(level.map { "\($0)%" } ?? "—")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
                Text("CHARGE")
                    .font(.caption2.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.76))
            }
            .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Current battery charge")
        .accessibilityValue(level.map { "\($0) percent" } ?? "Unavailable")
    }
}

struct StorageMeter: View {
    let storage: StorageSnapshot?

    var body: some View {
        if let storage {
            VStack(alignment: .leading, spacing: 12) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.primary.opacity(0.08))
                        Capsule()
                            .fill(LinearGradient(colors: [HandlerPalette.accent, HandlerPalette.violet], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geometry.size.width * CGFloat(storage.usedFraction))
                    }
                }
                .frame(height: 10)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Estimated storage used")
                .accessibilityValue("\(storage.usedLabel) used of \(storage.totalLabel), \(storage.availableLabel) available")

                HStack(alignment: .top, spacing: 14) {
                    StorageLegend(label: "Used · estimate", value: storage.usedLabel, color: HandlerPalette.accent)
                    Spacer(minLength: 6)
                    StorageLegend(label: "Available", value: storage.availableLabel, color: HandlerPalette.mint)
                }
            }
        } else {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(HandlerPalette.accent)
                Text("Storage data isn't available right now. Check Settings › General › iPhone Storage for Apple's full view.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }
}

private struct StorageLegend: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(color).frame(width: 8, height: 8).padding(.top, 5)
            VStack(alignment: .leading, spacing: 3) {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct GuideActionRow: View {
    let guide: SettingsGuide
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: guide.iconName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(HandlerPalette.accent)
                    .frame(width: 42, height: 42)
                    .background(HandlerPalette.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(guide.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(guide.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minHeight: 54)
        .accessibilityHint("Shows the steps to find this page in iOS Settings.")
    }
}

struct AdviceCard: View {
    let icon: String
    let title: String
    let detail: String
    let source: DataSource

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(HandlerPalette.accent)
                    .frame(width: 42, height: 42)
                    .background(HandlerPalette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            SourceBadge(source: source)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .handlerCard()
    }
}

struct SettingsGuideSheet: View {
    let guide: SettingsGuide
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Image(systemName: guide.iconName)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(HandlerPalette.accent)
                            .frame(width: 54, height: 54)
                            .background(HandlerPalette.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(guide.title).font(.title3.weight(.bold))
                            Text("A guided path in Apple's Settings app")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("SETTINGS PATH")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(HandlerPalette.accent)
                        Text(guide.route)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .handlerCard(padding: 16, cornerRadius: 20)

                    VStack(alignment: .leading, spacing: 13) {
                        Text("Steps")
                            .font(.headline)
                        ForEach(guide.steps.indices, id: \.self) { index in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(HandlerPalette.accent)
                                    .frame(width: 25, height: 25)
                                    .background(HandlerPalette.accent.opacity(0.11), in: Circle())
                                Text(guide.steps[index])
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    Label {
                        Text(guide.note)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "info.circle.fill")
                            .foregroundStyle(HandlerPalette.accent)
                    }
                    .padding(15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(HandlerPalette.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Text("For your safety, iOS does not offer a public link that jumps directly to these system pages. Follow the path above; you stay in control of every setting.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(HandlerPalette.pageBackground.ignoresSafeArea())
            .navigationTitle("Settings guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
