import Foundation

/// ViewModel for in-stream video ads. Calls use case and notifies via callbacks.
final class InStreamVideoAdViewModel {

    private let loadInStreamVideoAdUseCase: LoadInStreamVideoAdUseCaseProtocol
    private let onLoadSuccess: () -> Void
    private let onLoadFailure: (SDKAdError) -> Void

    private(set) var loadedPayload: InStreamVideoAdPayload?
    private(set) var isLoading = false

    init(
        loadInStreamVideoAdUseCase: LoadInStreamVideoAdUseCaseProtocol,
        onLoadSuccess: @escaping () -> Void,
        onLoadFailure: @escaping (SDKAdError) -> Void
    ) {
        self.loadInStreamVideoAdUseCase = loadInStreamVideoAdUseCase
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

        loadInStreamVideoAdUseCase.execute(placementId: placementId) { [weak self] result in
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

    func clearPayload() {
        loadedPayload = nil
    }
}
