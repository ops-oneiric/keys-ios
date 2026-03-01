import Foundation
import SwiftData

@Model
final class Associate {
    var firstName: String
    var lastName: String
    var role: String
    var goals: String
    var achievements: String
    var strengths: String
    var areasOfImprovement: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Escalation.associate)
    var escalations: [Escalation] = []

    @Relationship(deleteRule: .cascade, inverse: \CadenceCall.associate)
    var cadenceCalls: [CadenceCall] = []

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    init(firstName: String, lastName: String, role: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.role = role
        self.goals = ""
        self.achievements = ""
        self.strengths = ""
        self.areasOfImprovement = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
