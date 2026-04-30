import Foundation

public protocol CheckPrivacyUseCaseProtocol: Sendable {
    func execute(from viewController: AnyObject?, completion: @escaping (Bool) -> Void)
}
