import SwiftUI
import SwiftData

struct ProcessesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Process.createdAt, order: .reverse) private var allProcesses: [Process]
    @State private var showingAddSheet = false

    private var inProgressProcesses: [Process] {
        allProcesses.filter { $0.status == "In Progress" || $0.status == "Not Started" }
    }

    private var completedProcesses: [Process] {
        allProcesses.filter { $0.status == "Completed" || $0.status == "On Hold" }
    }

    var body: some View {
        NavigationStack {
            List {
                if !inProgressProcesses.isEmpty {
                    Section("In Progress") {
                        ForEach(inProgressProcesses) { process in
                            NavigationLink(value: process) {
                                ProcessRow(process: process)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(inProgressProcesses[index])
                            }
                        }
                    }
                }

                if !completedProcesses.isEmpty {
                    Section("Completed / On Hold") {
                        ForEach(completedProcesses) { process in
                            NavigationLink(value: process) {
                                ProcessRow(process: process)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(completedProcesses[index])
                            }
                        }
                    }
                }
            }
            .overlay {
                if allProcesses.isEmpty {
                    ContentUnavailableView {
                        Label("No Processes", systemImage: "gearshape.2")
                    } description: {
                        Text("Add your first process improvement idea.")
                    } actions: {
                        Button("Add Process") { showingAddSheet = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.primary)
                    }
                }
            }
            .navigationTitle("Processes")
            .navigationDestination(for: Process.self) { process in
                ProcessDetailView(process: process)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .tint(Theme.primary)
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddProcessView()
            }
        }
    }
}

struct ProcessRow: View {
    let process: Process

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(process.name)
                    .font(.body.weight(.medium))
                Text(process.descriptionText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(process.status)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.statusColor(process.status).opacity(0.15),
                                in: Capsule())
                    .foregroundStyle(Theme.statusColor(process.status))

                if let dueDate = process.dueDate {
                    Text("Due: \(dueDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddProcessView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var descriptionText = ""

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !descriptionText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Required") {
                    TextField("Name", text: $name)
                    TextField("Description", text: $descriptionText, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Process")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let process = Process(
                            name: name.trimmingCharacters(in: .whitespaces),
                            descriptionText: descriptionText.trimmingCharacters(in: .whitespaces)
                        )
                        modelContext.insert(process)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .tint(Theme.primary)
                }
            }
        }
    }
}
