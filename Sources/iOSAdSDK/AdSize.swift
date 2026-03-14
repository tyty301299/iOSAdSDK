import Foundation

/// Display ad size for the shared load pipeline. Used by mock loader to return the correct payload dimensions.
public enum AdSize {
    /// Standard banner 320×50.
    case banner
    /// MREC (Medium Rectangle) 300×250.
    case mrec
}
