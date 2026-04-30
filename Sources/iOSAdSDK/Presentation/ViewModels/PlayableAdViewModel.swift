import Foundation

/// ViewModel for playable ads. Calls use case and notifies via callbacks.
final class PlayableAdViewModel {

    private let loadPlayableAdUseCase: LoadPlayableAdUseCaseProtocol
    private let onLoadSuccess: (URL) -> Void
    private let onLoadFailure: (SDKAdError) -> Void

    private(set) var loadedURL: URL?
    private(set) var isLoading = false

    init(
        loadPlayableAdUseCase: LoadPlayableAdUseCaseProtocol,
        onLoadSuccess: @escaping (URL) -> Void,
        onLoadFailure: @escaping (SDKAdError) -> Void
    ) {
        self.loadPlayableAdUseCase = loadPlayableAdUseCase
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

        loadPlayableAdUseCase.execute(placementId: placementId) { [weak self] result in
            guard let self = self, !hasResponded else { return }
            hasResponded = true
            timeoutWorkItem.cancel()
            self.isLoading = false
            switch result {
            case .success(let url):
                self.loadedURL = url
                self.onLoadSuccess(url)
            case .failure(let error):
                self.onLoadFailure(error)
            }
        }
    }

    func clearURL() {
        loadedURL = nil
    }
}
