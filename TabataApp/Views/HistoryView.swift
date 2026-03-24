import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var showClearConfirm = false

    var body: some View {
        NavigationView {
            Group {
                if dataStore.history.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !dataStore.history.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            showClearConfirm = true
                        } label: {
                            Text("Clear")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .confirmationDialog("Clear all history?", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("Clear All", role: .destructive) {
                    dataStore.clearHistory()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 56))
                .foregroundColor(.secondary)
            Text("No Workouts Yet")
                .font(.title2.bold())
            Text("Completed workouts will appear here.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var historyList: some View {
        List {
            ForEach(groupedHistory, id: \.key) { group in
                Section(group.key) {
                    ForEach(group.sessions) { session in
                        SessionRow(session: session)
                    }
                }
            }
            .onDelete { _ in }
        }
    }

    private var groupedHistory: [SessionGroup] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        var groups: [String: [WorkoutSession]] = [:]
        for session in dataStore.history {
            let key = formatter.string(from: session.date)
            groups[key, default: []].append(session)
        }

        return groups.map { SessionGroup(key: $0.key, sessions: $0.value) }
            .sorted { $0.sessions.first!.date > $1.sessions.first!.date }
    }
}

struct SessionGroup {
    let key: String
    let sessions: [WorkoutSession]
}

struct SessionRow: View {
    let session: WorkoutSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: session.completed ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(session.completed ? .green : .orange)
                    VStack(alignment: .leading, spacing: 1) {
                        if let name = session.presetName {
                            Text(name)
                                .font(.headline)
                        }
                        Text(timeString(from: session.date))
                            .font(session.presetName != nil ? .subheadline : .headline)
                            .foregroundColor(session.presetName != nil ? .secondary : .primary)
                    }
                }

                Text("\(session.settings.workTime)s work / \(session.settings.restTime)s rest  ×  \(session.settings.cycles) cycles  ×  \(session.settings.sets) set\(session.settings.sets > 1 ? "s" : "")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(formatDurationInterval(session.duration))
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(.primary)
                Text("\(session.completedCycles)/\(session.totalCycles) cycles")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
