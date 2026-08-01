import DeskCore
import SwiftUI

struct CommitmentEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DeskAppModel

    private let commitment: Commitment?

    @State private var title: String
    @State private var detail: String
    @State private var nextAction: String
    @State private var status: CommitmentStatus
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var isSubmitting = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case title
        case detail
        case nextAction
    }

    init(commitment: Commitment? = nil) {
        self.commitment = commitment
        _title = State(initialValue: commitment?.title ?? "")
        _detail = State(initialValue: commitment?.detail ?? "")
        _nextAction = State(initialValue: commitment?.nextAction ?? "")
        _status = State(initialValue: commitment?.status ?? .confirmed)
        _hasDueDate = State(initialValue: commitment?.dueDate != nil)
        _dueDate = State(
            initialValue: commitment?.dueDate ??
                Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                titleField
                contextFields
                timingFields
                actions
            }
            .padding(32)
            .frame(maxWidth: 620, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(DeskPalette.paper)
        .tint(DeskPalette.forest)
        .onAppear { focusedField = .title }
        #if os(macOS)
        .frame(minWidth: 560, idealWidth: 620, minHeight: 580, idealHeight: 660)
        #endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(commitment == nil ? "Add commitment" : "Edit commitment")
                .font(.system(.largeTitle, design: .serif))
                .accessibilityAddTraits(.isHeader)
            Text("A manual commitment needs no external source. It remains on this Mac while cloud sync is off.")
                .font(.subheadline)
                .foregroundStyle(DeskPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 10) {
            fieldLabel("What needs doing")
            TextField("Write the commitment in your own words", text: $title)
                .font(.system(.title2, design: .serif))
                .textFieldStyle(.plain)
                .focused($focusedField, equals: .title)
                .submitLabel(.next)
                .onSubmit { focusedField = .detail }
                .padding(.vertical, 8)
            DeskRule(strong: true)
        }
    }

    private var contextFields: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("Why it matters", optional: true)
                TextField("A sentence of context", text: $detail, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(2...4)
                    .focused($focusedField, equals: .detail)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .nextAction }
                    .padding(.vertical, 7)
                DeskRule()
            }

            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("Smallest next action", optional: true)
                TextField("The first concrete step", text: $nextAction, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(1...3)
                    .focused($focusedField, equals: .nextAction)
                    .padding(.vertical, 7)
                DeskRule()
            }
        }
    }

    private var timingFields: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                fieldLabel("Due date", optional: true)
                Spacer()
                Toggle("Add due date", isOn: $hasDueDate)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }

            if hasDueDate {
                DatePicker(
                    "Due",
                    selection: $dueDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.compact)
            }

            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("State")
                Picker("State", selection: $status) {
                    ForEach(CommitmentStatus.manualChoices, id: \.self) { status in
                        Text(status.displayName).tag(status)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
            }
        }
        .padding(20)
        .background(DeskPalette.sheet.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Spacer()
            Button("Cancel") { dismiss() }
                .buttonStyle(DeskSecondaryButtonStyle())
                .keyboardShortcut(.cancelAction)

            Button(commitment == nil ? "Add to Desk" : "Save changes") {
                submit()
            }
            .buttonStyle(DeskPrimaryButtonStyle())
            .keyboardShortcut(.defaultAction)
            .disabled(normalizedTitle.isEmpty || isSubmitting)
        }
    }

    private func fieldLabel(_ text: String, optional: Bool = false) -> some View {
        HStack(spacing: 6) {
            Text(text.uppercased())
                .font(.caption.weight(.semibold))
                .tracking(0.5)
            if optional {
                Text("OPTIONAL")
                    .font(.caption2)
                    .foregroundStyle(DeskPalette.muted)
            }
        }
    }

    private var normalizedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func submit() {
        isSubmitting = true
        Task {
            let succeeded: Bool
            if let commitment {
                succeeded = await model.reviseCommitment(
                    commitment,
                    title: normalizedTitle,
                    status: status,
                    detail: detail,
                    nextAction: nextAction,
                    dueDate: hasDueDate ? dueDate : nil
                )
            } else {
                succeeded = await model.createCommitment(
                    title: normalizedTitle,
                    status: status,
                    detail: detail,
                    nextAction: nextAction,
                    dueDate: hasDueDate ? dueDate : nil
                )
            }
            isSubmitting = false
            if succeeded {
                dismiss()
            }
        }
    }
}

extension CommitmentStatus {
    static let manualChoices: [CommitmentStatus] = [
        .confirmed,
        .inProgress,
        .waiting,
        .completed
    ]

    var displayName: String {
        switch self {
        case .suggested: "Suggested"
        case .confirmed: "Open"
        case .inProgress: "In progress"
        case .waiting: "Waiting"
        case .completed: "Completed"
        case .dismissed: "Dismissed"
        }
    }
}

