import Foundation

/// ViewModel for native ads (full native and native banner). Calls use case and notifies via callbacks.
final class NativeAdViewModel {

    private let loadNativeAdUseCase: LoadNativeAdUseCaseProtocol
    private let isBannerVariant: Bool
    private let onLoadSuccess: (NativeAdData) -> Void
    private let onLoadFailure: (SDKAdError) -> Void

    private(set) var loadedData: NativeAdData?
    private(set) var isLoading = false

    init(
        loadNativeAdUseCase: LoadNativeAdUseCaseProtocol,
        isBannerVariant: Bool,
        onLoadSuccess: @escaping (NativeAdData) -> Void,
        onLoadFailure: @escaping (SDKAdError) -> Void
    ) {
        self.loadNativeAdUseCase = loadNativeAdUseCase
        self.isBannerVariant = isBannerVariant
        self.onLoadSuccess = onLoadSuccess
        self.onLoadFailure = onLoadFailure
    }

    func load(placementId: String) {
        guard !isLoading else { return }
        isLoading = true
        
        var hasResponded = false
        let timeoutWorkItem = DispatchWorkItem { [weak self] in
            guard let self = self, !hasResponded else { return }
            hasResponded = true
            self.isLoading = false
            self.onLoadFailure(.timeout)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeoutWorkItem)

        loadNativeAdUseCase.execute(placementId: placementId, isBannerVariant: isBannerVariant) { [weak self] result in
            guard let self = self, !hasResponded else { return }
            hasResponded = true
            timeoutWorkItem.cancel()
            self.isLoading = false
            switch result {
            case .success(let data):
                self.loadedData = data
                self.onLoadSuccess(data)
            case .failure(let error):
                self.onLoadFailure(error)
            }
        }
    }
}
