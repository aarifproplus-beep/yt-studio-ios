import SwiftUI

@main
struct YTStudioApp: App {
    @StateObject private var viewModel = StudioViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(
                    viewModel.appearanceTheme == "Dark theme" ? .dark :
                        (viewModel.appearanceTheme == "Light theme" ? .light : nil)
                )
        }
    }
}
