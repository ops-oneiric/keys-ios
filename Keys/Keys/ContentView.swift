import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .home

    enum Tab: String, CaseIterable {
        case home = "Home"
        case associates = "Associates"
        case escalations = "Escalations"
        case cadence = "Cadence"
        case processes = "Processes"
        case actionItems = "Action Items"

        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .associates: return "person.3.fill"
            case .escalations: return "exclamationmark.triangle.fill"
            case .cadence: return "phone.fill"
            case .processes: return "gearshape.2.fill"
            case .actionItems: return "checklist"
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            List(Tab.allCases, id: \.self, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .foregroundStyle(selectedTab == tab ? Theme.primary : .primary)
            }
            .navigationTitle("Keys")
            .listStyle(.sidebar)
        } detail: {
            switch selectedTab {
            case .home:
                HomeView()
            case .associates:
                AssociatesView()
            case .escalations:
                EscalationsView()
            case .cadence:
                CadenceView()
            case .processes:
                ProcessesView()
            case .actionItems:
                ActionItemsView()
            }
        }
        .tint(Theme.primary)
    }
}
