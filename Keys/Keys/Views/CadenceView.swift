import SwiftUI
import SwiftData

struct CadenceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Associate.lastName) private var associates: [Associate]
    @Query(sort: \CadenceCall.date, order: .reverse) private var allCalls: [CadenceCall]
    @State private var showingAddSheet = false
    @State private var selectedAssociate: Associate?

    private var displayedCalls: [CadenceCall] {
        if let selected = selectedAssociate {
            return allCalls.filter { $0.associate?.persistentModelID == selected.persistentModelID }
        }
        return allCalls
    }

    private var associatesWithCalls: [Associate] {
        associates.filter { !$0.cadenceCalls.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    filterSection
                    callsListSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Cadence")
            .navigationDestination(for: CadenceCall.self) { call in
                CadenceCallDetailView(cadenceCall: call)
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
                AddCadenceCallView()
            }
        }
    }

    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedAssociate == nil) {
                    selectedAssociate = nil
                }
                ForEach(associatesWithCalls) { associate in
                    FilterChip(
                        title: associate.fullName,
                        isSelected: selectedAssociate?.persistentModelID == associate.persistentModelID
                    ) {
                        selectedAssociate = associate
                    }
                }
            }
        }
    }

    private var callsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Call History")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            if displayedCalls.isEmpty {
                ContentUnavailableView {
                    Label("No Cadence Calls", systemImage: "phone")
                } description: {
                    Text("Schedule your first cadence call to start tracking.")
                } actions: {
                    Button("Add Cadence Call") { showingAddSheet = true }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.primary)
                }
                .frame(height: 200)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(displayedCalls) { call in
                        NavigationLink(value: call) {
                            CadenceCallRow(call: call)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.primary : Color(.tertiarySystemGroupedBackground),
                            in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
    }
}

struct CadenceCallRow: View {
    let call: CadenceCall

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "phone.fill")
                .foregroundStyle(Theme.primary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(call.associate?.fullName ?? "Unknown Associate")
                    .font(.body.weight(.medium))
                Text(call.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if !call.notes.isEmpty {
                Image(systemName: "note.text")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !call.followUpItems.isEmpty {
                Image(systemName: "arrow.turn.down.right")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
        .padding(12)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct AddCadenceCallView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Associate.lastName) private var associates: [Associate]
    @State private var selectedAssociate: Associate?
    @State private var date = Date()
    @State private var notes = ""
    @State private var followUpItems = ""

    var isValid: Bool {
        selectedAssociate != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Required") {
                    Picker("Associate", selection: $selectedAssociate) {
                        Text("Select Associate").tag(nil as Associate?)
                        ForEach(associates) { associate in
                            Text(associate.fullName).tag(associate as Associate?)
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }

                Section("Follow-Up Items") {
                    TextEditor(text: $followUpItems)
                        .frame(minHeight: 80)
                    Text("Each line will be added as a separate action item with Medium priority.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("New Cadence Call")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let call = CadenceCall(associate: selectedAssociate, date: date)
                        call.notes = notes
                        call.followUpItems = followUpItems
                        modelContext.insert(call)

                        // Create action items from follow-up items
                        let lines = followUpItems
                            .components(separatedBy: .newlines)
                            .map { $0.trimmingCharacters(in: .whitespaces) }
                            .filter { !$0.isEmpty }

                        for line in lines {
                            let actionItem = ActionItem(
                                descriptionText: line,
                                priority: "Medium"
                            )
                            modelContext.insert(actionItem)
                        }

                        dismiss()
                    }
                    .disabled(!isValid)
                    .tint(Theme.primary)
                }
            }
        }
    }
}
