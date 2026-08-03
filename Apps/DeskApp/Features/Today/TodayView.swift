import DeskCore
import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var model: DeskAppModel
    @State private var isAddingCommitment = false
    @State private var editingCommitment: Commitment?

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                Group {
                    if geometry.size.width >= 920 {
                        HStack(alignment: .top, spacing: 52) {
                            DeskDateBlock(commitmentCount: model.activeCommitments.count)
                                .frame(width: 204)
                            phaseContent
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 34) {
                            DeskDateBlock(
                                compact: true,
                                commitmentCount: model.activeCommitments.count
                            )
                            phaseContent
                        }
                    }
                }
                .frame(maxWidth: 1120, alignment: .leading)
                .padding(.horizontal, geometry.size.width >= 920 ? 48 : 24)
                .padding(.top, geometry.size.width >= 920 ? 52 : 30)
                .padding(.bottom, 64)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .deskSurface()
        .navigationTitle("Today")
        #if os(iOS)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isAddingCommitment = true
                } label: {
                    Label("Add commitment", systemImage: "plus")
                }
                .disabled(model.phase != .ready)
                .help("Add a manual commitment")
            }
        }
        #endif
        .sheet(isPresented: $isAddingCommitment) {
            CommitmentEditorView()
                .environmentObject(model)
        }
        .sheet(item: $editingCommitment) { commitment in
            CommitmentEditorView(commitment: commitment)
                .environmentObject(model)
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch model.phase {
        case .starting:
            VStack(alignment: .leading, spacing: 18) {
                ProgressView()
                    .controlSize(.small)
                Text("Opening your local desk…")
                    .font(.system(.title, design: .serif))
                Text("Desk is loading records stored on this Mac.")
                    .foregroundStyle(DeskPalette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 24)

        case let .failed(message):
            VStack(alignment: .leading, spacing: 18) {
                Text("The local desk couldn’t open.")
                    .font(.system(.largeTitle, design: .serif))
                Text(message)
                    .foregroundStyle(DeskPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Try again") {
                    Task { await model.retry() }
                }
                .buttonStyle(DeskPrimaryButtonStyle())
            }
            .frame(maxWidth: 560, alignment: .leading)

        case .ready:
            TodayContent(
                model: model,
                addCommitment: { isAddingCommitment = true },
                editCommitment: { editingCommitment = $0 }
            )
        }
    }
}

private struct DeskDateBlock: View {
    var compact = false
    let commitmentCount: Int
    @ScaledMetric(relativeTo: .largeTitle) private var daySize = 116

    private let date = Date.now

    var body: some View {
        if compact {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .lastTextBaseline) {
                    Text(date.formatted(.dateTime.weekday(.wide)))
                        .font(.system(.title, design: .serif))
                    Spacer()
                    Text(date.formatted(.dateTime.day()))
                        .font(.system(size: 64, weight: .regular, design: .serif))
                        .minimumScaleFactor(0.8)
                }
                dateFooter
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Text(date.formatted(.dateTime.weekday(.wide)))
                    .font(.system(size: 39, weight: .regular, design: .serif))
                    .minimumScaleFactor(0.7)

                Text(date.formatted(.dateTime.day()))
                    .font(.system(size: daySize, weight: .regular, design: .serif))
                    .tracking(-8)
                    .padding(.top, 18)
                    .padding(.bottom, 12)

                dateFooter

                Text(sidebarSummary)
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .lineSpacing(4)
                    .padding(.top, 38)
            }
        }
    }

    private var sidebarSummary: String {
        let count = commitmentCount == 1 ? "1 open commitment" : "\(commitmentCount) open commitments"
        return "Local Mac · \(count)\nCloud synchronization off"
    }

    private var dateFooter: some View {
        HStack {
            Text(date.formatted(.dateTime.month(.wide)))
            Spacer()
            Text(date.formatted(.dateTime.year()))
        }
        .font(.subheadline)
        .padding(.top, 9)
        .overlay(alignment: .top) {
            DeskRule(strong: true)
        }
    }
}

