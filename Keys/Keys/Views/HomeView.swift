import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActionItem> { $0.priority == "High" && $0.status != "Completed" },
           sort: \ActionItem.createdAt, order: .reverse)
    private var highPriorityItems: [ActionItem]

    @Query(sort: \Escalation.updatedAt, order: .reverse)
    private var recentEscalations: [Escalation]

    @Query(sort: \CadenceCall.updatedAt, order: .reverse)
    private var recentCadenceCalls: [CadenceCall]

    @Query(sort: \Process.updatedAt, order: .reverse)
    private var recentProcesses: [Process]

    @State private var showingExportSheet = false
    @State private var showingDeleteConfirmation = false
    @State private var exportedFileURL: URL?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    highPrioritySection
                    recentUpdatesSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Home")
            .navigationDestination(for: ActionItem.self) { item in
                ActionItemDetailView(actionItem: item)
            }
            .navigationDestination(for: Escalation.self) { escalation in
                EscalationDetailView(escalation: escalation)
            }
            .navigationDestination(for: CadenceCall.self) { call in
                CadenceCallDetailView(cadenceCall: call)
            }
            .navigationDestination(for: Process.self) { process in
                ProcessDetailView(process: process)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            exportData()
                        } label: {
                            Label("Export All Data (JSON)", systemImage: "square.and.arrow.up")
                        }

                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "cylinder.split.1x2")
                            .foregroundStyle(Theme.primary)
                    }
                }
            }
            .alert("Delete All Data", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete Everything", role: .destructive) {
                    deleteAllData()
                }
            } message: {
                Text("This will permanently delete all associates, escalations, cadence calls, processes, and action items. This action cannot be undone.")
            }
            .sheet(isPresented: $showingExportSheet) {
                if let url = exportedFileURL {
                    ShareSheet(activityItems: [url])
                }
            }
        }
    }

    private var highPrioritySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("High-Priority Action Items", systemImage: "exclamationmark.circle.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            if highPriorityItems.isEmpty {
                ContentUnavailableView {
                    Label("No High-Priority Items", systemImage: "checkmark.circle")
                } description: {
                    Text("All high-priority action items are completed.")
                }
                .frame(height: 120)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(highPriorityItems.prefix(6)) { item in
                        NavigationLink(value: item) {
                            ActionItemCard(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private var recentUpdatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Recent Updates", systemImage: "clock.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            if recentEscalations.isEmpty && recentCadenceCalls.isEmpty && recentProcesses.isEmpty {
                ContentUnavailableView {
                    Label("No Recent Activity", systemImage: "tray")
                } description: {
                    Text("Activity from escalations, cadence calls, and processes will appear here.")
                }
                .frame(height: 120)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(recentEscalations.prefix(3)) { escalation in
                        NavigationLink(value: escalation) {
                            RecentUpdateRow(
                                icon: "exclamationmark.triangle.fill",
                                title: "Escalation: \(escalation.clientName)",
                                subtitle: "\(escalation.associate?.fullName ?? "Unassigned") — \(escalation.status)",
                                date: escalation.updatedAt,
                                color: Theme.statusColor(escalation.status)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(recentCadenceCalls.prefix(3)) { call in
                        NavigationLink(value: call) {
                            RecentUpdateRow(
                                icon: "phone.fill",
                                title: "Cadence Call: \(call.associate?.fullName ?? "Unknown")",
                                subtitle: call.notes.isEmpty ? "No notes" : String(call.notes.prefix(60)),
                                date: call.updatedAt,
                                color: Theme.primary
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(recentProcesses.prefix(3)) { process in
                        NavigationLink(value: process) {
                            RecentUpdateRow(
                                icon: "gearshape.fill",
                                title: "Process: \(process.name)",
                                subtitle: process.status,
                                date: process.updatedAt,
                                color: Theme.statusColor(process.status)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private func exportData() {
        do {
            let data = try DataExporter.exportAll(context: modelContext)
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("Keys-Export-\(Date().ISO8601Format()).json")
            try data.write(to: tempURL)
            exportedFileURL = tempURL
            showingExportSheet = true
        } catch {
            print("Export failed: \(error)")
        }
    }

    private func deleteAllData() {
        do {
            try DataExporter.deleteAll(context: modelContext)
        } catch {
            print("Delete failed: \(error)")
        }
    }
}

struct ActionItemCard: View {
    let item: ActionItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Circle()
                    .fill(Theme.priorityColor(item.priority))
                    .frame(width: 8, height: 8)
                Text(item.priority)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(item.status)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.statusColor(item.status).opacity(0.15),
                                in: Capsule())
                    .foregroundStyle(Theme.statusColor(item.status))
            }
            Text(item.descriptionText)
                .font(.subheadline)
                .lineLimit(2)
        }
        .padding(12)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct RecentUpdateRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let date: Date
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text(date, style: .relative)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
