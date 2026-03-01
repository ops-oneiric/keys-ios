import Foundation
import SwiftUI

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @AppStorage("notifyActionItemsDue") var notifyActionItemsDue: Bool = true
    @AppStorage("notifyActionItemsOverdue") var notifyActionItemsOverdue: Bool = true
    @AppStorage("notifyHighPriorityCreated") var notifyHighPriorityCreated: Bool = true
    @AppStorage("fontSizeOffset") var fontSizeOffset: Double = 0
    @AppStorage("appearanceMode") var appearanceMode: AppearanceMode = .system

    enum AppearanceMode: String, CaseIterable {
        case light = "Light"
        case dark = "Dark"
        case system = "System"

        var colorScheme: ColorScheme? {
            switch self {
            case .light: return .light
            case .dark: return .dark
            case .system: return nil
            }
        }
    }
}