private struct TodayContent: View {
    @ObservedObject var model: DeskAppModel
    let addCommitment: () -> Void
    let editCommitment: (Commitment) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            opening
                .font(.system(size: 36, weight: .regular, design: .serif))
                .fontWeight(.regular)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 42)
                .accessibilityAddTraits(.isHeader)

            DeskSectionHeader(index: "", title: "Schedule", detail: "Not connected")
            HStack(spacing: 14) {
                Image(systemName: "calendar")
                    .foregroundStyle(DeskPalette.muted)
                Text("Calendar access is off. Desk is showing only what you entered manually.")
                    .font(.body)
                    .foregroundStyle(DeskPalette.muted)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { DeskRule() }

            Color.clear.frame(height: 34)

            DeskSectionHeader(
                index: "I",
                title: "Must do",
                detail: mustDoDetail
            )

            if model.todayCommitments.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    DeskEmptyRow(
                        title: "No manual commitments yet",
                        explanation: "Add only what deserves a place on your desk. Nothing else will be inferred."
                    )

                    HStack {
                        Text("Begin with one clear obligation.")
                            .font(.subheadline)
                            .foregroundStyle(DeskPalette.muted)
                        Spacer()
                        Button("Add the first commitment") { addCommitment() }
                            .buttonStyle(DeskPrimaryButtonStyle())
                    }
                    .padding(.top, 18)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(model.todayCommitments) { commitment in
                    TodayCommitmentRow(
                        commitment: commitment,
                        isBusy: model.busyCommitmentIDs.contains(commitment.id),
                        complete: {
                            Task { await model.markCompleted(commitment) }
                        },
                        reopen: {
                            Task { await model.reopen(commitment) }
                        },
                        edit: { editCommitment(commitment) }
                    )
                }
            }

            Text(freshnessText)
                .font(.caption)
                .foregroundStyle(DeskPalette.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 52)
                .padding(.bottom, 10)
                .accessibilityLabel(freshnessText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(
            motionEnabled ? .snappy(duration: 0.34) : nil,
            value: model.todayCommitments.map(\.revision)
        )
    }

    @AppStorage(DeskPreferenceKey.motionEnabled) private var motionEnabled = true

    private var opening: Text {
        if model.todayCommitments.isEmpty {
            return Text("A quiet desk.\u{00A0}") +
                Text("Add one thing worth remembering.")
                .foregroundColor(DeskPalette.forest)
        }

        let openCount = model.todayCommitments.filter { $0.status.isActive }.count
        if openCount == 0 {
            return Text("Today’s selected work is complete. ") +
                Text("Nothing else will take its place.")
                .foregroundColor(DeskPalette.forest)
        }

        let phrase = openCount == 1 ? "One thing deserves attention. " : "\(openCount) things deserve attention. "
        return Text(phrase) +
            Text("The list ends here.")
            .foregroundColor(DeskPalette.forest)
    }

    private var mustDoDetail: String {
        let visible = model.todayCommitments.filter { $0.status.isActive }.count
        let remaining = max(0, model.activeCommitments.count - visible)
        if remaining > 0 {
            return "\(visible) selected · \(remaining) in Library"
        }
        return "\(visible) selected"
    }

    private var freshnessText: String {
        if let saved = model.lastSavedAt {
            return "Saved locally at \(saved.formatted(date: .omitted, time: .shortened)) · Cloud sync off · external sources unavailable"
        }
        return "Local records current · Cloud sync off · external sources unavailable"
    }
}

private struct TodayCommitmentRow: View {
    let commitment: Commitment
    let isBusy: Bool
    let complete: () -> Void
    let reopen: () -> Void
    let edit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 18) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(commitment.title)
                        .font(.system(.title2, design: .serif))
                        .strikethrough(commitment.status == .completed)
                        .foregroundStyle(
                            commitment.status == .completed ? DeskPalette.muted : DeskPalette.ink
                        )

                    Text(dueText)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(dueColor)
                }

                Spacer(minLength: 18)

                if isBusy {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            if let detail = commitment.detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(DeskPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let nextAction = commitment.nextAction,
               commitment.status != .completed {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundStyle(DeskPalette.forest)
                    Text(nextAction)
                        .font(.subheadline.weight(.medium))
                }
            }

            HStack(spacing: 18) {
                if commitment.status == .completed {
                    Button("Reopen", action: reopen)
                } else {
                    Button("Done", action: complete)
                        .foregroundStyle(DeskPalette.forest)
                        .fontWeight(.semibold)
                }
                Button("Edit", action: edit)
                Text("Manual origin")
                    .foregroundStyle(DeskPalette.muted)
            }
            .buttonStyle(.plain)
            .font(.caption)
            .disabled(isBusy)
        }
        .padding(.vertical, 22)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { DeskRule() }
        .contextMenu {
            Button("Edit", action: edit)
            if commitment.status == .completed {
                Button("Reopen", action: reopen)
            } else {
                Button("Mark done", action: complete)
            }
        }
    }

    private var dueText: String {
        if commitment.status == .completed {
            return "Completed"
        }
        guard let dueDate = commitment.dueDate else {
            return commitment.status.displayName
        }
        let calendar = Calendar.current
        if calendar.isDateInToday(dueDate) {
            return "Due today"
        }
        if dueDate < calendar.startOfDay(for: Date()) {
            return "Past due · \(dueDate.formatted(date: .abbreviated, time: .omitted))"
        }
        return "Due \(dueDate.formatted(date: .abbreviated, time: .omitted))"
    }

    private var dueColor: Color {
        if commitment.status == .completed {
            return DeskPalette.muted
        }
        if let dueDate = commitment.dueDate,
           dueDate < Calendar.current.startOfDay(for: Date()) {
            return DeskPalette.ochre
        }
        return DeskPalette.forest
    }
}

#if DEBUG
#Preview {
    TodayView()
        .environmentObject(DeskAppModel())
        .frame(width: 1000, height: 760)
}
#endif
