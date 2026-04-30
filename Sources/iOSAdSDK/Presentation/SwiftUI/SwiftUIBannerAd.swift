import SwiftUI

#if canImport(SwiftUI)
@available(iOS 13.0, *)
public struct SwiftUIBannerAd: UIViewRepresentable {
    
    let placementId: String
    var onAdLoaded: (() -> Void)?
    var onAdFailed: ((SDKAdError) -> Void)?
    var onAdClicked: (() -> Void)?
    
    public init(
        placementId: String,
        onAdLoaded: (() -> Void)? = nil,
        onAdFailed: ((SDKAdError) -> Void)? = nil,
        onAdClicked: (() -> Void)? = nil
    ) {
        self.placementId = placementId
        self.onAdLoaded = onAdLoaded
        self.onAdFailed = onAdFailed
        self.onAdClicked = onAdClicked
    }
    
    public func makeUIView(context: Context) -> BannerAdView {
        let bannerView = BannerAdView(frame: .zero)
        bannerView.delegate = context.coordinator
        bannerView.load(placementId: placementId)
        return bannerView
    }
    
    public func updateUIView(_ uiView: BannerAdView, context: Context) {
        // Handle updates if placementId changes, though usually it's static
    }
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public class Coordinator: NSObject, BannerAdDelegate {
        var parent: SwiftUIBannerAd
        
        init(_ parent: SwiftUIBannerAd) {
            self.parent = parent
        }
        
        public func bannerAdDidLoad(_ bannerAd: BannerAdView) {
            parent.onAdLoaded?()
        }
        
        public func bannerAd(_ bannerAd: BannerAdView, didFailWithError error: SDKAdError) {
            parent.onAdFailed?(error)
        }
        
        public func bannerAdDidReceiveClick(_ bannerAd: BannerAdView) {
            parent.onAdClicked?()
        }
    }
}
#endif
