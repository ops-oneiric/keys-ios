import SwiftUI

enum Theme {
    static let primary = Color(red: 0.10, green: 0.15, blue: 0.45)
    static let primaryLight = Color(red: 0.15, green: 0.22, blue: 0.55)
    static let background = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)

    static let highPriority = Color.red
    static let mediumPriority = Color.orange
    static let lowPriority = Color.green

    static func priorityColor(_ priority: String) -> Color {
        switch priority {
        case "High": return highPriority
        case "Medium": return mediumPriority
        case "Low": return lowPriority
        default: return .gray
        }
    }

    static func statusColor(_ status: String) -> Color {
        switch status {
        case "Open": return .red
        case "In Progress": return .orange
        case "Completed", "Resolved", "Closed": return .green
        case "Not Started": return .gray
        case "On Hold": return .purple
        default: return .gray
        }
    }
}
