import DeskCore
import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var model: DeskAppModel
    @State private var searchText = ""
    @State private var filter: LibraryFilter = .all
    @State private var editingCommitment: Commitment?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                DeskPageHeader(
                    title: "Library",
                    summary: "Every manual commitment, including work that no longer belongs on Today."
                )

                controls

                if model.phase == .starting {
                    ProgressView("Opening local records…")
                        .controlSize(.small)
                        .foregroundStyle(DeskPalette.muted)
                } else if filteredCommitments.isEmpty {
                    DeskEmptyRow(
                        title: searchText.isEmpty ? "No records in this view" : "No matching records",
                        explanation: emptyExplanation
                    )
                } else {
                    VStack(spacing: 0) {
                        ForEach(filteredCommitments) { commitment in
                            LibraryCommitmentRow(
                                commitment: commitment,
                                isBusy: model.busyCommitmentIDs.contains(commitment.id),
                                edit: { editingCommitment = commitment },
                                complete: {
                                    Task { await model.markCompleted(commitment) }
                                },
                                reopen: {
                                    Task { await model.reopen(commitment) }
                                }
                            )
                        }
                    }
                }

                Text("Stored locally on this Mac · Cloud synchronization off")
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .padding(.top, 8)
            }
            .frame(maxWidth: 1080, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 44)
            .frame(maxWidth: .infinity)
        }
        .deskSurface()
        .navigationTitle("Library")
        .sheet(item: $editingCommitment) { commitment in
            CommitmentEditorView(commitment: commitment)
                .environmentObject(model)
        }
    }

    private var controls: some View {
        VStack(spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(DeskPalette.muted)
                TextField("Search commitments", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(.title3, design: .serif))
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { DeskRule(strong: true) }

            HStack {
                HStack(spacing: 7) {
                    ForEach(LibraryFilter.allCases) { filter in
                        Button {
                            withAnimation(.easeOut(duration: 0.18)) {
                                self.filter = filter
                            }
                        } label: {
                            Text(filter.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(
                                    self.filter == filter ? DeskPalette.ink : DeskPalette.muted
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(
                                    self.filter == filter ? DeskPalette.forestWash : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 6)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: 430)
                .padding(4)
                .background(DeskPalette.elevated, in: RoundedRectangle(cornerRadius: 8))
                .overlay { RoundedRectangle(cornerRadius: 8).stroke(DeskPalette.rule, lineWidth: 1) }

                Spacer()

                Text("\(filteredCommitments.count) shown")
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .monospacedDigit()
            }
        }
    }

    private var filteredCommitments: [Commitment] {
        model.commitments.filter { commitment in
            let isInFilter: Bool
            switch filter {
            case .all:
                isInFilter = commitment.status != .dismissed
            case .active:
                isInFilter = commitment.status.isActive
            case .completed:
                isInFilter = commitment.status == .completed
            }

            guard isInFilter else { return false }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return [commitment.title, commitment.detail, commitment.nextAction]
                .compactMap { $0 }
                .contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    private var emptyExplanation: String {
        if !searchText.isEmpty {
            return "Try a different title, context phrase, or next action."
        }
        switch filter {
        case .all: return "Add a commitment from Today or Capture."
        case .active: return "There are no open manual commitments."
        case .completed: return "Completed work will remain here for reference."
        }
    }
}

private enum LibraryFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case completed

    var id: Self { self }

    var title: String {
        switch self {
        case .all: "All"
        case .active: "Open"
        case .completed: "Completed"
        }
    }
}

private struct LibraryCommitmentRow: View {
    let commitment: Commitment
    let isBusy: Bool
    let edit: () -> Void
    let complete: () -> Void
    let reopen: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            Text(commitment.status.displayName.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(statusColor)
                .frame(width: 82, alignment: .leading)

            VStack(alignment: .leading, spacing: 7) {
                Text(commitment.title)
                    .font(.system(.title3, design: .serif))
                    .strikethrough(commitment.status == .completed)
                if let detail = commitment.detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(DeskPalette.muted)
                        .lineLimit(2)
                }
                if let nextAction = commitment.nextAction,
                   commitment.status.isActive {
                    Text("Next · \(nextAction)")
                        .font(.caption)
                        .foregroundStyle(DeskPalette.forest)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 10) {
                Text(dateText)
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .monospacedDigit()

                HStack(spacing: 14) {
                    if isBusy {
                        ProgressView().controlSize(.small)
                    } else if commitment.status == .completed {
                        Button("Reopen", action: reopen)
                    } else {
                        Button("Done", action: complete)
                    }
                    Button("Edit", action: edit)
                }
                .buttonStyle(.plain)
                .font(.caption)
            }
        }
        .padding(.vertical, 20)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { DeskRule() }
        .onTapGesture(perform: edit)
        .contextMenu {
            Button("Edit", action: edit)
            if commitment.status == .completed {
                Button("Reopen", action: reopen)
            } else {
                Button("Mark done", action: complete)
            }
        }
    }

    private var dateText: String {
        if let dueDate = commitment.dueDate {
            return "Due \(dueDate.formatted(date: .abbreviated, time: .omitted))"
        }
        return "Edited \(commitment.updatedAt.formatted(date: .abbreviated, time: .omitted))"
    }

    private var statusColor: Color {
        switch commitment.status {
        case .completed, .dismissed: DeskPalette.muted
        case .waiting: DeskPalette.ochre
        default: DeskPalette.forest
        }
    }
}

#if DEBUG
#Preview {
    LibraryView()
        .environmentObject(DeskAppModel())
}
#endif
