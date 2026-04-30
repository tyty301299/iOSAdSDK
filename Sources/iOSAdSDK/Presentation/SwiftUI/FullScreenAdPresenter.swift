import SwiftUI

#if canImport(SwiftUI)
@available(iOS 13.0, *)
struct FullScreenAdPresenter: UIViewControllerRepresentable {
    
    @Binding var isPresented: Bool
    let placementId: String
    let adType: AdType
    var onDismiss: (() -> Void)?
    var onReward: ((Reward) -> Void)?
    
    enum AdType {
        case interstitial
        case rewarded
        case appOpen
    }
    
    func makeUIViewController(context: Context) -> AdPresenterViewController {
        let vc = AdPresenterViewController()
        vc.view.backgroundColor = .clear
        return vc
    }
    
    func updateUIViewController(_ uiViewController: AdPresenterViewController, context: Context) {
        if isPresented && !context.coordinator.isShowingAd {
            context.coordinator.showAd(from: uiViewController)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, InterstitialAdDelegate, RewardedAdDelegate, AppOpenAdDelegate {
        var parent: FullScreenAdPresenter
        var isShowingAd = false
        
        var interstitialAd: InterstitialAdProtocol?
        var rewardedAd: RewardedAd?
        
        init(_ parent: FullScreenAdPresenter) {
            self.parent = parent
        }
        
        func showAd(from vc: UIViewController) {
            isShowingAd = true
            
            switch parent.adType {
            case .interstitial:
                interstitialAd = SDK.makeInterstitialAd()
                interstitialAd?.delegate = self
                interstitialAd?.load(placementId: parent.placementId)
                
            case .rewarded:
                rewardedAd = RewardedAd()
                rewardedAd?.delegate = self
                rewardedAd?.load(placementId: parent.placementId)
                
            case .appOpen:
                AppOpenAd.shared.delegate = self
                AppOpenAd.shared.load(placementId: parent.placementId)
            }
        }
        
        // MARK: - Handlers
        private func handleDismiss() {
            isShowingAd = false
            parent.isPresented = false
            parent.onDismiss?()
            
            interstitialAd = nil
            rewardedAd = nil
        }
        
        // MARK: - Interstitial Delegate
        func interstitialAdDidLoad(_ ad: InterstitialAdProtocol) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                ad.show(from: rootVC)
            }
        }
        func interstitialAd(_ ad: InterstitialAdProtocol, didFailWithError error: SDKAdError) { handleDismiss() }
        func interstitialAdDidShow(_ ad: InterstitialAdProtocol) {}
        func interstitialAdDidDismiss(_ ad: InterstitialAdProtocol) { handleDismiss() }
        func interstitialAdDidReceiveClick(_ ad: InterstitialAdProtocol) {}
        
        // MARK: - Rewarded Delegate
        func rewardedAdDidLoad(_ ad: RewardedAd) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                ad.show(from: rootVC)
            }
        }
        func rewardedAd(_ ad: RewardedAd, didFailWithError error: SDKAdError) { handleDismiss() }
        func rewardedAdDidShow(_ ad: RewardedAd) {}
        func rewardedAdDidDismiss(_ ad: RewardedAd) { handleDismiss() }
        func rewardedAd(_ ad: RewardedAd, didRewardUser reward: Reward) { parent.onReward?(reward) }
        
        // MARK: - AppOpen Delegate
        func appOpenAdDidLoad(_ ad: AppOpenAd) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                ad.checkAndShowIfNeeded(from: rootVC)
            }
        }
        func appOpenAd(_ ad: AppOpenAd, didFailWithError error: SDKAdError) { handleDismiss() }
        func appOpenAdDidShow(_ ad: AppOpenAd) {}
        func appOpenAdDidDismiss(_ ad: AppOpenAd) { handleDismiss() }
        func appOpenAdDidReceiveClick(_ ad: AppOpenAd) {}
    }
}

@available(iOS 13.0, *)
class AdPresenterViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.isUserInteractionEnabled = false
    }
}
#endif
