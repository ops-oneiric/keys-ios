import SwiftUI
import SwiftData

@main
struct KeysApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .font(.system(.body, design: .default))
        }
        .modelContainer(for: [
            Associate.self,
            Escalation.self,
            EscalationHistoryEntry.self,
            CadenceCall.self,
            Process.self,
            ActionItem.self
        ])
    }
}
