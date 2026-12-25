import LiveKit
import SwiftUI

struct LocalPCSource: TokenSourceConfigurable {
    func fetch(_ options: TokenRequestOptions) async throws -> TokenSourceResponse {
        TokenSourceResponse(
            serverURL: URL(string: "ws://192.168.1.180:7880")!,
            participantToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ2aWRlbyI6eyJyb29tSm9pbiI6dHJ1ZSwicm9vbSI6InJvY2tldC1yb29tIiwiY2FuUHVibGlzaCI6dHJ1ZSwiY2FuU3Vic2NyaWJlIjp0cnVlLCJjYW5QdWJsaXNoRGF0YSI6dHJ1ZX0sInN1YiI6ImlwaG9uZTE2IiwiaXNzIjoiZGV2a2V5IiwibmJmIjoxNzk4MTkwMjUyLCJleHAiOjE4Mjk3MjYyNTJ9.GnPFlKceVxhzVb78kdLIecZaUJpJIefAOVImhxEt4XU"
        )
    }
}

@main
struct VoiceAgentApp: App {
    private let session: Session
    private let localMedia: LocalMedia
    private let audioOptions: AudioOptions

    init() {
        AudioSessionCoordinator.disableAutomaticConfiguration()

        session = Session(
            tokenSource: LocalPCSource(),
            options: SessionOptions(room: Room(roomOptions: RoomOptions(
                defaultScreenShareCaptureOptions: ScreenShareCaptureOptions(useBroadcastExtension: true)
            )))
        )
        localMedia = LocalMedia(session: session)
        audioOptions = AudioOptions(localMedia: localMedia)
    }

    var body: some Scene {
        WindowGroup {
            AppView()
                .environmentObject(session)
                .environmentObject(localMedia)
                .environmentObject(audioOptions)
                .environment(\.voiceEnabled, true)
                .environment(\.videoEnabled, true)
                .environment(\.textEnabled, true)
        }
    }
}
