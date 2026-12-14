import AVFoundation

/// Speaks guidance with `AVSpeechSynthesizer` in the app language (not the device's).
/// The audio session is `.ambient`: speech mixes with the user's music instead of
/// stopping it, and the silent switch mutes it.
final class VoiceGuide {
    private let synthesizer = AVSpeechSynthesizer()
    private var isSessionConfigured = false

    /// Speaks `text`, cutting off whatever is still being said (guidance is only
    /// useful while current).
    func speak(_ text: String, voiceLanguage: String) {
        configureSessionIfNeeded()
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: voiceLanguage)
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    private func configureSessionIfNeeded() {
        guard !isSessionConfigured else { return }
        isSessionConfigured = true
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .voicePrompt, options: [.mixWithOthers])
        try? session.setActive(true)
    }
}
