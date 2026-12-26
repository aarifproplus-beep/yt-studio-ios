import SwiftUI

@main
struct YTStudioApp: App {
    @StateObject private var viewModel = StudioViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.isDarkMode ? .dark : .light)
        }
    }
}
