import Foundation

struct WorkoutSession: Codable, Identifiable {
    var id: UUID = UUID()
    var date: Date
    var settings: WorkoutSettings
    var completedCycles: Int
    var totalCycles: Int
    var duration: TimeInterval
    var completed: Bool
    var presetName: String? = nil
}
