import DeskCore
import SwiftUI

@MainActor
struct DeskRootView: View {
    @EnvironmentObject private var model: DeskAppModel
    @AppStorage(DeskPreferenceKey.showLocalBadge) private var showLocalBadge = true
    @AppStorage(DeskPreferenceKey.motionEnabled) private var motionEnabled = true
    @State private var selection: DeskDestination
    @State private var isAddingCommitment = false
    @State private var hoveredDestination: DeskDestination?
    @State private var isSettingsHovered = false

    init() {
        let rawValue = UserDefaults.standard.string(forKey: DeskPreferenceKey.startDestination)
        _selection = State(initialValue: DeskDestination(rawValue: rawValue ?? "") ?? .today)
    }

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
        .sheet(isPresented: $isAddingCommitment) {
            CommitmentEditorView()
                .environmentObject(model)
        }
    }

    #if os(macOS)
    private var macLayout: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 224)

            Rectangle()
                .fill(DeskPalette.rule)
                .frame(width: 1)
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                detailHeader
                destinationView(selection)
                    .id(selection)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .tint(DeskPalette.forest)
        .foregroundStyle(DeskPalette.ink)
        .background(DeskPalette.paper)
        .frame(minWidth: 900, minHeight: 640)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Desk")
                .font(.system(size: 32, weight: .regular, design: .serif))
                .foregroundStyle(DeskPalette.ink)
                .padding(.horizontal, 22)
                .padding(.top, 54)
                .padding(.bottom, 28)

            VStack(spacing: 5) {
                ForEach(DeskDestination.allCases) { destination in
                    sidebarButton(destination)
                }
            }
            .padding(.horizontal, 12)

            Spacer(minLength: 24)

            SettingsLink {
                HStack(spacing: 12) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 14, weight: .medium))
                        .frame(width: 20)
                    Text("Settings")
                        .font(.system(size: 15, weight: .medium))
                    Spacer()
                    Text("⌘,")
                        .font(.caption)
                        .foregroundStyle(DeskPalette.muted)
                }
                .foregroundStyle(DeskPalette.muted)
                .padding(.horizontal, 11)
                .frame(height: 40)
                .background(
                    isSettingsHovered ? DeskPalette.elevated : Color.clear,
                    in: RoundedRectangle(cornerRadius: 7)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { isHovering in
                withAnimation(motionEnabled ? .easeOut(duration: 0.16) : nil) {
                    isSettingsHovered = isHovering
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)

            foundationStatus
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
        .background(DeskPalette.sheet)
    }

    private func sidebarButton(_ destination: DeskDestination) -> some View {
        Button {
            withAnimation(motionEnabled ? .snappy(duration: 0.32) : nil) {
                selection = destination
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: destination.symbol)
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 20)

                Text(destination.title)
                    .font(.system(size: 15, weight: .medium))

                Spacer(minLength: 0)
            }
            .foregroundStyle(selection == destination ? DeskPalette.ink : DeskPalette.muted)
            .padding(.horizontal, 11)
            .frame(height: 40)
            .background(
                selection == destination
                    ? DeskPalette.forestWash
                    : (hoveredDestination == destination ? DeskPalette.elevated : Color.clear),
                in: RoundedRectangle(cornerRadius: 7)
            )
            .overlay(alignment: .leading) {
                if selection == destination {
                    Capsule()
                        .fill(DeskPalette.forest)
                        .frame(width: 3, height: 20)
                        .offset(x: -1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering in
            withAnimation(motionEnabled ? .easeOut(duration: 0.16) : nil) {
                hoveredDestination = isHovering ? destination : nil
            }
        }
        .accessibilityLabel(destination.title)
    }

    private var detailHeader: some View {
        HStack(spacing: 16) {
            Text(selection.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DeskPalette.muted)

            Spacer()

            if showLocalBadge {
                Text("LOCAL DESK")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(DeskPalette.muted)
                    .transition(.opacity)
            }

            Button {
                isAddingCommitment = true
            } label: {
                Image(systemName: "plus")
                    .accessibilityLabel("Add commitment")
            }
            .buttonStyle(DeskIconButtonStyle())
            .keyboardShortcut("n", modifiers: .command)
            .disabled(model.phase != .ready)
            .help("Add a manual commitment")
        }
        .padding(.leading, 24)
        .padding(.trailing, 18)
        .padding(.top, 18)
        .frame(height: 63, alignment: .bottom)
        .padding(.bottom, 10)
        .background(DeskPalette.paper)
        .overlay(alignment: .bottom) { DeskRule() }
    }
    #endif

    #if os(iOS)
    private var phoneLayout: some View {
        TabView(selection: $selection) {
            ForEach(DeskDestination.allCases) { destination in
                NavigationStack {
                    destinationView(destination)
                }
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
