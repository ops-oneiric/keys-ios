import SwiftUI

struct ActionItemDetailView: View {
    @Bindable var actionItem: ActionItem

    var body: some View {
        Form {
            Section("Details") {
                TextField("Description", text: $actionItem.descriptionText, axis: .vertical)
                    .lineLimit(2...8)

                Picker("Priority", selection: $actionItem.priority) {
                    ForEach(ActionItem.priorities, id: \.self) { p in
                        HStack {
                            Circle()
                                .fill(Theme.priorityColor(p))
                                .frame(width: 8, height: 8)
                            Text(p)
                        }
                        .tag(p)
                    }
                }

                Picker("Status", selection: $actionItem.status) {
                    ForEach(ActionItem.statuses, id: \.self) { s in
                        Text(s).tag(s)
                    }
                }
            }

            Section("Timestamps") {
                LabeledContent("Created", value: actionItem.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Updated", value: actionItem.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .navigationTitle("Action Item")
        .onChange(of: actionItem.descriptionText) { _, _ in actionItem.updatedAt = Date() }
        .onChange(of: actionItem.priority) { _, _ in actionItem.updatedAt = Date() }
        .onChange(of: actionItem.status) { _, _ in actionItem.updatedAt = Date() }
    }
}
