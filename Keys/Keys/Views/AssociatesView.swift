import SwiftUI
import SwiftData

struct AssociatesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Associate.lastName) private var associates: [Associate]
    @State private var showingAddSheet = false
    @State private var searchText = ""

    private var filteredAssociates: [Associate] {
        if searchText.isEmpty { return associates }
        return associates.filter {
            $0.fullName.localizedCaseInsensitiveContains(searchText) ||
            $0.role.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredAssociates) { associate in
                    NavigationLink(value: associate) {
                        AssociateRow(associate: associate)
                    }
                }
                .onDelete(perform: deleteAssociates)
            }
            .overlay {
                if associates.isEmpty {
                    ContentUnavailableView {
                        Label("No Associates", systemImage: "person.3")
                    } description: {
                        Text("Add your first team member to get started.")
                    } actions: {
                        Button("Add Associate") { showingAddSheet = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.primary)
                    }
                }
            }
            .navigationTitle("Associates")
            .searchable(text: $searchText, prompt: "Search associates")
            .navigationDestination(for: Associate.self) { associate in
                AssociateDetailView(associate: associate)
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
                AddAssociateView()
            }
        }
    }

    private func deleteAssociates(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredAssociates[index])
        }
    }
}

struct AssociateRow: View {
    let associate: Associate

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Theme.primary.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(associate.firstName.prefix(1).uppercased() + associate.lastName.prefix(1).uppercased())
                        .font(.system(.callout, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(associate.fullName)
                    .font(.body.weight(.medium))
                Text(associate.role)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if !associate.escalations.isEmpty {
                    Text("\(associate.escalations.count) escalation\(associate.escalations.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if !associate.cadenceCalls.isEmpty {
                    Text("\(associate.cadenceCalls.count) call\(associate.cadenceCalls.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddAssociateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var role = ""

    var isValid: Bool {
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !role.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Required") {
                    TextField("First Name", text: $firstName)
                    TextField("Last Name", text: $lastName)
                    TextField("Role", text: $role)
                }
            }
            .navigationTitle("New Associate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let associate = Associate(
                            firstName: firstName.trimmingCharacters(in: .whitespaces),
                            lastName: lastName.trimmingCharacters(in: .whitespaces),
                            role: role.trimmingCharacters(in: .whitespaces)
                        )
                        modelContext.insert(associate)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .tint(Theme.primary)
                }
            }
        }
    }
}
