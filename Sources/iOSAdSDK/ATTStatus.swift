import Foundation

/// App Tracking Transparency authorization status.
/// Pass the value from `ATTrackingManager.trackingAuthorizationStatus` after the user responds to the ATT prompt.
public enum ATTStatus: String, Sendable {
    /// User has not been asked yet.
    case notDetermined
    /// Tracking is restricted (e.g. device setting).
    case restricted
    /// User denied tracking.
    case denied
    /// User authorized tracking.
    case authorized
}
