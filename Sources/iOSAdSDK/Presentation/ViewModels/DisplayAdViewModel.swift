import Foundation

/// ViewModel for display ads (banner, MREC, adaptive, sticky). Calls use case and notifies via callbacks.
/// Views hold this and pass onLoadSuccess/onLoadFailure that invoke their delegate.
final class DisplayAdViewModel {

    private let loadDisplayAdUseCase: LoadDisplayAdUseCaseProtocol
    private let size: AdSize
    private let onLoadSuccess: () -> Void
    private let onLoadFailure: (SDKAdError) -> Void

    private(set) var loadedPayload: DisplayAdPayload?
    private(set) var isLoading = false

    var hasLoadedPayload: Bool { loadedPayload != nil }

    init(
        loadDisplayAdUseCase: LoadDisplayAdUseCaseProtocol,
        size: AdSize,
        onLoadSuccess: @escaping () -> Void,
        onLoadFailure: @escaping (SDKAdError) -> Void
    ) {
        self.loadDisplayAdUseCase = loadDisplayAdUseCase
        self.size = size
        self.onLoadSuccess = onLoadSuccess
        self.onLoadFailure = onLoadFailure
    }

    func load(placementId: String) {
        guard !isLoading else { return }
        isLoading = true
        loadDisplayAdUseCase.execute(placementId: placementId, size: size) { [weak self] result in
            guard let self = self else { return }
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
}
