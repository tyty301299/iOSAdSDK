import Foundation

/// Shared validation and load pipeline for native ads (full native and native banner).
/// Same validation as Data layer (ConfigValidator): config, placement, consent; then loads via MockNativeLoader.
enum NativePipeline {
    /// Validates config, placement, and consent; then loads full native via mock loader. Completion on main queue.
    static func validateAndLoadNative(
        placementId: String,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void
    ) {
        validateThenLoad(placementId: placementId, completion: completion) { loaderCompletion in
            MockNativeLoader.shared.loadNative(placementId: placementId, completion: loaderCompletion)
        }
    }

    /// Validates config, placement, and consent; then loads native banner via mock loader. Completion on main queue.
    static func validateAndLoadNativeBanner(
        placementId: String,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void
    ) {
        validateThenLoad(placementId: placementId, completion: completion) { loaderCompletion in
            MockNativeLoader.shared.loadNativeBanner(placementId: placementId, completion: loaderCompletion)
        }
    }

    private static func validateThenLoad(
        placementId: String,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void,
        load: @escaping (@escaping (Result<NativeAdData, SDKAdError>) -> Void) -> Void
    ) {
        guard let config = SDK.current else {
            DispatchQueue.main.async { completion(.failure(.configMissing)) }
            return
        }
        guard config.placementIds.contains(placementId) else {
            DispatchQueue.main.async { completion(.failure(.invalidPlacement)) }
            return
        }
        guard config.canRequestPersonalizedAds else {
            DispatchQueue.main.async { completion(.failure(.consentRequired)) }
            return
        }
        load { result in
            DispatchQueue.main.async { completion(result) }
        }
    }
}
