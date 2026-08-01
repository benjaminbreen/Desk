import DeskCore
import SwiftUI

@MainActor
struct DeskRootView: View {
    @EnvironmentObject private var model: DeskAppModel
    @State private var selection: DeskDestination = .today

    var body: some View {
        Group {
            #if os(macOS)
            macLayout
            #else
            phoneLayout
            #endif
        }
        .task { await model.startIfNeeded() }
        .alert(item: $model.alertMessage) { message in
            Alert(
                title: Text(message.title),
                message: Text(message.message),
                dismissButton: .default(Text("OK"))
            )
        }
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
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(statusTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DeskPalette.ink)
                Text(statusDetail)
                    .font(.caption2)
                    .foregroundStyle(DeskPalette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var statusColor: Color {
        switch model.phase {
        case .ready: DeskPalette.forest
        case .starting, .failed: DeskPalette.ochre
        }
    }

    private var statusTitle: String {
        switch model.phase {
        case .starting: "Opening local desk"
        case .ready: "Local data current"
        case .failed: "Local store unavailable"
        }
    }

    private var statusDetail: String {
        switch model.phase {
        case .starting: "Loading…"
        case .ready: "Cloud sync is off"
        case .failed: "Nothing was changed"
        }
    }
    #endif
}
