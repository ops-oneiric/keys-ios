import Foundation
import SwiftData

struct DataExporter {

    struct ExportData: Codable {
        var associates: [AssociateExport]
        var escalations: [EscalationExport]
        var cadenceCalls: [CadenceCallExport]
        var processes: [ProcessExport]
        var actionItems: [ActionItemExport]
        var exportedAt: Date
    }

    struct AssociateExport: Codable {
        var firstName: String
        var lastName: String
        var role: String
        var goals: String
        var achievements: String
        var strengths: String
        var areasOfImprovement: String
        var createdAt: Date
        var updatedAt: Date
    }

    struct EscalationExport: Codable {
        var associateName: String
        var clientName: String
        var priority: String
        var status: String
        var notes: String
        var fault: String
        var resolution: String
        var createdAt: Date
        var updatedAt: Date
        var resolvedAt: Date?
        var history: [HistoryEntryExport]
    }

    struct HistoryEntryExport: Codable {
        var field: String
        var oldValue: String
        var newValue: String
        var changedAt: Date
    }

    struct CadenceCallExport: Codable {
        var associateName: String
        var date: Date
        var notes: String
        var followUpItems: String
        var createdAt: Date
        var updatedAt: Date
    }

    struct ProcessExport: Codable {
        var name: String
        var description: String
        var status: String
        var notes: String
        var dueDate: Date?
        var createdAt: Date
        var updatedAt: Date
    }

    struct ActionItemExport: Codable {
        var description: String
        var priority: String
        var status: String
        var createdAt: Date
        var updatedAt: Date
    }

    static func exportAll(context: ModelContext) throws -> Data {
        let associates = try context.fetch(FetchDescriptor<Associate>())
        let escalations = try context.fetch(FetchDescriptor<Escalation>())
        let cadenceCalls = try context.fetch(FetchDescriptor<CadenceCall>())
        let processes = try context.fetch(FetchDescriptor<Process>())
        let actionItems = try context.fetch(FetchDescriptor<ActionItem>())

        let exportData = ExportData(
            associates: associates.map { a in
                AssociateExport(
                    firstName: a.firstName, lastName: a.lastName, role: a.role,
                    goals: a.goals, achievements: a.achievements,
                    strengths: a.strengths, areasOfImprovement: a.areasOfImprovement,
                    createdAt: a.createdAt, updatedAt: a.updatedAt
                )
            },
            escalations: escalations.map { e in
                EscalationExport(
                    associateName: e.associate?.fullName ?? "Unknown",
                    clientName: e.clientName, priority: e.priority,
                    status: e.status, notes: e.notes, fault: e.fault,
                    resolution: e.resolution, createdAt: e.createdAt,
                    updatedAt: e.updatedAt, resolvedAt: e.resolvedAt,
                    history: e.history.map { h in
                        HistoryEntryExport(
                            field: h.field, oldValue: h.oldValue,
                            newValue: h.newValue, changedAt: h.changedAt
                        )
                    }
                )
            },
            cadenceCalls: cadenceCalls.map { c in
                CadenceCallExport(
                    associateName: c.associate?.fullName ?? "Unknown",
                    date: c.date, notes: c.notes,
                    followUpItems: c.followUpItems,
                    createdAt: c.createdAt, updatedAt: c.updatedAt
                )
            },
            processes: processes.map { p in
                ProcessExport(
                    name: p.name, description: p.descriptionText,
                    status: p.status, notes: p.notes, dueDate: p.dueDate,
                    createdAt: p.createdAt, updatedAt: p.updatedAt
                )
            },
            actionItems: actionItems.map { a in
                ActionItemExport(
                    description: a.descriptionText, priority: a.priority,
                    status: a.status, createdAt: a.createdAt, updatedAt: a.updatedAt
                )
            },
            exportedAt: Date()
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(exportData)
    }

    static func deleteAll(context: ModelContext) throws {
        try context.delete(model: EscalationHistoryEntry.self)
        try context.delete(model: Escalation.self)
        try context.delete(model: CadenceCall.self)
        try context.delete(model: ActionItem.self)
        try context.delete(model: Process.self)
        try context.delete(model: Associate.self)
        try context.save()
    }
}
