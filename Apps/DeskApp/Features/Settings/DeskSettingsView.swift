#if os(macOS)
import AppKit
import SwiftUI

struct DeskSettingsView: View {
    var body: some View {
        TabView {
            GeneralSettingsPane()
                .tabItem { Label("General", systemImage: "slider.horizontal.3") }

            AppearanceSettingsPane()
                .tabItem { Label("Appearance", systemImage: "paintpalette") }

            PrivacySettingsPane()
                .tabItem { Label("Privacy", systemImage: "hand.raised") }

            AboutSettingsPane()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 640, height: 450)
        .foregroundStyle(DeskPalette.ink)
        .background(DeskPalette.paper)
        .tint(DeskPalette.forest)
    }
}

private struct GeneralSettingsPane: View {
    @EnvironmentObject private var model: DeskAppModel
    @AppStorage(DeskPreferenceKey.startDestination) private var startDestination = DeskDestination.today.rawValue
    @AppStorage(DeskPreferenceKey.todayLimit) private var todayLimit = 3
    @AppStorage(DeskPreferenceKey.showLocalBadge) private var showLocalBadge = true
    @AppStorage(DeskPreferenceKey.motionEnabled) private var motionEnabled = true

    var body: some View {
        SettingsPage(
            title: "General",
            summary: "Choose how your local desk behaves when you return to it."
        ) {
            SettingsGroup(title: "ON OPEN") {
                SettingsRow(title: "Start at", detail: "The first view shown in a new window.") {
                    Picker("Start at", selection: $startDestination) {
                        ForEach(DeskDestination.allCases) { destination in
                            Text(destination.title).tag(destination.rawValue)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 150)
                }

                SettingsDivider()

                SettingsRow(title: "Today capacity", detail: "Keep the daily list deliberately finite.") {
                    Stepper(value: $todayLimit, in: 1...5) {
                        Text("\(todayLimit)")
                            .monospacedDigit()
                            .frame(width: 22)
                    }
                    .frame(width: 104)
                    .onChange(of: todayLimit) { _, newValue in
                        model.applyTodayLimit(newValue)
                    }
                }
            }

            SettingsGroup(title: "INTERFACE") {
                SettingsToggleRow(
                    title: "Show local status",
                    detail: "Keep the local-only reminder in the top bar.",
                    isOn: $showLocalBadge
                )

                SettingsDivider()

                SettingsToggleRow(
                    title: "Interface motion",
                    detail: "Animate navigation, selection, and state changes.",
                    isOn: $motionEnabled
                )
            }
        }
    }
}

private struct AppearanceSettingsPane: View {
    @AppStorage(DeskPreferenceKey.appearance) private var appearance = DeskAppearanceMode.system.rawValue
    @AppStorage(DeskPreferenceKey.darkTheme) private var darkTheme = DeskDarkTheme.forest.rawValue
    @AppStorage(DeskPreferenceKey.textScale) private var textScale = DeskTextScale.comfortable.rawValue

