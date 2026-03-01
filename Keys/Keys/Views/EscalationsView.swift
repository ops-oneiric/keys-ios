import SwiftUI
import SwiftData
import Charts

struct EscalationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Escalation.createdAt, order: .reverse) private var escalations: [Escalation]
    @State private var showingAddSheet = false
    @State private var sortBy: SortOption = .date
    @State private var filterStatus: String = "All"

    enum SortOption: String, CaseIterable {
        case date = "Date"
        case priority = "Priority"
        case status = "Status"
    }

    private var filteredAndSorted: [Escalation] {
        var result = escalations
        if filterStatus != "All" {
            result = result.filter { $0.status == filterStatus }
        }
        switch sortBy {
        case .date:
            break // already sorted by date from query
        case .priority:
            let order = ["High": 0, "Medium": 1, "Low": 2]
            result.sort { (order[$0.priority] ?? 3) < (order[$1.priority] ?? 3) }
        case .status:
            let order = ["Open": 0, "In Progress": 1, "Resolved": 2, "Closed": 3]
            result.sort { (order[$0.status] ?? 4) < (order[$1.status] ?? 4) }
        }
        return result
    }

    private var escalationFrequency: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        var grouped: [Date: Int] = [:]
        for escalation in escalations {
            let day = calendar.startOfDay(for: escalation.createdAt)
            grouped[day, default: 0] += 1
        }
        return grouped.map { (date: $0.key, count: $0.value) }
            .sorted { $0.date < $1.date }
    }

    private var averageResolutionDays: Double? {
        let resolved = escalations.compactMap { $0.resolutionTimeInDays }
        guard !resolved.isEmpty else { return nil }
        return resolved.reduce(0, +) / Double(resolved.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    metricsSection
                    chartSection
                    listSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Escalations")
            .navigationDestination(for: Escalation.self) { escalation in
                EscalationDetailView(escalation: escalation)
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
                AddEscalationView()
            }
        }
    }

    private var metricsSection: some View {
        HStack(spacing: 16) {
            MetricCard(
                title: "Total",
                value: "\(escalations.count)",
                icon: "number",
                color: Theme.primary
            )
            MetricCard(
                title: "Open",
                value: "\(escalations.filter { $0.status == "Open" }.count)",
                icon: "exclamationmark.circle",
                color: .red
            )
            MetricCard(
                title: "In Progress",
                value: "\(escalations.filter { $0.status == "In Progress" }.count)",
                icon: "arrow.triangle.2.circlepath",
                color: .orange
            )
            MetricCard(
                title: "Avg Resolution",
                value: averageResolutionDays.map { String(format: "%.1f days", $0) } ?? "N/A",
                icon: "clock",
                color: .green
            )
        }
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Escalation Frequency")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            if escalationFrequency.isEmpty {
                ContentUnavailableView {
                    Label("No Data", systemImage: "chart.bar")
                } description: {
                    Text("Escalation frequency will appear here once you add escalations.")
                }
                .frame(height: 200)
            } else {
                Chart(escalationFrequency, id: \.date) { entry in
                    BarMark(
                        x: .value("Date", entry.date, unit: .day),
                        y: .value("Count", entry.count)
                    )
                    .foregroundStyle(Theme.primary.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    }
                }
                .frame(height: 200)
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private var listSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Escalations")
                    .font(.headline)
                    .foregroundStyle(Theme.primary)

                Spacer()

                Picker("Sort", selection: $sortBy) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 260)

                Picker("Filter", selection: $filterStatus) {
                    Text("All").tag("All")
                    ForEach(Escalation.statuses, id: \.self) { status in
                        Text(status).tag(status)
                    }
                }
                .frame(maxWidth: 150)
            }

            if filteredAndSorted.isEmpty {
                ContentUnavailableView {
                    Label("No Escalations", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(filterStatus == "All" ? "Add your first escalation to track client issues." : "No escalations match the current filter.")
                }
                .frame(height: 120)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(filteredAndSorted) { escalation in
                        NavigationLink(value: escalation) {
                            EscalationRow(escalation: escalation)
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

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct EscalationRow: View {
    let escalation: Escalation

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Theme.priorityColor(escalation.priority))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(escalation.clientName)
                    .font(.body.weight(.medium))
                Text(escalation.associate?.fullName ?? "Unassigned")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(escalation.status)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.statusColor(escalation.status).opacity(0.15),
                            in: Capsule())
                .foregroundStyle(Theme.statusColor(escalation.status))

            Text(escalation.createdAt.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct AddEscalationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Associate.lastName) private var associates: [Associate]
    @State private var selectedAssociate: Associate?
    @State private var clientName = ""
    @State private var priority = "Medium"

    var isValid: Bool {
        selectedAssociate != nil &&
        !clientName.trimmingCharacters(in: .whitespaces).isEmpty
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

                    TextField("Client Name", text: $clientName)

                    Picker("Priority", selection: $priority) {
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
                }
            }
            .navigationTitle("New Escalation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let escalation = Escalation(
                            associate: selectedAssociate,
                            clientName: clientName.trimmingCharacters(in: .whitespaces),
                            priority: priority
                        )
                        modelContext.insert(escalation)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .tint(Theme.primary)
                }
            }
        }
    }
}
