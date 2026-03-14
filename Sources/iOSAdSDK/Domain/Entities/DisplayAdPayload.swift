import Foundation

/// Domain entity for display and full-screen ad payloads. Used by use cases and presentation layer.
/// Data layer maps from loader-specific types (e.g. MockAdPayload) to this type.
struct DisplayAdPayload {
    let imageURL: String
    let clickURL: String
    let width: Int
    let height: Int
}
