import SwiftUI

#if canImport(SwiftUI)
@available(iOS 13.0, *)
public extension View {
    
    /// Hiển thị quảng cáo Interstitial toàn màn hình khi `isPresented` thành true.
    func showInterstitialAd(
        isPresented: Binding<Bool>,
        placementId: String,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        self.background(
            FullScreenAdPresenter(
                isPresented: isPresented,
                placementId: placementId,
                adType: .interstitial,
                onDismiss: onDismiss
            )
        )
    }
    
    /// Hiển thị quảng cáo Rewarded toàn màn hình khi `isPresented` thành true.
    func showRewardedAd(
        isPresented: Binding<Bool>,
        placementId: String,
        onDismiss: (() -> Void)? = nil,
        onReward: ((Reward) -> Void)? = nil
    ) -> some View {
        self.background(
            FullScreenAdPresenter(
                isPresented: isPresented,
                placementId: placementId,
                adType: .rewarded,
                onDismiss: onDismiss,
                onReward: onReward
            )
        )
    }
    
    /// Hiển thị quảng cáo AppOpen khi `isPresented` thành true.
    func showAppOpenAd(
        isPresented: Binding<Bool>,
        placementId: String,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        self.background(
            FullScreenAdPresenter(
                isPresented: isPresented,
                placementId: placementId,
                adType: .appOpen,
                onDismiss: onDismiss
            )
        )
    }
}
#endif
