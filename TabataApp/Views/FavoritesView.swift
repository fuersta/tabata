import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var editMode: EditMode = .inactive
    @State private var activePreset: WorkoutPreset? = nil

    var body: some View {
        NavigationView {
            Group {
                if dataStore.presets.isEmpty {
                    emptyState
                } else {
                    presetList
                }
            }
            .navigationTitle("Favorites")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
            .environment(\.editMode, $editMode)
            .fullScreenCover(item: $activePreset) { preset in
                TimerRunningView(settings: preset.settings, isPresented: Binding(
                    get: { activePreset != nil },
                    set: { if !$0 { activePreset = nil } }
                ), presetName: preset.name)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.slash")
                .font(.system(size: 56))
                .foregroundColor(.secondary)
            Text("No Favorites Yet")
                .font(.title2.bold())
            Text("Save your workout settings as a favorite using the \"Save as Favorite\" button on the Timer tab.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var presetList: some View {
        List {
            ForEach(dataStore.presets) { preset in
                HStack {
                    PresetRow(preset: preset)
                    Spacer()
                    if editMode == .inactive {
                        Button {
                            activePreset = preset
                        } label: {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.orange)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .contentShape(Rectangle())
            }
            .onDelete(perform: dataStore.deletePreset)
        }
    }
}

struct PresetRow: View {
    let preset: WorkoutPreset

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(preset.name)
                .font(.headline)

            HStack(spacing: 12) {
                settingBadge(icon: "bolt.fill", value: "\(preset.settings.workTime)s", color: .red)
                settingBadge(icon: "pause.fill", value: "\(preset.settings.restTime)s", color: .green)
                settingBadge(icon: "arrow.circlepath", value: "×\(preset.settings.cycles)", color: .blue)
                settingBadge(icon: "square.stack.3d.up.fill", value: "\(preset.settings.sets) set\(preset.settings.sets > 1 ? "s" : "")", color: .orange)
            }

            Text(formatDuration(preset.settings.totalDuration) + " total")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func settingBadge(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(color)
            Text(value)
                .font(.caption.monospacedDigit())
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .clipShape(Capsule())
    }
}
