import SwiftUI
import SwiftData

struct AssociateDetailView: View {
    @Bindable var associate: Associate

    var body: some View {
        Form {
            Section("Basic Info") {
                LabeledContent("First Name") {
                    TextField("First Name", text: $associate.firstName)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Last Name") {
                    TextField("Last Name", text: $associate.lastName)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Role") {
                    TextField("Role", text: $associate.role)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section("Goals") {
                TextEditor(text: $associate.goals)
                    .frame(minHeight: 80)
            }

            Section("Achievements") {
                TextEditor(text: $associate.achievements)
                    .frame(minHeight: 80)
            }

            Section("Strengths") {
                TextEditor(text: $associate.strengths)
                    .frame(minHeight: 80)
            }

            Section("Areas of Improvement") {
                TextEditor(text: $associate.areasOfImprovement)
                    .frame(minHeight: 80)
            }

            Section("Activity") {
                LabeledContent("Escalations", value: "\(associate.escalations.count)")
                LabeledContent("Cadence Calls", value: "\(associate.cadenceCalls.count)")
                LabeledContent("Added", value: associate.createdAt.formatted(date: .abbreviated, time: .omitted))
            }
        }
        .navigationTitle(associate.fullName)
        .onChange(of: associate.firstName) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.lastName) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.role) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.goals) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.achievements) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.strengths) { _, _ in associate.updatedAt = Date() }
        .onChange(of: associate.areasOfImprovement) { _, _ in associate.updatedAt = Date() }
    }
}
