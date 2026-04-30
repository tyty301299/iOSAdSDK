import SwiftUI

#if canImport(SwiftUI)
@available(iOS 13.0, *)
public struct SwiftUIMRECAd: UIViewRepresentable {
    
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
    
    public func makeUIView(context: Context) -> MRECAdView {
        let mrecView = MRECAdView(frame: .zero)
        mrecView.delegate = context.coordinator
        mrecView.load(placementId: placementId)
        return mrecView
    }
    
    public func updateUIView(_ uiView: MRECAdView, context: Context) {
    }
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public class Coordinator: NSObject, DisplayAdDelegate {
        var parent: SwiftUIMRECAd
        
        init(_ parent: SwiftUIMRECAd) {
            self.parent = parent
        }
        
        public func displayAdDidLoad(_ adView: UIView) {
            parent.onAdLoaded?()
        }
        
        public func displayAd(_ adView: UIView, didFailWithError error: SDKAdError) {
            parent.onAdFailed?(error)
        }
        
        public func displayAdDidReceiveClick(_ adView: UIView) {
            parent.onAdClicked?()
        }
    }
}
#endif
