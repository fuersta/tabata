import SwiftUI

struct TimerRunningView: View {
    @Binding var isPresented: Bool
    @StateObject private var viewModel: TimerViewModel
    @State private var showStopConfirm = false

    init(settings: WorkoutSettings, isPresented: Binding<Bool>, presetName: String? = nil) {
        _isPresented = isPresented
        _viewModel = StateObject(wrappedValue: TimerViewModel(settings: settings, presetName: presetName))
    }

    var body: some View {
        ZStack {
            viewModel.phaseBackground
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: viewModel.phase)

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.top, 20)

                Spacer()

                // Phase label
                Text(viewModel.phaseLabel)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.bottom, 24)
                    .animation(.easeInOut, value: viewModel.phase)

                // Circular timer
                circularTimer

                Spacer()

                // Controls
                controlButtons
                    .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.start()
        }
        .onChange(of: viewModel.phase) { newPhase in
            if newPhase == .completed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    isPresented = false
                }
            }
        }
        .confirmationDialog("Stop Workout?", isPresented: $showStopConfirm, titleVisibility: .visible) {
            Button("Stop", role: .destructive) {
                viewModel.stop()
                isPresented = false
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var headerView: some View {
        VStack(spacing: 6) {
            if viewModel.phase == .completed {
                Text("Workout Complete!")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.9))
            } else if viewModel.phase == .prepare {
                Text("Get ready...")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.9))
            } else {
                HStack(spacing: 16) {
                    Label("Set \(viewModel.currentSet)/\(viewModel.settings.sets)", systemImage: "square.stack.3d.up.fill")
                    Text("•")
                    Label("Cycle \(viewModel.currentCycle)/\(viewModel.settings.cycles)", systemImage: "arrow.circlepath")
                }
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))
            }
        }
    }

    private var circularTimer: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 18)

            // Progress arc
            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(
                    Color.white,
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.5), value: viewModel.progress)

            // Time display
            VStack(spacing: 2) {
                if viewModel.phase == .completed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 70, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(viewModel.timeRemaining)")
                        .font(.system(size: 88, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .monospacedDigit()
                        .frame(minWidth: 180)
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText(countsDown: true))
                        .animation(.easeInOut(duration: 0.2), value: viewModel.timeRemaining)
                    Text("seconds")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .frame(width: 270, height: 270)
    }

    private var controlButtons: some View {
        HStack(spacing: 32) {
            if viewModel.phase != .completed {
                // Stop button
                Button {
                    showStopConfirm = true
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Circle())
                }

                // Pause/Resume button
                Button {
                    viewModel.togglePause()
                } label: {
                    Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 76, height: 76)
                        .background(Color.white.opacity(0.25))
                        .clipShape(Circle())
                }
            } else {
                Button {
                    isPresented = false
                } label: {
                    Text("Done")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(Color.white.opacity(0.25))
                        .clipShape(Capsule())
                }
            }
        }
    }
}
