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
            VStack(alignment: .leading, spacing: 26) {
                header
                titleField
                contextFields
                timingFields
                actions
            }
            .padding(34)
            .frame(maxWidth: 580, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(DeskPalette.ink)
        .background(DeskPalette.paper.ignoresSafeArea())
        .tint(DeskPalette.forest)
        .onAppear { focusedField = .title }
        #if os(macOS)
        .frame(minWidth: 540, idealWidth: 600, minHeight: 550, idealHeight: 620)
        #endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(commitment == nil ? "Add commitment" : "Edit commitment")
                .font(.system(size: 34, weight: .regular, design: .serif))
                .foregroundStyle(DeskPalette.ink)
                .accessibilityAddTraits(.isHeader)
            Text("A manual commitment needs no external source. It remains on this Mac while cloud sync is off.")
                .font(.body)
                .foregroundStyle(DeskPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 10) {
            fieldLabel("What needs doing")
            ZStack(alignment: .leading) {
                if title.isEmpty {
                    Text("Write the commitment in your own words")
                        .font(.system(.title2, design: .serif))
                        .foregroundStyle(DeskPalette.muted.opacity(0.82))
                        .allowsHitTesting(false)
                }
                TextField("", text: $title)
                    .font(.system(.title2, design: .serif))
                    .foregroundStyle(DeskPalette.ink)
                    .textFieldStyle(.plain)
                    .focused($focusedField, equals: .title)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .detail }
            }
            .padding(.vertical, 8)
            DeskRule(strong: true)
        }
    }

    private var contextFields: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("Why it matters", optional: true)
                ZStack(alignment: .topLeading) {
                    if detail.isEmpty {
                        Text("A sentence of context")
                            .foregroundStyle(DeskPalette.muted.opacity(0.82))
                            .allowsHitTesting(false)
                    }
                    TextField("", text: $detail, axis: .vertical)
                        .textFieldStyle(.plain)
                        .foregroundStyle(DeskPalette.ink)
                        .lineLimit(2...4)
                        .focused($focusedField, equals: .detail)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .nextAction }
                }
                .padding(.vertical, 7)
                DeskRule()
            }

            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("Smallest next action", optional: true)
                ZStack(alignment: .topLeading) {
                    if nextAction.isEmpty {
                        Text("The first concrete step")
                            .foregroundStyle(DeskPalette.muted.opacity(0.82))
                            .allowsHitTesting(false)
                    }
                    TextField("", text: $nextAction, axis: .vertical)
                        .textFieldStyle(.plain)
                        .foregroundStyle(DeskPalette.ink)
                        .lineLimit(1...3)
                        .focused($focusedField, equals: .nextAction)
                }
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
                HStack(spacing: 8) {
                    ForEach(CommitmentStatus.manualChoices, id: \.self) { status in
                        Button {
                            withAnimation(.easeOut(duration: 0.18)) {
                                self.status = status
                            }
                        } label: {
                            Text(status.displayName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(
                                    self.status == status ? DeskPalette.ink : DeskPalette.ink.opacity(0.72)
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(
                                    self.status == status ? DeskPalette.forestWash : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 6)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(
                                            self.status == status ? DeskPalette.forest : DeskPalette.rule,
                                            lineWidth: 1
                                        )
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .background(DeskPalette.elevated, in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(DeskPalette.rule.opacity(0.8), lineWidth: 1)
        }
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
                .foregroundStyle(DeskPalette.ink)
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
