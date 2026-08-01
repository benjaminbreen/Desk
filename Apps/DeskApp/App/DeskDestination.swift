import SwiftUI

enum DeskDestination: String, CaseIterable, Identifiable {
    case today
    case capture
    case library

    var id: Self { self }

    var title: String {
        rawValue.capitalized
    }

    var symbol: String {
        switch self {
        case .today: "sun.max"
        case .capture: "plus.square"
        case .library: "books.vertical"
        }
    }
}

