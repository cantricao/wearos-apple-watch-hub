import SwiftUI
import PulseFlowCore

struct VoiceNoteView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "mic.fill")
                .font(.title2)
                .foregroundStyle(viewModel.voiceState.isRecording ? PulseTheme.heartRate : PulseTheme.steps)
                .accessibilityHidden(true)

            Text(viewModel.voiceState.isRecording ? "\(viewModel.voiceState.durationSeconds)s" : "Voice Note")
                .font(.headline)
                .foregroundStyle(PulseTheme.textPrimary)

            Text(viewModel.voiceState.statusMessage)
                .font(.caption2)
                .foregroundStyle(PulseTheme.textMuted)
                .multilineTextAlignment(.center)

            Button(viewModel.voiceState.isRecording ? "Stop" : "Record") {
                viewModel.toggleVoiceRecording()
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.voiceState.isRecording ? PulseTheme.heartRate : PulseTheme.steps)
            .foregroundStyle(.black)

            if viewModel.voiceState.hasRecording && !viewModel.voiceState.isRecording {
                HStack(spacing: 8) {
                    Button(viewModel.voiceState.isPlaying ? "…" : "Play") {
                        viewModel.playVoiceRecording()
                    }
                    .buttonStyle(.bordered)
                    Button("Clear") {
                        viewModel.clearVoiceRecording()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(.horizontal, 8)
        .navigationTitle("Voice Note")
        .pulseContainerBackground(tint: PulseTheme.steps, oledTrueBlack: viewModel.oledTrueBlack)
    }
}
