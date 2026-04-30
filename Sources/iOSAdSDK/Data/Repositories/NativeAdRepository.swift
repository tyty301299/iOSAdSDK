import Foundation

/// Data layer implementation of LoadNativeAdUseCaseProtocol. Validates config/placement/consent and loads via mock loader.
final class NativeAdRepository: LoadNativeAdUseCaseProtocol {

    private let loader: MockNativeLoader
    private var cache: [String: [NativeAdData]] = [:]
    private var isLoadingCache: [String: Bool] = [:]

    init(loader: MockNativeLoader = .shared) {
        self.loader = loader
    }

    func execute(
        placementId: String,
        isBannerVariant: Bool,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void
    ) {
        if let error = ConfigValidator.validate(placementId: placementId) {
            DispatchQueue.main.async { completion(.failure(error)) }
            return
        }
        
        let isAutoCache = placementId.lowercased().contains("autocache")
        
        if isAutoCache {
            if var cachedAds = cache[placementId], !cachedAds.isEmpty {
                let ad = cachedAds.removeFirst()
                cache[placementId] = cachedAds
                DispatchQueue.main.async { completion(.success(ad)) }
                prefetch(placementId: placementId, isBannerVariant: isBannerVariant)
                return
            }
        }
        
        loadFromNetwork(placementId: placementId, isBannerVariant: isBannerVariant) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async { completion(result) }
            if isAutoCache {
                self.prefetch(placementId: placementId, isBannerVariant: isBannerVariant)
            }
        }
    }
    
    private func prefetch(placementId: String, isBannerVariant: Bool) {
        guard isLoadingCache[placementId] != true else { return }
        // Keep max 2 ads in cache
        let currentCount = cache[placementId]?.count ?? 0
        guard currentCount < 2 else { return }
        
        isLoadingCache[placementId] = true
        loadFromNetwork(placementId: placementId, isBannerVariant: isBannerVariant) { [weak self] result in
            guard let self = self else { return }
            self.isLoadingCache[placementId] = false
            if case .success(let ad) = result {
                var currentCache = self.cache[placementId] ?? []
                currentCache.append(ad)
                self.cache[placementId] = currentCache
                // Try to fill up to 2
                self.prefetch(placementId: placementId, isBannerVariant: isBannerVariant)
            }
        }
    }
    
    private func loadFromNetwork(
        placementId: String,
        isBannerVariant: Bool,
        completion: @escaping (Result<NativeAdData, SDKAdError>) -> Void
    ) {
        let loadAction: (@escaping (Result<NativeAdData, SDKAdError>) -> Void) -> Void = isBannerVariant 
            ? { self.loader.loadNativeBanner(placementId: placementId, completion: $0) }
            : { self.loader.loadNative(placementId: placementId, completion: $0) }

        loadAction { result in
            completion(result)
        }
    }
}
