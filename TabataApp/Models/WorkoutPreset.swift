import Foundation

struct WorkoutPreset: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var settings: WorkoutSettings
    var createdAt: Date = Date()
}
