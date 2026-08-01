import SwiftUI

@main
struct DeskApp: App {
    @StateObject private var model = DeskAppModel()

    var body: some Scene {
        WindowGroup {
            DeskRootView()
                .environmentObject(model)
        }
    }
}
