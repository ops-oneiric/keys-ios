import Foundation
import SwiftData

@Model
final class Escalation {
    var associate: Associate?
    var clientName: String
    var priority: String
    var status: String
    var notes: String
    var fault: String
    var resolution: String
    var createdAt: Date
    var updatedAt: Date
    var resolvedAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \EscalationHistoryEntry.escalation)
    var history: [EscalationHistoryEntry] = []

    var resolutionTimeInDays: Double? {
        guard let resolvedAt = resolvedAt else { return nil }
        return resolvedAt.timeIntervalSince(createdAt) / 86400.0
    }

    init(associate: Associate?, clientName: String, priority: String) {
        self.associate = associate
        self.clientName = clientName
        self.priority = priority
        self.status = "Open"
        self.notes = ""
        self.fault = ""
        self.resolution = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    static let priorities = ["High", "Medium", "Low"]
    static let statuses = ["Open", "In Progress", "Resolved", "Closed"]
}

@Model
final class EscalationHistoryEntry {
    var escalation: Escalation?
    var field: String
    var oldValue: String
    var newValue: String
    var changedAt: Date

    init(escalation: Escalation?, field: String, oldValue: String, newValue: String) {
        self.escalation = escalation
        self.field = field
        self.oldValue = oldValue
        self.newValue = newValue
        self.changedAt = Date()
    }
}
