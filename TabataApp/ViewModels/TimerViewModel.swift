import Foundation
import Combine
import SwiftUI
import AudioToolbox
import UIKit

enum TimerPhase: Equatable {
    case idle
    case prepare
    case work
    case rest
    case completed
}

class TimerViewModel: ObservableObject {
    @Published var phase: TimerPhase = .idle
    @Published var timeRemaining: Int = 0
    @Published var totalPhaseTime: Int = 0
    @Published var currentCycle: Int = 0
    @Published var currentSet: Int = 0
    @Published var isPaused: Bool = false

    let settings: WorkoutSettings
    let presetName: String?
    private var timer: Timer?
    private var workoutStartDate: Date?
    private var completedWorkIntervals: Int = 0

    init(settings: WorkoutSettings, presetName: String? = nil) {
        self.settings = settings
        self.presetName = presetName
    }

    var progress: Double {
        guard totalPhaseTime > 0 else { return 1.0 }
        return Double(timeRemaining) / Double(totalPhaseTime)
    }

    var phaseLabel: String {
        switch phase {
        case .idle: return "Ready"
        case .prepare: return "Get Ready"
        case .work: return "Work!"
        case .rest: return "Rest"
        case .completed: return "Done!"
        }
    }

    var phaseColor: Color {
        switch phase {
        case .idle: return .gray
        case .prepare: return .orange
        case .work: return Color(red: 0.95, green: 0.2, blue: 0.2)
        case .rest: return Color(red: 0.2, green: 0.75, blue: 0.4)
        case .completed: return Color(red: 0.2, green: 0.5, blue: 1.0)
        }
    }

    var phaseBackground: Color {
        switch phase {
        case .idle: return Color(UIColor.systemBackground)
        case .prepare: return Color(red: 0.9, green: 0.5, blue: 0.0)
        case .work: return Color(red: 0.8, green: 0.1, blue: 0.1)
        case .rest: return Color(red: 0.1, green: 0.6, blue: 0.3)
        case .completed: return Color(red: 0.1, green: 0.4, blue: 0.9)
        }
    }

    func start() {
        workoutStartDate = Date()
        UIApplication.shared.isIdleTimerDisabled = true
        currentSet = 1
        currentCycle = 0
        completedWorkIntervals = 0
        enterPhase(.prepare)
        scheduleTimer()
    }

    func togglePause() {
        if isPaused {
            isPaused = false
            scheduleTimer()
        } else {
            isPaused = true
            timer?.invalidate()
            timer = nil
        }
    }

    func stop() {
        saveSession(completed: false)
        cleanup()
    }

    private func enterPhase(_ newPhase: TimerPhase) {
        phase = newPhase
        switch newPhase {
        case .prepare:
            totalPhaseTime = settings.prepareTime > 0 ? settings.prepareTime : 1
            timeRemaining = settings.prepareTime
            if settings.prepareTime == 0 {
                // Skip prepare
                DispatchQueue.main.async { self.advance() }
                return
            }
            playSound(settings.workSoundID)
        case .work:
            totalPhaseTime = settings.workTime
            timeRemaining = settings.workTime
            playSound(settings.workSoundID)
            vibrate(.heavy)
        case .rest:
            totalPhaseTime = settings.restTime > 0 ? settings.restTime : 1
            timeRemaining = settings.restTime
            if settings.restTime == 0 {
                DispatchQueue.main.async { self.advance() }
                return
            }
            playSound(settings.restSoundID)
            vibrate(.medium)
        case .completed:
            totalPhaseTime = 1
            timeRemaining = 0
            playSound(settings.completeSoundID)
            vibrate(.heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.cleanup()
                self.saveSession(completed: true)
            }
        case .idle:
            break
        }
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        guard !isPaused else { return }
        if timeRemaining > 1 {
            timeRemaining -= 1
            if timeRemaining <= 3 {
                playCountdownBeep()
            }
        } else {
            advance()
        }
    }

    private func advance() {
        switch phase {
        case .prepare:
            currentCycle = 1
            enterPhase(.work)

        case .work:
            completedWorkIntervals += 1
            let isLastCycleOfSet = currentCycle >= settings.cycles
            let isLastSet = currentSet >= settings.sets
            if isLastCycleOfSet && isLastSet {
                timer?.invalidate()
                timer = nil
                enterPhase(.completed)
            } else {
                enterPhase(.rest)
            }

        case .rest:
            if currentCycle >= settings.cycles {
                currentSet += 1
                currentCycle = 1
            } else {
                currentCycle += 1
            }
            enterPhase(.work)

        case .completed, .idle:
            break
        }
    }

    private func cleanup() {
        timer?.invalidate()
        timer = nil
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func saveSession(completed: Bool) {
        guard let start = workoutStartDate, completedWorkIntervals > 0 || completed else { return }
        let duration = Date().timeIntervalSince(start)
        let session = WorkoutSession(
            date: start,
            settings: settings,
            completedCycles: completedWorkIntervals,
            totalCycles: settings.sets * settings.cycles,
            duration: duration,
            completed: completed,
            presetName: presetName
        )
        DataStore.shared.addSession(session)
        workoutStartDate = nil
    }

    private func playSound(_ soundID: UInt32) {
        guard settings.soundEnabled else { return }
        AudioServicesPlaySystemSound(soundID)
    }

    private func playCountdownBeep() {
        guard settings.soundEnabled else { return }
        AudioServicesPlaySystemSound(settings.countdownSoundID)
    }

    private func vibrate(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard settings.vibrationEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    deinit {
        timer?.invalidate()
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
