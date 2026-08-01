import SwiftUI

struct CaptureView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 38) {
                DeskPageHeader(
                    title: "Capture",
                    summary: "Save now; describe later. Native capture begins only after the private synchronization boundary is proven."
                )

                VStack(alignment: .leading, spacing: 14) {
                    Text("FOUNDATION BOUNDARY")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DeskPalette.forest)

                    Text("Capture is intentionally unavailable in M0-01.")
                        .font(.system(.title2, design: .serif))

                    Text("No Photos permission, camera access, managed copies, OCR, or upload path exists in this build. The shell establishes the destination without pretending those sources are current.")
                        .font(.body)
                        .foregroundStyle(DeskPalette.muted)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(24)
                .frame(maxWidth: 720, alignment: .leading)
                .background(DeskPalette.sheet.opacity(0.68), in: RoundedRectangle(cornerRadius: 10))
            }
            .frame(maxWidth: 1080, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 44)
            .frame(maxWidth: .infinity)
        }
        .deskSurface()
        .navigationTitle("Capture")
    }
}

#if DEBUG
#Preview {
    CaptureView()
}
#endif
