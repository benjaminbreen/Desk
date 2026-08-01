import SwiftUI

struct CaptureView: View {
    @EnvironmentObject private var model: DeskAppModel
    @State private var isAddingCommitment = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 38) {
                DeskPageHeader(
                    title: "Capture",
                    summary: "Put an obligation into your own words. Desk stores it locally without requiring tags, accounts, or external access."
                )

                Button {
                    isAddingCommitment = true
                } label: {
                    HStack(spacing: 20) {
                        Text("01")
                            .font(.system(.body, design: .serif))
                            .foregroundStyle(DeskPalette.forest)
                            .frame(width: 36, alignment: .leading)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Add commitment")
                                .font(.system(.title2, design: .serif))
                            Text("What, why, next action, and an optional due date")
                                .font(.subheadline)
                                .foregroundStyle(DeskPalette.muted)
                        }

                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.title3)
                    }
                    .padding(.vertical, 22)
                    .contentShape(Rectangle())
                    .overlay(alignment: .top) { DeskRule() }
                    .overlay(alignment: .bottom) { DeskRule() }
                }
                .buttonStyle(.plain)
                .disabled(model.phase != .ready)

                VStack(alignment: .leading, spacing: 12) {
                    Text("LOCAL BY DESIGN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DeskPalette.forest)
                    Text("Other capture paths remain off until the private storage and provenance rules are proven.")
                        .font(.system(.title3, design: .serif))
                    Text("Desk has not requested access to your camera, Photos library, files, or microphone.")
                        .font(.subheadline)
                        .foregroundStyle(DeskPalette.muted)
                }
                .padding(22)
                .frame(maxWidth: 720, alignment: .leading)
                .background(DeskPalette.sheet.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
            }
            .frame(maxWidth: 1080, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 44)
            .frame(maxWidth: .infinity)
        }
        .deskSurface()
        .navigationTitle("Capture")
        .sheet(isPresented: $isAddingCommitment) {
            CommitmentEditorView()
                .environmentObject(model)
        }
    }
}

#if DEBUG
#Preview {
    CaptureView()
        .environmentObject(DeskAppModel())
}
#endif
