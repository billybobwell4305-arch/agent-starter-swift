import AVFoundation
import LiveKit
import OSLog

/// Prepares the shared audio session for a LiveKit connection.
///
/// LiveContainer runs the app in Multitask mode next to an emulator. LiveKit's
/// automatic audio session management conflicts with the emulator there and
/// fails with `audio engine error return code -3001`. This helper turns off the
/// automatic configuration and configures the session manually, so LiveKit
/// shares the audio hardware with the emulator.
enum AudioSessionCoordinator {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.livekit.example.VoiceAssistant",
        category: "AudioSession"
    )

    /// Turns off LiveKit's automatic audio session configuration.
    ///
    /// Call this once at app startup, before the audio engine starts.
    static func disableAutomaticConfiguration() {
        #if os(iOS)
            AudioManager.shared.audioSession.isAutomaticConfigurationEnabled = false
            logger.info("LiveKit automatic audio session configuration disabled")
        #endif
    }

    /// Configures and activates the shared audio session before connecting.
    ///
    /// Errors are logged and do not stop the connection attempt. The session
    /// uses `.playAndRecord` with `.voiceChat` mode and mixes with other apps,
    /// so the emulator can keep playing audio.
    static func configureForConnection() {
        #if os(iOS)
            disableAutomaticConfiguration()

            let audioSession = AVAudioSession.sharedInstance()
            do {
                try audioSession.setCategory(
                    .playAndRecord,
                    mode: .voiceChat,
                    options: [.mixWithOthers, .defaultToSpeaker, .allowBluetooth]
                )
                try audioSession.setActive(true)
                logger.info("AVAudioSession configured: playAndRecord, voiceChat, active")
            } catch {
                let code = (error as NSError).code
                logger.error("Failed to configure AVAudioSession (error \(code)): \(error.localizedDescription, privacy: .public)")
            }
        #endif
    }
}
