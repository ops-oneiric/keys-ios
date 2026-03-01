import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .home
    @ObservedObject private var settings = AppSettings.shared

    enum Tab: String, CaseIterable {
        case home = "Home"
        case associates = "Associates"
        case escalations = "Escalations"
        case cadence = "Cadence"
        case processes = "Processes"
        case actionItems = "Action Items"
        case compliance = "Compliance"
        case settings = "Settings"

        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .associates: return "person.3.fill"
            case .escalations: return "exclamationmark.triangle.fill"
            case .cadence: return "phone.fill"
            case .processes: return "gearshape.2.fill"
            case .actionItems: return "checklist"
            case .compliance: return "building.columns.fill"
            case .settings: return "gearshape.fill"
            }
        }

        var section: TabSection {
            switch self {
            case .home, .associates, .escalations, .cadence, .processes, .actionItems:
                return .main
            case .compliance:
                return .reference
            case .settings:
                return .app
            }
        }

        enum TabSection: String, CaseIterable {
            case main = "Manage"
            case reference = "Reference"
            case app = "App"

            var tabs: [Tab] {
                Tab.allCases.filter { $0.section == self }
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                ForEach(Tab.TabSection.allCases, id: \.self) { section in
                    Section(section.rawValue) {
                        ForEach(section.tabs, id: \.self) { tab in
                            Label(tab.rawValue, systemImage: tab.icon)
                                .foregroundStyle(selectedTab == tab ? Theme.primary : .primary)
                        }
                    }
                }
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
            case .compliance:
                ComplianceView()
            case .settings:
                SettingsView()
            }
        }
        .tint(Theme.primary)
        .preferredColorScheme(settings.appearanceMode.colorScheme)
    }
}
