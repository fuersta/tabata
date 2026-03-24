import SwiftUI

struct TimerView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var showRunning = false
    @State private var showSavePreset = false
    @State private var presetName = ""

    private var settings: Binding<WorkoutSettings> { dataStore.settingsBinding }

    var body: some View {
        NavigationView {
            Form {
                timingSection
                optionsSection
                summarySection
                startSection
            }
            .navigationTitle("Tabata Timer")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        presetName = ""
                        showSavePreset = true
                    } label: {
                        Image(systemName: "star")
                    }
                }
            }
            .fullScreenCover(isPresented: $showRunning) {
                TimerRunningView(settings: dataStore.settings, isPresented: $showRunning)
            }
            .alert("Save as Favorite", isPresented: $showSavePreset) {
                TextField("Name (e.g. HIIT Workout)", text: $presetName)
                Button("Save") {
                    guard !presetName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    let preset = WorkoutPreset(name: presetName.trimmingCharacters(in: .whitespaces), settings: dataStore.settings)
                    dataStore.addPreset(preset)
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var timingSection: some View {
        Section("Timing") {
            TimerStepperRow(label: "Prepare", value: settings.prepareTime, range: 0...60, step: 5)
            TimerStepperRow(label: "Work", value: settings.workTime, range: 5...300, step: 5)
            TimerStepperRow(label: "Rest", value: settings.restTime, range: 0...300, step: 5)
            CountStepperRow(label: "Cycles", value: settings.cycles, range: 1...50)
            CountStepperRow(label: "Sets", value: settings.sets, range: 1...20)
        }
    }

    private var optionsSection: some View {
        Section("Options") {
            Toggle(isOn: settings.soundEnabled) {
                Label("Sound", systemImage: "speaker.wave.2.fill")
            }
            Toggle(isOn: settings.vibrationEnabled) {
                Label("Vibration", systemImage: "iphone.radiowaves.left.and.right")
            }
            NavigationLink {
                SoundSettingsView(settings: settings)
            } label: {
                Label("Sound Settings", systemImage: "music.note.list")
            }
        }
    }

    private var summarySection: some View {
        Section {
            HStack {
                Label("Total Duration", systemImage: "clock")
                Spacer()
                Text(formatDuration(dataStore.settings.totalDuration))
                    .foregroundColor(.secondary)
            }
            HStack {
                Label("Total Work", systemImage: "bolt.fill")
                Spacer()
                Text(formatDuration(dataStore.settings.totalWorkDuration))
                    .foregroundColor(.secondary)
            }
        }
    }

    private var startSection: some View {
        Section {
            Button {
                showRunning = true
            } label: {
                HStack {
                    Spacer()
                    Image(systemName: "play.fill")
                    Text("Start")
                        .fontWeight(.semibold)
                    Spacer()
                }
            }
            .foregroundColor(.white)
            .listRowBackground(Color.orange)

        }
    }
}

// MARK: - Helper Row Views

struct TimerStepperRow: View {
    let label: String
    var value: Binding<Int>
    let range: ClosedRange<Int>
    let step: Int

    var body: some View {
        Stepper(value: value, in: range, step: step) {
            HStack {
                Text(label)
                Spacer()
                Text(formatTime(value.wrappedValue))
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
        }
    }
}

struct CountStepperRow: View {
    let label: String
    var value: Binding<Int>
    let range: ClosedRange<Int>

    var body: some View {
        Stepper(value: value, in: range) {
            HStack {
                Text(label)
                Spacer()
                Text("\(value.wrappedValue)")
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
        }
    }
}

// MARK: - Formatting Helpers

func formatTime(_ seconds: Int) -> String {
    if seconds == 0 { return "0 s" }
    if seconds < 60 { return "\(seconds) s" }
    let m = seconds / 60
    let s = seconds % 60
    return s == 0 ? "\(m) min" : "\(m):\(String(format: "%02d", s)) min"
}

func formatDuration(_ seconds: Int) -> String {
    let m = seconds / 60
    let s = seconds % 60
    if m == 0 { return "\(s)s" }
    return "\(m):\(String(format: "%02d", s))"
}

func formatDurationInterval(_ interval: TimeInterval) -> String {
    let total = Int(interval)
    let m = total / 60
    let s = total % 60
    if m == 0 { return "\(s)s" }
    return "\(m):\(String(format: "%02d", s))"
}
