import Foundation

struct WorkoutSettings: Codable, Equatable {
    var prepareTime: Int = 10
    var workTime: Int = 20
    var restTime: Int = 10
    var cycles: Int = 8
    var sets: Int = 1
    var soundEnabled: Bool = true
    var vibrationEnabled: Bool = true
    var workSoundID: UInt32 = 1070
    var restSoundID: UInt32 = 1107
    var completeSoundID: UInt32 = 1322
    var countdownSoundID: UInt32 = 1106

    var totalWorkDuration: Int {
        sets * cycles * workTime
    }

    var totalDuration: Int {
        prepareTime + sets * cycles * (workTime + restTime)
    }
}

struct SoundOption: Identifiable {
    let id: UInt32
    let name: String
}

let availableSounds: [SoundOption] = [
    // Short & punchy — good for HIIT
    SoundOption(id: 1070, name: "BeepBeep"),
    SoundOption(id: 1106, name: "Short Double High"),
    SoundOption(id: 1107, name: "Short Low High"),
    SoundOption(id: 1108, name: "Short Double Low"),
    SoundOption(id: 1005, name: "Bubble"),
    SoundOption(id: 1110, name: "Ding"),
    SoundOption(id: 1103, name: "Long Low Short High"),
    SoundOption(id: 1304, name: "Strong Alert"),
    SoundOption(id: 1322, name: "Multi-tone Alert"),
    // Classic tones
    SoundOption(id: 1057, name: "Tock"),
    SoundOption(id: 1052, name: "Tick"),
    SoundOption(id: 1013, name: "Chime"),
    SoundOption(id: 1016, name: "Ping"),
    SoundOption(id: 1020, name: "Anticipate"),
    SoundOption(id: 1021, name: "Bloom"),
    SoundOption(id: 1022, name: "Calypso"),
    SoundOption(id: 1024, name: "Descent"),
    SoundOption(id: 1025, name: "Fanfare"),
    SoundOption(id: 1026, name: "Ladder"),
    SoundOption(id: 1028, name: "News Flash"),
    SoundOption(id: 1036, name: "Update"),
]
