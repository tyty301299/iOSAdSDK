import Foundation

/// Reward granted when the user completes a rewarded ad (e.g. amount of currency and type).
/// Passed to the delegate in `didRewardUser(reward:)`.
public struct Reward: Sendable {
    /// Reward amount (e.g. 10 coins).
    public let amount: Int
    /// Reward type identifier (e.g. "coin", "points").
    public let type: String

    /// Creates a reward with the given amount and type.
    /// - Parameters:
    ///   - amount: Numeric reward value (e.g. 10).
    ///   - type: Reward type string (e.g. "coin", "points").
    public init(amount: Int, type: String) {
        self.amount = amount
        self.type = type
    }
}
