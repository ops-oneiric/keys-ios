import SwiftUI
import SwiftData

struct ActionItemsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ActionItem.createdAt, order: .reverse) private var actionItems: [ActionItem]
    @State private var showingAddSheet = false
    @State private var sortBy: SortOption = .date
    @State private var filterStatus: String = "All"
    @State private var filterPriority: String = "All"
    @State private var quickEntryText: String = ""
    @FocusState private var quickEntryFocused: Bool

    enum SortOption: String, CaseIterable {
        case date = "Date"
        case priority = "Priority"
        case status = "Status"
    }

    private var filteredAndSorted: [ActionItem] {
        var result = actionItems

        if filterStatus != "All" {
            result = result.filter { $0.status == filterStatus }
        }
        if filterPriority != "All" {
            result = result.filter { $0.priority == filterPriority }
        }

        switch sortBy {
        case .date:
            break
        case .priority:
            let order = ["High": 0, "Medium": 1, "Low": 2]
            result.sort { (order[$0.priority] ?? 3) < (order[$1.priority] ?? 3) }
        case .status:
            let order = ["Open": 0, "In Progress": 1, "Completed": 2]
            result.sort { (order[$0.status] ?? 3) < (order[$1.status] ?? 3) }
        }

        return result
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                    .padding()
                    .background(Theme.cardBackground)

                List {
                    ForEach(filteredAndSorted) { item in
                        NavigationLink(value: item) {
                            ActionItemRow(item: item, onToggleComplete: {
                                toggleCompletion(item)
                            })
                        }
                    }
                    .onDelete(perform: deleteItems)

                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(Theme.primary)
                                .font(.title3)

                            TextField("Add new action item...", text: $quickEntryText)
                                .focused($quickEntryFocused)
                                .onSubmit {
                                    submitQuickEntry()
                                }
                                .submitLabel(.done)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .overlay {
                    if actionItems.isEmpty && !quickEntryFocused {
                        ContentUnavailableView {
                            Label("No Action Items", systemImage: "checklist")
                        } description: {
                            Text("Add your first action item to start tracking tasks.")
                        } actions: {
                            Button("Add Action Item") { quickEntryFocused = true }
                                .buttonStyle(.borderedProminent)
                                .tint(Theme.primary)
                        }
                    } else if filteredAndSorted.isEmpty && !actionItems.isEmpty {
                        ContentUnavailableView {
                            Label("No Results", systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text("No action items match the current filters.")
                        }
                    }
                }
            }
            .navigationTitle("Action Items")
            .navigationDestination(for: ActionItem.self) { item in
                ActionItemDetailView(actionItem: item)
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
                AddActionItemView()
            }
        }
    }

    private var filterBar: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sort by")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("Sort", selection: $sortBy) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Status")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("Status", selection: $filterStatus) {
                    Text("All").tag("All")
                    ForEach(ActionItem.statuses, id: \.self) { s in
                        Text(s).tag(s)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Priority")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("Priority", selection: $filterPriority) {
                    Text("All").tag("All")
                    ForEach(ActionItem.priorities, id: \.self) { p in
                        Text(p).tag(p)
                    }
                }
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredAndSorted[index])
        }
    }

    private func toggleCompletion(_ item: ActionItem) {
        item.status = item.status == "Completed" ? "Open" : "Completed"
        item.updatedAt = Date()
    }

    private func submitQuickEntry() {
        let trimmed = quickEntryText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let item = ActionItem(descriptionText: trimmed, priority: "Medium")
        modelContext.insert(item)
        quickEntryText = ""
    }
}

struct ActionItemRow: View {
    let item: ActionItem
    var onToggleComplete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                onToggleComplete()
            } label: {
                Image(systemName: item.status == "Completed" ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.status == "Completed" ? .green : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)

            Circle()
                .fill(Theme.priorityColor(item.priority))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.descriptionText)
                    .font(.body)
                    .lineLimit(2)
                    .strikethrough(item.status == "Completed", color: .secondary)
                    .foregroundStyle(item.status == "Completed" ? .secondary : .primary)
                Text(item.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            Text(item.status)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.statusColor(item.status).opacity(0.15),
                            in: Capsule())
                .foregroundStyle(Theme.statusColor(item.status))

            Text(item.priority)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct AddActionItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var descriptionText = ""
    @State private var priority = "Medium"

    var isValid: Bool {
        !descriptionText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Required") {
                    TextField("Description", text: $descriptionText, axis: .vertical)
                        .lineLimit(2...5)

                    Picker("Priority", selection: $priority) {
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
                }
            }
            .navigationTitle("New Action Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let item = ActionItem(
                            descriptionText: descriptionText.trimmingCharacters(in: .whitespaces),
                            priority: priority
                        )
                        modelContext.insert(item)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .tint(Theme.primary)
                }
            }
        }
    }
}
