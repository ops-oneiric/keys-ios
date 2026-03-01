import Foundation
import SwiftData

@Model
final class CadenceCall {
    var associate: Associate?
    var date: Date
    var notes: String
    var followUpItems: String
    var createdAt: Date
    var updatedAt: Date

    init(associate: Associate?, date: Date) {
        self.associate = associate
        self.date = date
        self.notes = ""
        self.followUpItems = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
