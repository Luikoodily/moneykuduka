import LedgerFeatures
import SwiftUI

@main
struct LedgerApp: App {
    init() {
        precondition(!LaunchConfiguration.appGroupIdentifier.isEmpty)
    }

    var body: some Scene {
        WindowGroup {
            DailyHomeView()
        }
    }
}
