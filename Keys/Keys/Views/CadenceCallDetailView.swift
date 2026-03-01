import SwiftUI
import SwiftData

struct CadenceCallDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var cadenceCall: CadenceCall
    @Query(sort: \Associate.lastName) private var associates: [Associate]

    var body: some View {
        Form {
            Section("Details") {
                Picker("Associate", selection: $cadenceCall.associate) {
                    Text("Unassigned").tag(nil as Associate?)
                    ForEach(associates) { associate in
                        Text(associate.fullName).tag(associate as Associate?)
                    }
                }

                DatePicker("Date", selection: $cadenceCall.date, displayedComponents: .date)
            }

            Section("Notes") {
                TextEditor(text: $cadenceCall.notes)
                    .frame(minHeight: 100)
            }

            Section("Follow-Up Items") {
                TextEditor(text: $cadenceCall.followUpItems)
                    .frame(minHeight: 80)
            }

            Section("Timestamps") {
                LabeledContent("Created", value: cadenceCall.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Updated", value: cadenceCall.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .navigationTitle("Cadence Call")
        .onChange(of: cadenceCall.notes) { _, _ in cadenceCall.updatedAt = Date() }
        .onChange(of: cadenceCall.followUpItems) { _, _ in cadenceCall.updatedAt = Date() }
        .onChange(of: cadenceCall.date) { _, _ in cadenceCall.updatedAt = Date() }
    }
}
