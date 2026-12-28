import Foundation
import AVFoundation
import PulseFlowCore

/// Voice Note recorder/player using AVFoundation (parity with Wear OS VoiceNoteScreen).
/// Falls back cleanly to a simulated timer on Simulator environments without audio input.
final class VoiceNoteManager: NSObject, AVAudioPlayerDelegate {
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private let fileURL: URL

    var onStateChange: ((VoiceNoteState) -> Void)?
    private var currentState = VoiceNoteState()

    override init() {
        fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("pulseflow_memo.m4a")
        super.init()
    }

    func toggleRecording() {
        if currentState.isRecording {
            stopRecording()
            return
        }
        stopPlayback()

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 16_000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue
            ]
            let newRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
            if newRecorder.record() {
                recorder = newRecorder
                beginTimer(recording: true)
                return
            }
        } catch {
            // Fall through to simulated memo timer.
        }
        beginTimer(recording: true)
    }

    private func beginTimer(recording: Bool) {
        currentState = VoiceNoteState(
            isRecording: recording,
            isPlaying: false,
            hasRecording: false,
            durationSeconds: 0,
            statusMessage: "Recording…"
        )
        onStateChange?(currentState)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.currentState.durationSeconds += 1
            if self.currentState.durationSeconds >= 10 {
                self.stopRecording()
            } else {
                self.onStateChange?(self.currentState)
            }
        }
    }

    func stopRecording() {
        timer?.invalidate()
        timer = nil
        recorder?.stop()
        recorder = nil
        currentState.isRecording = false
        currentState.hasRecording = true
        currentState.statusMessage = "Ready to play (\(currentState.durationSeconds)s)"
        onStateChange?(currentState)
    }

    func play() {
        guard currentState.hasRecording, !currentState.isPlaying else { return }
        if FileManager.default.fileExists(atPath: fileURL.path),
           let newPlayer = try? AVAudioPlayer(contentsOf: fileURL) {
            player = newPlayer
            player?.delegate = self
            if newPlayer.play() {
                currentState.isPlaying = true
                currentState.statusMessage = "Playing memo…"
                onStateChange?(currentState)
                return
            }
        }

        currentState.isPlaying = true
        currentState.statusMessage = "Playing memo (sim)…"
        onStateChange?(currentState)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self else { return }
            self.currentState.isPlaying = false
            self.currentState.statusMessage = "Playback finished"
            self.onStateChange?(self.currentState)
        }
    }

    func clear() {
        timer?.invalidate()
        timer = nil
        recorder?.stop()
        recorder = nil
        stopPlayback()
        try? FileManager.default.removeItem(at: fileURL)
        currentState = VoiceNoteState()
        onStateChange?(currentState)
    }

    private func stopPlayback() {
        player?.stop()
        player = nil
        currentState.isPlaying = false
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        currentState.isPlaying = false
        currentState.statusMessage = "Playback finished"
        onStateChange?(currentState)
    }
}
