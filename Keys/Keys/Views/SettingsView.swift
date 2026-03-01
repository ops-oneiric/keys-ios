import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $settings.notifyActionItemsDue) {
                        Label("Due Soon Reminders", systemImage: "bell.badge")
                    }
                    Toggle(isOn: $settings.notifyActionItemsOverdue) {
                        Label("Overdue Alerts", systemImage: "bell.and.waves.left.and.right")
                    }
                    Toggle(isOn: $settings.notifyHighPriorityCreated) {
                        Label("High-Priority Created", systemImage: "exclamationmark.bell")
                    }
                } header: {
                    Text("Action Item Notifications")
                } footer: {
                    Text("Notifications will appear as local alerts when the app is in the background.")
                }

                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Font Size")
                            Spacer()
                            Text(fontSizeLabel)
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $settings.fontSizeOffset, in: -4...8, step: 1) {
                            Text("Font Size")
                        } minimumValueLabel: {
                            Text("A")
                                .font(.caption2)
                        } maximumValueLabel: {
                            Text("A")
                                .font(.title3)
                        }
                        .tint(Theme.primary)

                        Text("The quick brown fox jumps over the lazy dog.")
                            .font(.system(size: 15 + settings.fontSizeOffset))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 4)
                    }
                } header: {
                    Text("Display")
                } footer: {
                    Text("Adjusts the base font size throughout the app.")
                }

                Section("Appearance") {
                    Picker("Color Mode", selection: $settings.appearanceMode) {
                        ForEach(AppSettings.AppearanceMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("App", value: "Keys — Team Management")
                }
            }
            .navigationTitle("Settings")
        }
    }

    private var fontSizeLabel: String {
        let offset = Int(settings.fontSizeOffset)
        if offset == 0 { return "Default" }
        if offset > 0 { return "+\(offset)" }
        return "\(offset)"
    }
}
