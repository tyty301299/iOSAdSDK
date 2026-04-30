import Foundation

/// ViewModel for full-screen ads (interstitial, app open). Loads via use case and holds payload for show.
/// The Ad class (InterstitialAd, AppOpenAd) uses this and presents the VC when show(from:) is called.
final class FullScreenAdViewModel {

    private let loadFullScreenAdUseCase: LoadFullScreenAdUseCaseProtocol
    private let onLoadSuccess: () -> Void
    private let onLoadFailure: (SDKAdError) -> Void

    private(set) var loadedPayload: DisplayAdPayload?
    private(set) var isLoading = false

    init(
        loadFullScreenAdUseCase: LoadFullScreenAdUseCaseProtocol,
        onLoadSuccess: @escaping () -> Void,
        onLoadFailure: @escaping (SDKAdError) -> Void
    ) {
        self.loadFullScreenAdUseCase = loadFullScreenAdUseCase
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

        loadFullScreenAdUseCase.execute(placementId: placementId) { [weak self] result in
            guard let self = self, !hasResponded else { return }
            hasResponded = true
            timeoutWorkItem.cancel()
            self.isLoading = false
            switch result {
            case .success(let payload):
                self.loadedPayload = payload
                self.onLoadSuccess()
            case .failure(let error):
                self.onLoadFailure(error)
            }
        }
    }

    /// Clears loaded payload (e.g. after ad is dismissed). Call from the presenter's onDismissed.
    func clearPayload() {
        loadedPayload = nil
    }
}
