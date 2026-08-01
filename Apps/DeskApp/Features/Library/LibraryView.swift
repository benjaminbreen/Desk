import SwiftUI

struct LibraryView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 38) {
                DeskPageHeader(
                    title: "Library",
                    summary: "A working index of commitments and sources—not another inbox to clear."
                )

                VStack(alignment: .leading, spacing: 0) {
                    DeskSectionHeader(index: "", title: "Records", detail: "0")
                    DeskEmptyRow(
                        title: "No persistent records",
                        explanation: "The two-store Core Data boundary is the next separately testable milestone."
                    )
                }

                Text("The Library will never imply completeness while a source is stale or unavailable.")
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .padding(.top, 10)
            }
            .frame(maxWidth: 1080, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 44)
            .frame(maxWidth: .infinity)
        }
        .deskSurface()
        .navigationTitle("Library")
    }
}

#if DEBUG
#Preview {
    LibraryView()
}
#endif
