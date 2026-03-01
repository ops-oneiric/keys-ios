import SwiftUI

struct ProcessDetailView: View {
    @Bindable var process: Process

    var body: some View {
        Form {
            Section("Details") {
                LabeledContent("Name") {
                    TextField("Name", text: $process.name)
                        .multilineTextAlignment(.trailing)
                }

                Picker("Status", selection: $process.status) {
                    ForEach(Process.statuses, id: \.self) { s in
                        Text(s).tag(s)
                    }
                }

                DatePicker("Due Date",
                           selection: Binding(
                            get: { process.dueDate ?? Date() },
                            set: { process.dueDate = $0 }
                           ),
                           displayedComponents: .date)

                if process.dueDate != nil {
                    Button("Clear Due Date", role: .destructive) {
                        process.dueDate = nil
                    }
                    .font(.subheadline)
                }
            }

            Section("Description") {
                TextEditor(text: $process.descriptionText)
                    .frame(minHeight: 80)
            }

            Section("Notes") {
                TextEditor(text: $process.notes)
                    .frame(minHeight: 100)
            }

            Section("Timestamps") {
                LabeledContent("Created", value: process.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Updated", value: process.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .navigationTitle(process.name)
        .onChange(of: process.name) { _, _ in process.updatedAt = Date() }
        .onChange(of: process.descriptionText) { _, _ in process.updatedAt = Date() }
        .onChange(of: process.status) { _, _ in process.updatedAt = Date() }
        .onChange(of: process.notes) { _, _ in process.updatedAt = Date() }
        .onChange(of: process.dueDate) { _, _ in process.updatedAt = Date() }
    }
}
