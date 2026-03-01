import Foundation
import SwiftData

@Model
final class ActionItem {
    var descriptionText: String
    var priority: String
    var status: String
    var createdAt: Date
    var updatedAt: Date

    init(descriptionText: String, priority: String) {
        self.descriptionText = descriptionText
        self.priority = priority
        self.status = "Open"
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    static let priorities = ["High", "Medium", "Low"]
    static let statuses = ["Open", "In Progress", "Completed"]
}
