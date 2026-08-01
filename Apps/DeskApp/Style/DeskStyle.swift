import SwiftUI

enum DeskPalette {
    static let paper = Color(red: 0.933, green: 0.914, blue: 0.875)
    static let sheet = Color(red: 0.980, green: 0.973, blue: 0.949)
    static let ink = Color(red: 0.149, green: 0.157, blue: 0.133)
    static let muted = Color(red: 0.455, green: 0.459, blue: 0.420)
    static let rule = Color(red: 0.824, green: 0.800, blue: 0.753)
    static let forest = Color(red: 0.141, green: 0.310, blue: 0.235)
    static let ochre = Color(red: 0.725, green: 0.545, blue: 0.243)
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
                    .font(.caption.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 12)

                Text(detail)
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
            }
        }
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
                    .font(.subheadline)
                    .foregroundStyle(DeskPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 18)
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
            .foregroundStyle(DeskPalette.sheet)
            .padding(.horizontal, 17)
            .padding(.vertical, 10)
            .background(
                DeskPalette.forest.opacity(configuration.isPressed ? 0.78 : 1),
                in: RoundedRectangle(cornerRadius: 5)
            )
            .contentShape(Rectangle())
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
            .contentShape(Rectangle())
    }
}
