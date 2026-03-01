import SwiftUI
import SwiftData

@main
struct KeysApp: App {
    @ObservedObject private var settings = AppSettings.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .dynamicTypeSize(dynamicTypeForOffset(settings.fontSizeOffset))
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

    private func dynamicTypeForOffset(_ offset: Double) -> DynamicTypeSize {
        switch offset {
        case ...(-3): return .xSmall
        case -2: return .small
        case -1: return .small
        case 0: return .medium
        case 1: return .large
        case 2: return .xLarge
        case 3: return .xxLarge
        case 4: return .xxxLarge
        case 5: return .accessibility1
        case 6: return .accessibility2
        case 7: return .accessibility3
        default: return .accessibility3
        }
    }
}
