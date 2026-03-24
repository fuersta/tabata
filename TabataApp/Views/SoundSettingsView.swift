import SwiftUI
import AudioToolbox

struct SoundSettingsView: View {
    @Binding var settings: WorkoutSettings

    var body: some View {
        Form {
            Section {
                Text("Tap a sound name to preview it.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            Section("Work Phase") {
                SoundPickerRow(
                    label: "Work Start Sound",
                    selectedID: $settings.workSoundID,
                    options: availableSounds
                )
            }

            Section("Rest Phase") {
                SoundPickerRow(
                    label: "Rest Start Sound",
                    selectedID: $settings.restSoundID,
                    options: availableSounds
                )
            }

            Section("Countdown") {
                SoundPickerRow(
                    label: "Countdown Beep",
                    selectedID: $settings.countdownSoundID,
                    options: availableSounds
                )
            }

            Section("Completion") {
                SoundPickerRow(
                    label: "Workout Complete",
                    selectedID: $settings.completeSoundID,
                    options: availableSounds
                )
            }
        }
        .navigationTitle("Sound Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SoundPickerRow: View {
    let label: String
    @Binding var selectedID: UInt32
    let options: [SoundOption]

    var selectedName: String {
        options.first { $0.id == selectedID }?.name ?? "Unknown"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(options) { option in
                        Button {
                            selectedID = option.id
                            AudioServicesPlaySystemSound(option.id)
                        } label: {
                            HStack(spacing: 4) {
                                if option.id == selectedID {
                                    Image(systemName: "checkmark")
                                        .font(.caption.bold())
                                }
                                Text(option.name)
                                    .font(.subheadline)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(option.id == selectedID ? Color.accentColor : Color(UIColor.secondarySystemGroupedBackground))
                            .foregroundColor(option.id == selectedID ? .white : .primary)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(option.id == selectedID ? Color.clear : Color(UIColor.separator), lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.vertical, 4)
    }
}
