import DeskCore
import SwiftUI

@MainActor
struct DeskRootView: View {
    @State private var selection: DeskDestination = .today

    var body: some View {
        #if os(macOS)
        macLayout
        #else
        phoneLayout
        #endif
    }

    #if os(macOS)
    private var macLayout: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                Text("Desk")
                    .font(.system(size: 31, weight: .regular, design: .serif))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.top, 24)
                    .padding(.bottom, 18)

                List(DeskDestination.allCases, selection: $selection) { destination in
                    Label(destination.title, systemImage: destination.symbol)
                        .tag(destination)
                        .accessibilityLabel(destination.title)
                }
                .listStyle(.sidebar)
                .scrollContentBackground(.hidden)

                foundationStatus
                    .padding(18)
            }
            .background(DeskPalette.paper)
            .navigationSplitViewColumnWidth(min: 180, ideal: 215, max: 260)
        } detail: {
            destinationView(selection)
        }
        .tint(DeskPalette.forest)
        .frame(minWidth: 860, minHeight: 620)
    }
    #endif

    #if os(iOS)
    private var phoneLayout: some View {
        TabView(selection: $selection) {
            ForEach(DeskDestination.allCases) { destination in
                destinationView(destination)
                    .tabItem {
                        Label(destination.title, systemImage: destination.symbol)
                    }
                    .tag(destination)
            }
        }
        .tint(DeskPalette.forest)
    }
    #endif

    @ViewBuilder
    private func destinationView(_ destination: DeskDestination) -> some View {
        switch destination {
        case .today:
            TodayView()
        case .capture:
            CaptureView()
        case .library:
            LibraryView()
        }
    }

    #if os(macOS)
    private var foundationStatus: some View {
        let capabilities = PrivacyCapabilities.failClosed

        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle()
                .fill(DeskPalette.ochre)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(capabilities.syncScope == .localOnly ? "Local foundation" : "Private iCloud")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DeskPalette.ink)
                Text("Sync not configured")
                    .font(.caption2)
                    .foregroundStyle(DeskPalette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
    #endif
}
