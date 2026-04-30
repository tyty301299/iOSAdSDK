import Foundation

/// Use case protocol for loading an in-stream video ad.
/// Implemented by Data layer (InStreamVideoAdRepository). Completion is called on main queue.
protocol LoadInStreamVideoAdUseCaseProtocol {
    func execute(
        placementId: String,
        completion: @escaping (Result<InStreamVideoAdPayload, SDKAdError>) -> Void
    )
}
