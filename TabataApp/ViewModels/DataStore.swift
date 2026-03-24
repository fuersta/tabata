import Foundation
import Combine
import SwiftUI

class DataStore: ObservableObject {
    static let shared = DataStore()

    @Published var presets: [WorkoutPreset] = []
    @Published var history: [WorkoutSession] = []
    @Published var settings: WorkoutSettings = WorkoutSettings()

    private let presetsKey = "tabata_presets"
    private let historyKey = "tabata_history"
    private let settingsKey = "tabata_settings"

    private init() {
        load()
    }

    var settingsBinding: Binding<WorkoutSettings> {
        Binding(
            get: { self.settings },
            set: { newValue in
                self.settings = newValue
                self.saveSettings()
            }
        )
    }

    func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    func addPreset(_ preset: WorkoutPreset) {
        presets.append(preset)
        savePresets()
    }

    func deletePreset(at offsets: IndexSet) {
        presets.remove(atOffsets: offsets)
        savePresets()
    }

    func addSession(_ session: WorkoutSession) {
        history.insert(session, at: 0)
        if history.count > 200 {
            history = Array(history.prefix(200))
        }
        saveHistory()
    }

    func deleteHistory(at offsets: IndexSet) {
        history.remove(atOffsets: offsets)
        saveHistory()
    }

    func clearHistory() {
        history = []
        saveHistory()
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: presetsKey),
           let decoded = try? JSONDecoder().decode([WorkoutPreset].self, from: data) {
            presets = decoded
        }
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([WorkoutSession].self, from: data) {
            history = decoded
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(WorkoutSettings.self, from: data) {
            settings = decoded
        }
    }

    private func savePresets() {
        if let data = try? JSONEncoder().encode(presets) {
            UserDefaults.standard.set(data, forKey: presetsKey)
        }
    }

    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
}
