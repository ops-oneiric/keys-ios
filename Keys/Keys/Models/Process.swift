import Foundation
import SwiftData

@Model
final class Process {
    var name: String
    var descriptionText: String
    var status: String
    var notes: String
    var dueDate: Date?
    var createdAt: Date
    var updatedAt: Date

    init(name: String, descriptionText: String) {
        self.name = name
        self.descriptionText = descriptionText
        self.status = "In Progress"
        self.notes = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    static let statuses = ["Not Started", "In Progress", "Completed", "On Hold"]
}
