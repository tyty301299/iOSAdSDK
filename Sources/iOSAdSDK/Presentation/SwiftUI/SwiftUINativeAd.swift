import SwiftUI

#if canImport(SwiftUI)
@available(iOS 13.0, *)
public struct SwiftUINativeAd: UIViewRepresentable {
    
    let placementId: String
    var onAdLoaded: ((NativeAdData) -> Void)?
    var onAdFailed: ((SDKAdError) -> Void)?
    
    public init(
        placementId: String,
        onAdLoaded: ((NativeAdData) -> Void)? = nil,
        onAdFailed: ((SDKAdError) -> Void)? = nil
    ) {
        self.placementId = placementId
        self.onAdLoaded = onAdLoaded
        self.onAdFailed = onAdFailed
    }
    
    public func makeUIView(context: Context) -> UIView {
        let container = UIView(frame: .zero)
        let templateView = NativeAdTemplateView()
        templateView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(templateView)
        
        let shimmerView = ShimmerView()
        shimmerView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(shimmerView)
        shimmerView.startAnimating()
        
        NSLayoutConstraint.activate([
            templateView.topAnchor.constraint(equalTo: container.topAnchor),
            templateView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            templateView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            templateView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            shimmerView.topAnchor.constraint(equalTo: container.topAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        
        let nativeAd = NativeAd()
        nativeAd.delegate = context.coordinator
        context.coordinator.templateView = templateView
        context.coordinator.shimmerView = shimmerView
        // Keep a strong reference to nativeAd so it doesn't deallocate
        context.coordinator.nativeAd = nativeAd
        
        nativeAd.load(placementId: placementId)
        
        return container
    }
    
    public func updateUIView(_ uiView: UIView, context: Context) {
    }
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public class Coordinator: NSObject, NativeAdDelegate {
        var parent: SwiftUINativeAd
        var nativeAd: NativeAd?
        var templateView: NativeAdTemplateView?
        var shimmerView: ShimmerView?
        
        init(_ parent: SwiftUINativeAd) {
            self.parent = parent
        }
        
        public func nativeAdDidLoad(_ ad: NativeAd, data: NativeAdData) {
            shimmerView?.stopAnimating()
            shimmerView?.isHidden = true
            templateView?.bind(data: data)
            parent.onAdLoaded?(data)
        }
        
        public func nativeAd(_ ad: NativeAd, didFailWithError error: SDKAdError) {
            shimmerView?.stopAnimating()
            shimmerView?.isHidden = true
            parent.onAdFailed?(error)
        }
    }
}
#endif
