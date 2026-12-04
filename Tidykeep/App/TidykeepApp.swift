import SwiftUI

@main
struct TidykeepApp: App {
    @State private var env = AppEnvironment.live()

    var body: some Scene {
        WindowGroup {
            RootView(env: env)
                .environment(\.thumbnails, env.thumbnails)
                .tint(Color.tidykeep.accent)
        }
    }
}
