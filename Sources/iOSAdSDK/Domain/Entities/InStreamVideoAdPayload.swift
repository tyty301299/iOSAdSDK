import Foundation

/// Mock payload for in-stream video ads (pre-roll/mid-roll). No real video; used by MockInStreamVideoLoader.
struct InStreamVideoAdPayload {
    let videoURL: String
    /// Skip button becomes enabled after this many seconds.
    let skipAfterSeconds: TimeInterval
    /// Mock duration in seconds; after this the ad is considered complete (or use Complete button).
    let durationSeconds: TimeInterval

    static let `default` = InStreamVideoAdPayload(
        videoURL: "https://example.com/mock-instream-video.mp4",
        skipAfterSeconds: 5,
        durationSeconds: 10
    )
}