    var body: some View {
        SettingsPage(
            title: "Appearance",
            summary: "Paper in daylight; a focused, low-glare desk after dark."
        ) {
            SettingsGroup(title: "COLOR SCHEME") {
                Picker("Color scheme", selection: $appearance) {
                    ForEach(DeskAppearanceMode.allCases) { mode in
                        Text(mode.title).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            SettingsGroup(title: "DARK PALETTE") {
                HStack(spacing: 10) {
                    ForEach(DeskDarkTheme.allCases) { theme in
                        DarkThemeChoice(
                            theme: theme,
                            isSelected: darkTheme == theme.rawValue,
                            select: { darkTheme = theme.rawValue }
                        )
                    }
                }
            }

            SettingsGroup(title: "READING SIZE") {
                SettingsRow(title: "Interface text", detail: "Serif display type keeps its editorial scale.") {
                    Picker("Interface text", selection: $textScale) {
                        ForEach(DeskTextScale.allCases) { scale in
                            Text(scale.title).tag(scale.rawValue)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 150)
                }
            }
        }
    }
}

private struct PrivacySettingsPane: View {
    var body: some View {
        SettingsPage(
            title: "Privacy",
            summary: "Desk is useful before it asks for access to anything else."
        ) {
            SettingsGroup(title: "STORAGE") {
                PrivacyStatusRow(
                    symbol: "internaldrive",
                    title: "Commitments",
                    detail: "Stored in Application Support on this Mac",
                    status: "Local"
                )
                SettingsDivider()
                PrivacyStatusRow(
                    symbol: "icloud.slash",
                    title: "Cloud synchronization",
                    detail: "No account or CloudKit container is connected",
                    status: "Off"
                )
                SettingsDivider()
                PrivacyStatusRow(
                    symbol: "rectangle.and.hand.point.up.left",
                    title: "External access",
                    detail: "Calendar, Photos, files, and microphone",
                    status: "None"
                )
            }

            Button {
                NSWorkspace.shared.open(localDataURL)
            } label: {
                Label("Show Local Data Folder", systemImage: "folder")
            }
            .buttonStyle(DeskSecondaryButtonStyle())
        }
    }

    private var localDataURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Desk", isDirectory: true)
    }
}

private struct AboutSettingsPane: View {
    var body: some View {
        SettingsPage(
            title: "Desk",
            summary: "A private place for the few things that genuinely deserve attention."
        ) {
            VStack(alignment: .leading, spacing: 22) {
                Text("DESIGNED TO END")
                    .font(.caption.weight(.semibold))
                    .tracking(1.1)
                    .foregroundStyle(DeskPalette.forest)

                Text("Desk favors a finite list, explicit provenance, and quiet defaults. It will not invent work to keep itself busy.")
                    .font(.system(.title3, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)

                DeskRule()

                HStack {
                    Text("Version 0.1.0")
                    Spacer()
                    Text("Local foundation build")
                }
                .font(.subheadline)
                .foregroundStyle(DeskPalette.muted)
            }
            .padding(22)
            .background(DeskPalette.elevated, in: RoundedRectangle(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).stroke(DeskPalette.rule, lineWidth: 1) }
        }
    }
}

private struct SettingsPage<Content: View>: View {
    let title: String
    let summary: String
    @ViewBuilder let content: Content

    init(title: String, summary: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.summary = summary
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 30, weight: .regular, design: .serif))
                    Text(summary)
                        .font(.body)
                        .foregroundStyle(DeskPalette.muted)
                }
                content
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(DeskPalette.paper)
    }
}

private struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(DeskPalette.muted)
            VStack(spacing: 0) { content }
                .padding(16)
                .background(DeskPalette.elevated, in: RoundedRectangle(cornerRadius: 12))
                .overlay { RoundedRectangle(cornerRadius: 12).stroke(DeskPalette.rule, lineWidth: 1) }
        }
    }
}

private struct SettingsRow<Trailing: View>: View {
    let title: String
    let detail: String
    @ViewBuilder let trailing: Trailing

    init(title: String, detail: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.body.weight(.medium))
                Text(detail).font(.subheadline).foregroundStyle(DeskPalette.muted)
            }
            Spacer(minLength: 16)
            trailing
        }
        .padding(.vertical, 3)
    }
}

private struct SettingsToggleRow: View {
    let title: String
    let detail: String
    @Binding var isOn: Bool

    var body: some View {
        SettingsRow(title: title, detail: detail) {
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
    }
}

private struct SettingsDivider: View {
    var body: some View { DeskRule().padding(.vertical, 13) }
}

private struct DarkThemeChoice: View {
    let theme: DeskDarkTheme
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        let colors = DeskPalette.themePreview(theme)
        Button(action: select) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    paletteSwatch(colors.paper)
                    paletteSwatch(colors.surface)
                    paletteSwatch(colors.accent)
                }
                .frame(height: 18)

                Text(theme.title)
                    .font(.body.weight(.semibold))
                Text(theme.summary)
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(DeskPalette.ink)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 98, alignment: .leading)
            .background(isSelected ? DeskPalette.forestWash : Color.clear, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? DeskPalette.forest : DeskPalette.rule, lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
    }

    private func paletteSwatch(_ color: Color) -> some View {
        Circle()
            .fill(color)
            .overlay { Circle().stroke(Color.white.opacity(0.18), lineWidth: 1) }
    }
}

private struct PrivacyStatusRow: View {
    let symbol: String
    let title: String
    let detail: String
    let status: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .foregroundStyle(DeskPalette.forest)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.body.weight(.medium))
                Text(detail).font(.subheadline).foregroundStyle(DeskPalette.muted)
            }
            Spacer()
            Text(status.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.6)
                .foregroundStyle(DeskPalette.forest)
        }
    }
}
#endif
