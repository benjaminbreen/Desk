import SwiftUI

struct TodayView: View {
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                Group {
                    if geometry.size.width >= 760 {
                        HStack(alignment: .top, spacing: 64) {
                            DeskDateBlock()
                                .frame(width: 210)
                            TodayContent()
                                .frame(maxWidth: 820)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 34) {
                            DeskDateBlock(compact: true)
                            TodayContent()
                        }
                    }
                }
                .frame(maxWidth: 1130, alignment: .leading)
                .padding(.horizontal, geometry.size.width >= 760 ? 42 : 20)
                .padding(.top, geometry.size.width >= 760 ? 48 : 24)
                .padding(.bottom, 64)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .deskSurface()
        .navigationTitle("Today")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

private struct DeskDateBlock: View {
    var compact = false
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

                Text("Foundation build\nNo sources connected")
                    .font(.caption)
                    .foregroundStyle(DeskPalette.muted)
                    .lineSpacing(4)
                    .padding(.top, 38)
            }
        }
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
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            (Text("No confirmed actions from current data. ") +
             Text("Desk is ready for its first private sync proof.")
                .foregroundColor(DeskPalette.forest))
                .font(.system(.largeTitle, design: .serif))
                .fontWeight(.regular)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 42)
                .accessibilityAddTraits(.isHeader)

            DeskSectionHeader(index: "", title: "Schedule", detail: "Unavailable")
            DeskEmptyRow(
                title: "No schedule source is connected",
                explanation: "This foundation build does not request calendar access."
            )

            sectionGap

            DeskSectionHeader(index: "I", title: "Must do", detail: "0 confirmed")
            DeskEmptyRow(
                title: "No commitments yet",
                explanation: "Manual commitment storage begins with the synchronization proof, after this shell."
            )

            sectionGap

            DeskSectionHeader(index: "II", title: "Foundation", detail: "M0-01")
            FoundationRow(
                title: "Shared domain",
                detail: "Manual records, evidence requirements, and fail-closed privacy capabilities are testable without a data store."
            )
            FoundationRow(
                title: "Native shell",
                detail: "One adaptive SwiftUI surface now builds for iPhone and Mac."
            )

            Text("Local shell current · Cloud synchronization not configured · external sources unavailable")
                .font(.caption)
                .foregroundStyle(DeskPalette.muted)
                .padding(.top, 44)
                .padding(.bottom, 10)
                .overlay(alignment: .top) {
                    DeskRule()
                }
                .accessibilityLabel("Freshness: local shell current. Cloud synchronization is not configured. External sources are unavailable.")
        }
    }

    private var sectionGap: some View {
        Color.clear.frame(height: 32)
    }
}

private struct FoundationRow: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            Text(title)
                .font(.system(.title3, design: .serif))
                .frame(maxWidth: 190, alignment: .leading)

            Text(detail)
                .font(.subheadline)
                .foregroundStyle(DeskPalette.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 18)
        .overlay(alignment: .bottom) {
            DeskRule()
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    TodayView()
        .frame(width: 1000, height: 760)
}
#endif
