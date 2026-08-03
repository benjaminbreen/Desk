import SwiftUI

@main
struct DeskApp: App {
    @StateObject private var model = DeskAppModel()
    @AppStorage(DeskPreferenceKey.appearance) private var appearance = DeskAppearanceMode.system.rawValue
    @AppStorage(DeskPreferenceKey.darkTheme) private var darkTheme = DeskDarkTheme.forest.rawValue
    @AppStorage(DeskPreferenceKey.textScale) private var textScale = DeskTextScale.comfortable.rawValue

    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            DeskRootView()
                .environmentObject(model)
                .preferredColorScheme(appearanceMode.colorScheme)
                .dynamicTypeSize(interfaceTextSize.dynamicTypeSize)
                .id(styleIdentity)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1240, height: 800)

        Settings {
            DeskSettingsView()
                .environmentObject(model)
                .preferredColorScheme(appearanceMode.colorScheme)
                .dynamicTypeSize(interfaceTextSize.dynamicTypeSize)
                .id(styleIdentity)
        }
        #else
        WindowGroup {
            DeskRootView()
                .environmentObject(model)
                .preferredColorScheme(appearanceMode.colorScheme)
                .dynamicTypeSize(interfaceTextSize.dynamicTypeSize)
                .id(styleIdentity)
        }
        #endif
    }

    private var appearanceMode: DeskAppearanceMode {
        DeskAppearanceMode(rawValue: appearance) ?? .system
    }

    private var interfaceTextSize: DeskTextScale {
        DeskTextScale(rawValue: textScale) ?? .comfortable
    }

    private var styleIdentity: String {
        "\(appearance)-\(darkTheme)-\(textScale)"
    }
}
