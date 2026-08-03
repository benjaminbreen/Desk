import Foundation
import SwiftUI

#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

enum DeskPreferenceKey {
    static let appearance = "desk.appearance"
    static let darkTheme = "desk.darkTheme"
    static let textScale = "desk.textScale"
    static let startDestination = "desk.startDestination"
    static let todayLimit = "desk.todayLimit"
    static let showLocalBadge = "desk.showLocalBadge"
    static let motionEnabled = "desk.motionEnabled"
}

enum DeskAppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum DeskDarkTheme: String, CaseIterable, Identifiable {
    case forest
    case graphite
    case midnight

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var summary: String {
        switch self {
        case .forest: "Warm charcoal and quiet green"
        case .graphite: "Neutral ink with a brass accent"
        case .midnight: "Deep blue-black and cool slate"
        }
    }
}

enum DeskTextScale: String, CaseIterable, Identifiable {
    case comfortable
    case large
    case generous

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .comfortable: .large
        case .large: .xLarge
        case .generous: .xxLarge
        }
    }
}

enum DeskPalette {
    static var paper: Color {
        adaptive(light: 0xEEE9DF, dark: dark(forest: 0x1C1F1B, graphite: 0x1B1B1D, midnight: 0x111925))
    }
    static var sheet: Color {
        adaptive(light: 0xFAF8F2, dark: dark(forest: 0x252923, graphite: 0x242427, midnight: 0x182332))
    }
    static var elevated: Color {
        adaptive(light: 0xF5F1E8, dark: dark(forest: 0x2B3029, graphite: 0x2D2D31, midnight: 0x202D3D))
    }
    static var ink: Color {
        adaptive(light: 0x262822, dark: dark(forest: 0xF0ECE2, graphite: 0xF3F0E9, midnight: 0xEEF3F7))
    }
    static var muted: Color {
        adaptive(light: 0x74756B, dark: dark(forest: 0xAAA99F, graphite: 0xAAA9A5, midnight: 0xA6B0BB))
    }
    static var rule: Color {
        adaptive(light: 0xD2CCC0, dark: dark(forest: 0x484C43, graphite: 0x4A4A4F, midnight: 0x38485A))
    }
    static var forest: Color {
        adaptive(light: 0x244F3C, dark: dark(forest: 0x83B398, graphite: 0xD0A86B, midnight: 0x81ADD5))
    }
    static var forestWash: Color {
        adaptive(light: 0xDCE5DC, dark: dark(forest: 0x2E3D34, graphite: 0x3B342B, midnight: 0x22364A))
    }
    static var onForest: Color {
        adaptive(light: 0xFFFFFF, dark: dark(forest: 0x172019, graphite: 0x211B14, midnight: 0x101A24))
    }
    static var ochre: Color {
        adaptive(light: 0xA9782C, dark: dark(forest: 0xD3A45C, graphite: 0xD0A86B, midnight: 0xD4A15C))
    }

    static func themePreview(_ theme: DeskDarkTheme) -> (paper: Color, surface: Color, accent: Color) {
        switch theme {
        case .forest:
            (rgb(0x1C1F1B), rgb(0x2E3D34), rgb(0x83B398))
        case .graphite:
            (rgb(0x1B1B1D), rgb(0x3B342B), rgb(0xD0A86B))
        case .midnight:
            (rgb(0x111925), rgb(0x22364A), rgb(0x81ADD5))
        }
    }

    private static func dark(forest: UInt32, graphite: UInt32, midnight: UInt32) -> UInt32 {
        switch DeskDarkTheme(
            rawValue: UserDefaults.standard.string(forKey: DeskPreferenceKey.darkTheme) ?? "forest"
        ) ?? .forest {
        case .forest: forest
        case .graphite: graphite
        case .midnight: midnight
        }
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        #if os(macOS)
        Color(nsColor: NSColor(name: nil) { appearance in
            let match = appearance.bestMatch(from: [.darkAqua, .aqua])
            return nsColor(match == .darkAqua ? dark : light)
        })
        #elseif os(iOS)
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
        #else
        rgb(light)
        #endif
    }

    #if os(macOS)
    private static func nsColor(_ value: UInt32) -> NSColor {
        NSColor(
            red: CGFloat((value >> 16) & 0xFF) / 255,
            green: CGFloat((value >> 8) & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255,
            alpha: 1
        )
    }
    #elseif os(iOS)
    private static func uiColor(_ value: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((value >> 16) & 0xFF) / 255,
            green: CGFloat((value >> 8) & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255,
            alpha: 1
        )
    }
    #endif

    private static func rgb(_ value: UInt32) -> Color {
        Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

extension View {
    func deskSurface() -> some View {
        foregroundStyle(DeskPalette.ink)
            .background(DeskPalette.paper.ignoresSafeArea())
    }
}

struct DeskRule: View {
    var strong = false

    var body: some View {
        Rectangle()
            .fill(strong ? DeskPalette.ink : DeskPalette.rule)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

struct DeskPageHeader: View {
    let title: String
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.system(.largeTitle, design: .serif))
                .fontWeight(.regular)
                .accessibilityAddTraits(.isHeader)

            Text(summary)
                .font(.body)
                .foregroundStyle(DeskPalette.muted)
                .fixedSize(horizontal: false, vertical: true)

            DeskRule(strong: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DeskSectionHeader: View {
    let index: String
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 10) {
            DeskRule(strong: true)

            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(index)
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .frame(width: 36, alignment: .leading)

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 12)

                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(DeskPalette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DeskEmptyRow: View {
    let title: String
    let explanation: String

    var body: some View {
        HStack(alignment: .top, spacing: 22) {
            Image(systemName: "circle.dashed")
                .font(.title3)
                .foregroundStyle(DeskPalette.forest)
                .frame(width: 36, alignment: .leading)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 7) {
                Text(title)
                    .font(.system(.title3, design: .serif))
                Text(explanation)
                    .font(.body)
                    .foregroundStyle(DeskPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            DeskRule()
        }
        .accessibilityElement(children: .combine)
    }
}

struct DeskPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(DeskPalette.onForest)
            .padding(.horizontal, 17)
            .padding(.vertical, 10)
            .background(
                DeskPalette.forest.opacity(configuration.isPressed ? 0.78 : 1),
                in: RoundedRectangle(cornerRadius: 5)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct DeskIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(DeskPalette.ink.opacity(configuration.isPressed ? 0.55 : 1))
            .frame(width: 34, height: 34)
            .background(DeskPalette.elevated, in: Circle())
            .overlay { Circle().stroke(DeskPalette.rule, lineWidth: 1) }
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
            .contentShape(Circle())
    }
}

struct DeskSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.medium))
            .foregroundStyle(DeskPalette.ink.opacity(configuration.isPressed ? 0.55 : 1))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                DeskPalette.sheet.opacity(configuration.isPressed ? 0.35 : 0.65),
                in: RoundedRectangle(cornerRadius: 5)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(DeskPalette.rule, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}
