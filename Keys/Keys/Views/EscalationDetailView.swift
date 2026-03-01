import SwiftUI
import SwiftData

struct EscalationDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var escalation: Escalation
    @Query(sort: \Associate.lastName) private var associates: [Associate]
    @State private var snapshotStatus: String = ""
    @State private var snapshotNotes: String = ""

    var body: some View {
        Form {
            Section("Details") {
                Picker("Associate", selection: $escalation.associate) {
                    Text("Unassigned").tag(nil as Associate?)
                    ForEach(associates) { associate in
                        Text(associate.fullName).tag(associate as Associate?)
                    }
                }

                LabeledContent("Client Name") {
                    TextField("Client Name", text: $escalation.clientName)
                        .multilineTextAlignment(.trailing)
                }

                Picker("Priority", selection: $escalation.priority) {
                    ForEach(Escalation.priorities, id: \.self) { p in
                        HStack {
                            Circle()
                                .fill(Theme.priorityColor(p))
                                .frame(width: 8, height: 8)
                            Text(p)
                        }
                        .tag(p)
                    }
                }

                Picker("Status", selection: $escalation.status) {
                    ForEach(Escalation.statuses, id: \.self) { s in
                        Text(s).tag(s)
                    }
                }
            }

            Section("Notes") {
                TextEditor(text: $escalation.notes)
                    .frame(minHeight: 100)
            }

            Section("Fault") {
                TextEditor(text: $escalation.fault)
                    .frame(minHeight: 60)
            }

            Section("Resolution") {
                TextEditor(text: $escalation.resolution)
                    .frame(minHeight: 60)
            }

            Section("Change History") {
                if escalation.history.isEmpty {
                    Text("No changes recorded yet.")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(escalation.history.sorted(by: { $0.changedAt > $1.changedAt })) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(entry.field)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text(entry.changedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            HStack(spacing: 4) {
                                Text(entry.oldValue.isEmpty ? "(empty)" : entry.oldValue)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                Image(systemName: "arrow.right")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Text(entry.newValue.isEmpty ? "(empty)" : entry.newValue)
                                    .font(.caption)
                                    .foregroundStyle(Theme.primary)
                                    .lineLimit(1)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            Section("Timestamps") {
                LabeledContent("Created", value: escalation.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Updated", value: escalation.updatedAt.formatted(date: .abbreviated, time: .shortened))
                if let resolvedAt = escalation.resolvedAt {
                    LabeledContent("Resolved", value: resolvedAt.formatted(date: .abbreviated, time: .shortened))
                }
                if let days = escalation.resolutionTimeInDays {
                    LabeledContent("Resolution Time", value: String(format: "%.1f days", days))
                }
            }
        }
        .navigationTitle(escalation.clientName)
        .onAppear {
            snapshotStatus = escalation.status
            snapshotNotes = escalation.notes
        }
        .onDisappear {
            recordNotesChangeIfNeeded()
        }
        .onChange(of: escalation.status) { oldValue, newValue in
            guard oldValue != newValue else { return }
            escalation.updatedAt = Date()

            if newValue == "Resolved" || newValue == "Closed" {
                escalation.resolvedAt = Date()
            } else {
                escalation.resolvedAt = nil
            }

            let entry = EscalationHistoryEntry(
                escalation: escalation,
                field: "Status",
                oldValue: snapshotStatus,
                newValue: newValue
            )
            modelContext.insert(entry)
            snapshotStatus = newValue
        }
        .onChange(of: escalation.notes) { _, _ in escalation.updatedAt = Date() }
        .onChange(of: escalation.clientName) { _, _ in escalation.updatedAt = Date() }
        .onChange(of: escalation.priority) { _, _ in escalation.updatedAt = Date() }
        .onChange(of: escalation.fault) { _, _ in escalation.updatedAt = Date() }
        .onChange(of: escalation.resolution) { _, _ in escalation.updatedAt = Date() }
    }

    private func recordNotesChangeIfNeeded() {
        guard escalation.notes != snapshotNotes else { return }
        let oldSummary = snapshotNotes.isEmpty ? "(empty)" : String(snapshotNotes.prefix(50))
        let newSummary = escalation.notes.isEmpty ? "(empty)" : String(escalation.notes.prefix(50))
        let entry = EscalationHistoryEntry(
            escalation: escalation,
            field: "Notes",
            oldValue: oldSummary,
            newValue: newSummary
        )
        modelContext.insert(entry)
        snapshotNotes = escalation.notes
    }
}
