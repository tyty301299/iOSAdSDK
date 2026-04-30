import UIKit
import iOSAdSDK
import GoogleMobileAds

final class FormatDetailViewController: UIViewController {

    private let format: AdFormatItem
    private let statusLabel = UILabel()
    private var scrollView: UIScrollView?
    private var contentStack: UIStackView?

    // Display ad views
    private var bannerView: BannerAdView?
    private var mrecView: MRECAdView?
    private var adaptiveView: AdaptiveBannerAdView?
    private var stickyView: StickyBannerAdView?

    // Real GAD views (khi RealAdKeys.hasRealKeys)
    private var gadBannerView: GADBannerView?
    private var gadInterstitialAd: GADInterstitialAd?
    private var gadRewardedAd: GADRewardedAd?

    // Full-screen / native ad instances (dùng protocol để chỉ phụ thuộc abstraction)
    private var interstitialAd: InterstitialAdProtocol?
    private var appOpenAd: AppOpenAd?
    private var rewardedAd: RewardedAd?
    private var rewardedInterstitialAd: RewardedInterstitialAd?
    private var nativeAd: NativeAd?
    private var nativeBannerAd: NativeBannerAd?
    private var inStreamVideoAd: InStreamVideoAd?
    private var playableAd: PlayableAd?

    // Native data display
    private var customNativeAdView: NativeAdView?

    init(format: AdFormatItem) {
        self.format = format
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = format.title
        view.backgroundColor = .systemBackground

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.text = "Loading ad…"
        view.addSubview(statusLabel)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.isHidden = true
        view.addSubview(scroll)
        self.scrollView = scroll

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        self.contentStack = stack

        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor)
        ])

        switch format {
        case .banner:
            if RealAdKeys.hasRealKeys, let unitId = RealAdKeys.bannerUnitId {
                let gadBanner = GADBannerView(adSize: GADAdSizeBanner)
                gadBanner.adUnitID = unitId
                gadBanner.rootViewController = self
                gadBanner.delegate = self
                gadBanner.translatesAutoresizingMaskIntoConstraints = false
                stack.addArrangedSubview(gadBanner)
                NSLayoutConstraint.activate([
                    gadBanner.heightAnchor.constraint(equalToConstant: 50),
                    gadBanner.widthAnchor.constraint(equalToConstant: 320),
                ])
                gadBannerView = gadBanner
            } else {
                let banner = BannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
                banner.delegate = self
                banner.translatesAutoresizingMaskIntoConstraints = false
                stack.addArrangedSubview(banner)
                NSLayoutConstraint.activate([
                    banner.heightAnchor.constraint(equalToConstant: 50),
                    banner.widthAnchor.constraint(equalToConstant: 320),
                ])
                bannerView = banner
            }
            scroll.isHidden = false
        case .mrec:
            let mrec = MRECAdView(frame: CGRect(x: 0, y: 0, width: 300, height: 250))
            mrec.delegate = self
            mrec.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(mrec)
            NSLayoutConstraint.activate([
                mrec.heightAnchor.constraint(equalToConstant: 250),
                mrec.widthAnchor.constraint(equalToConstant: 300),
            ])
            mrecView = mrec
            scroll.isHidden = false
        case .adaptive:
            let adaptive = AdaptiveBannerAdView(frame: .zero)
            adaptive.delegate = self
            adaptive.translatesAutoresizingMaskIntoConstraints = false
            let h = AdaptiveBannerAdView.height(forContainerWidth: view.bounds.width > 0 ? view.bounds.width : 320)
            stack.addArrangedSubview(adaptive)
            NSLayoutConstraint.activate([
                adaptive.heightAnchor.constraint(equalToConstant: h),
                adaptive.leadingAnchor.constraint(equalTo: stack.leadingAnchor),
                adaptive.trailingAnchor.constraint(equalTo: stack.trailingAnchor),
            ])
            adaptiveView = adaptive
            scroll.isHidden = false
        case .sticky:
            let sticky = StickyBannerAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
            sticky.delegate = self
            sticky.position = .bottom
            sticky.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(sticky)
            NSLayoutConstraint.activate([
                sticky.heightAnchor.constraint(equalToConstant: 50),
                sticky.widthAnchor.constraint(equalToConstant: 320),
            ])
            stickyView = sticky
            scroll.isHidden = false
        case .interstitial:
            if !(RealAdKeys.hasRealKeys && RealAdKeys.interstitialUnitId != nil) {
                let ad = SDK.makeInterstitialAd()
                ad.delegate = self
                interstitialAd = ad
            }
        case .appOpen:
            let ad = AppOpenAd.shared
            ad.delegate = self
            appOpenAd = ad
        case .rewarded:
            if !(RealAdKeys.hasRealKeys && RealAdKeys.rewardedUnitId != nil) {
                let ad = RewardedAd()
                ad.delegate = self
                rewardedAd = ad
            }
        case .rewardedInterstitial:
            let ad = RewardedInterstitialAd()
            ad.delegate = self
            rewardedInterstitialAd = ad
        case .native:
            let ad = NativeAd()
            ad.delegate = self
            nativeAd = ad
            
            let nativeView = NativeAdView()
            nativeView.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(nativeView)
            self.customNativeAdView = nativeView
            nativeView.isHidden = true // Show after load
        case .nativeBanner:
            let ad = NativeBannerAd()
            ad.delegate = self
            nativeBannerAd = ad
            
            let nativeView = NativeAdView()
            nativeView.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(nativeView)
            self.customNativeAdView = nativeView
            nativeView.isHidden = true // Show after load
        case .inStreamVideo:
            let ad = InStreamVideoAd()
            ad.delegate = self
            inStreamVideoAd = ad
        case .playable:
            let ad = PlayableAd()
            ad.delegate = self
            playableAd = ad
        }

        // Load for full-screen and native (display ads load in viewDidAppear)
        loadIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        switch format {
        case .banner:
            if let gadBanner = gadBannerView {
                setStatus("Loading real banner…")
                gadBanner.load(GADRequest())
            } else {
                bannerView?.load(placementId: placementId(for: .banner))
            }
        case .mrec:
            mrecView?.load(placementId: placementId(for: .mrec))
        case .adaptive:
            adaptiveView?.load(placementId: placementId(for: .banner))
        case .sticky:
            stickyView?.load(placementId: placementId(for: .banner))
        default:
            break
        }
    }

    private func loadIfNeeded() {
        switch format {
        case .interstitial:
            if RealAdKeys.hasRealKeys, let unitId = RealAdKeys.interstitialUnitId {
                setStatus("Loading real interstitial…")
                GADInterstitialAd.load(withAdUnitID: unitId, request: GADRequest()) { [weak self] ad, error in
                    guard let self = self else { return }
                    if let error = error {
                        self.setStatus("Interstitial failed: \(error.localizedDescription).")
                        return
                    }
                    self.gadInterstitialAd = ad
                    ad?.fullScreenContentDelegate = self
                    self.setStatus("Interstitial loaded. Showing…")
                    ad?.present(fromRootViewController: self)
                }
            } else {
                interstitialAd?.load(placementId: placementId(for: .interstitial))
            }
        case .appOpen:
            appOpenAd?.load(placementId: placementId(for: .appOpen))
        case .rewarded:
            if RealAdKeys.hasRealKeys, let unitId = RealAdKeys.rewardedUnitId {
                setStatus("Loading real rewarded…")
                GADRewardedAd.load(withAdUnitID: unitId, request: GADRequest()) { [weak self] ad, error in
                    guard let self = self else { return }
                    if let error = error {
                        self.setStatus("Rewarded failed: \(error.localizedDescription).")
                        return
                    }
                    self.gadRewardedAd = ad
                    ad?.fullScreenContentDelegate = self
                    self.setStatus("Rewarded loaded. Showing…")
                    ad?.present(fromRootViewController: self, userDidEarnRewardHandler: {
                        self.setStatus("Reward earned.")
                    })
                }
            } else {
                rewardedAd?.load(placementId: placementId(for: .rewarded))
            }
        case .rewardedInterstitial:
            rewardedInterstitialAd?.load(placementId: placementId(for: .rewardedInterstitial))
        case .native:
            nativeAd?.load(placementId: placementId(for: .native))
        case .nativeBanner:
            nativeBannerAd?.load(placementId: placementId(for: .nativeBanner))
        case .inStreamVideo:
            inStreamVideoAd?.load(placementId: placementId(for: .inStreamVideo))
        case .playable:
            playableAd?.load(placementId: placementId(for: .playable))
        default:
            break
        }
    }

    /// Dùng Ad Unit ID thật từ RealAdKeys nếu đã cấu hình; không thì dùng mock ID.
    private func placementId(for format: AdFormatItem) -> String {
        switch format {
        case .banner, .adaptive, .sticky: return RealAdKeys.bannerUnitId ?? "banner-1"
        case .mrec: return RealAdKeys.mrecUnitId ?? "mrec-1"
        case .interstitial: return RealAdKeys.interstitialUnitId ?? "interstitial-1"
        case .appOpen: return RealAdKeys.appOpenUnitId ?? "appopen-1"
        case .rewarded: return RealAdKeys.rewardedUnitId ?? "rewarded-1"
        case .rewardedInterstitial: return RealAdKeys.rewardedInterstitialUnitId ?? "rewarded-interstitial-1"
        case .native: return RealAdKeys.nativeUnitId ?? "native-1"
        case .nativeBanner: return RealAdKeys.nativeBannerUnitId ?? "native-banner-1"
        case .inStreamVideo: return RealAdKeys.inStreamVideoUnitId ?? "instream-video-1"
        case .playable: return RealAdKeys.playableUnitId ?? "playable-1"
        }
    }

    private func setStatus(_ text: String) {
        statusLabel.text = text
    }

    private func showContent() {
        scrollView?.isHidden = false
    }

    /// Thêm nhãn demo lên view quảng cáo để người dùng thấy rõ đã load và có thể tap test.
    private func addDemoLabel(to adView: UIView, text: String = "Sample Ad · Tap to test") {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .white
        label.backgroundColor = .black.withAlphaComponent(0.6)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        adView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: adView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: adView.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: adView.leadingAnchor, constant: 8),
            label.trailingAnchor.constraint(lessThanOrEqualTo: adView.trailingAnchor, constant: -8),
        ])
    }
}

// MARK: - BannerAdDelegate
extension FormatDetailViewController: BannerAdDelegate {
    func bannerAdDidLoad(_ banner: BannerAdView) {
        setStatus("Banner loaded. Tap the ad to test click.")
        addDemoLabel(to: banner)
    }
    func bannerAd(_ banner: BannerAdView, didFailWithError error: SDKAdError) {
        setStatus("Banner failed: \(error).")
    }
    func bannerAdDidReceiveClick(_ banner: BannerAdView) {
        setStatus("Banner clicked.")
    }
}

// MARK: - DisplayAdDelegate (MREC, Adaptive, Sticky)
extension FormatDetailViewController: DisplayAdDelegate {
    func displayAdDidLoad(_ view: UIView) {
        setStatus("Ad loaded. Tap the ad to test click.")
        addDemoLabel(to: view)
    }
    func displayAd(_ view: UIView, didFailWithError error: SDKAdError) {
        setStatus("Ad failed: \(error).")
    }
    func displayAdDidReceiveClick(_ view: UIView) {
        setStatus("Ad clicked.")
    }
}

// MARK: - InterstitialAdDelegate (tham số ad: InterstitialAdProtocol)
extension FormatDetailViewController: InterstitialAdDelegate {
    func interstitialAdDidLoad(_ ad: InterstitialAdProtocol) {
        setStatus("Interstitial loaded. Showing…")
        ad.show(from: self)
    }
    func interstitialAd(_ ad: InterstitialAdProtocol, didFailWithError error: SDKAdError) {
        setStatus("Interstitial failed: \(error).")
    }
    func interstitialAdDidShow(_ ad: InterstitialAdProtocol) { setStatus("Interstitial shown.") }
    func interstitialAdDidDismiss(_ ad: InterstitialAdProtocol) { setStatus("Interstitial dismissed.") }
    func interstitialAdDidReceiveClick(_ ad: InterstitialAdProtocol) {}
}

// MARK: - AppOpenAdDelegate
extension FormatDetailViewController: AppOpenAdDelegate {
    func appOpenAdDidLoad(_ ad: AppOpenAd) {
        setStatus("App Open loaded. Showing…")
        ad.show(from: self)
    }
    func appOpenAd(_ ad: AppOpenAd, didFailWithError error: SDKAdError) {
        setStatus("App Open failed: \(error).")
    }
    func appOpenAdDidShow(_ ad: AppOpenAd) { setStatus("App Open shown.") }
    func appOpenAdDidDismiss(_ ad: AppOpenAd) { setStatus("App Open dismissed.") }
    func appOpenAdDidReceiveClick(_ ad: AppOpenAd) {}
}

// MARK: - RewardedAdDelegate
extension FormatDetailViewController: RewardedAdDelegate {
    func rewardedAdDidLoad(_ ad: RewardedAd) {
        setStatus("Rewarded loaded. Showing…")
        ad.show(from: self)
    }
    func rewardedAd(_ ad: RewardedAd, didFailWithError error: SDKAdError) {
        setStatus("Rewarded failed: \(error).")
    }
    func rewardedAdDidShow(_ ad: RewardedAd) { setStatus("Rewarded shown.") }
    func rewardedAdDidDismiss(_ ad: RewardedAd) { setStatus("Rewarded dismissed.") }
    func rewardedAd(_ ad: RewardedAd, didRewardUser reward: Reward) {
        setStatus("Reward: \(reward.amount) \(reward.type).")
    }
}

// MARK: - RewardedInterstitialAdDelegate
extension FormatDetailViewController: RewardedInterstitialAdDelegate {
    func rewardedInterstitialAdDidLoad(_ ad: RewardedInterstitialAd) {
        setStatus("Rewarded Interstitial loaded. Showing…")
        ad.show(from: self)
    }
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didFailWithError error: SDKAdError) {
        setStatus("Rewarded Interstitial failed: \(error).")
    }
    func rewardedInterstitialAdDidShow(_ ad: RewardedInterstitialAd) { setStatus("Shown.") }
    func rewardedInterstitialAdDidDismiss(_ ad: RewardedInterstitialAd) { setStatus("Dismissed.") }
    func rewardedInterstitialAd(_ ad: RewardedInterstitialAd, didRewardUser reward: Reward) {
        setStatus("Reward: \(reward.amount) \(reward.type).")
    }
}

// MARK: - NativeAdDelegate
extension FormatDetailViewController: NativeAdDelegate {
    func nativeAdDidLoad(_ ad: NativeAd, data: NativeAdData) {
        setStatus("Native loaded.")
        showContent()
        customNativeAdView?.isHidden = false
        customNativeAdView?.configure(with: data)
    }
    func nativeAd(_ ad: NativeAd, didFailWithError error: SDKAdError) {
        setStatus("Native failed: \(error).")
    }
}

// MARK: - NativeBannerAdDelegate
extension FormatDetailViewController: NativeBannerAdDelegate {
    func nativeBannerAdDidLoad(_ ad: NativeBannerAd, data: NativeAdData) {
        setStatus("Native Banner loaded.")
        showContent()
        customNativeAdView?.isHidden = false
        customNativeAdView?.configure(with: data)
    }
    func nativeBannerAd(_ ad: NativeBannerAd, didFailWithError error: SDKAdError) {
        setStatus("Native Banner failed: \(error).")
    }
}

// MARK: - InStreamVideoAdDelegate
extension FormatDetailViewController: InStreamVideoAdDelegate {
    func inStreamVideoAdDidLoad(_ ad: InStreamVideoAd) {
        setStatus("In-stream loaded. Showing…")
        ad.show(from: self)
    }
    func inStreamVideoAd(_ ad: InStreamVideoAd, didFailWithError error: SDKAdError) {
        setStatus("In-stream failed: \(error).")
    }
    func inStreamVideoAdDidStartPlayback(_ ad: InStreamVideoAd) { setStatus("Playback started.") }
    func inStreamVideoAdDidComplete(_ ad: InStreamVideoAd) { setStatus("Completed.") }
    func inStreamVideoAdDidSkip(_ ad: InStreamVideoAd) { setStatus("Skipped.") }
}

// MARK: - PlayableAdDelegate
extension FormatDetailViewController: PlayableAdDelegate {
    func playableAdDidLoad(_ ad: PlayableAd, url: URL) {
        setStatus("Playable loaded. Showing…")
        ad.show(from: self)
    }
    func playableAd(_ ad: PlayableAd, didFailWithError error: SDKAdError) {
        setStatus("Playable failed: \(error).")
    }
    func playableAdDidClose(_ ad: PlayableAd) {
        setStatus("Playable closed.")
    }
}

// MARK: - GADBannerViewDelegate
extension FormatDetailViewController: GADBannerViewDelegate {
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
        setStatus("Banner loaded. Tap the ad to test click.")
        addDemoLabel(to: bannerView)
    }
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
        setStatus("Banner failed: \(error.localizedDescription).")
    }
    func bannerViewDidRecordClick(_ bannerView: GADBannerView) {
        setStatus("Banner clicked.")
    }
}

// MARK: - GADFullScreenContentDelegate (Interstitial & Rewarded)
extension FormatDetailViewController: GADFullScreenContentDelegate {
    func adDidRecordImpression(_ ad: GADFullScreenPresentingAd) {
        setStatus("Ad shown.")
    }
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        setStatus("Ad failed to present: \(error.localizedDescription).")
        gadInterstitialAd = nil
        gadRewardedAd = nil
    }
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        setStatus("Ad dismissed.")
        gadInterstitialAd = nil
        gadRewardedAd = nil
    }
}



/// A custom view in the SampleApp that demonstrates how to render NativeAdData.
final class NativeAdView: UIView {
    private let adBadge = UILabel()
    private let headlineLabel = UILabel()
    private let bodyLabel = UILabel()
    private let ctaButton = UIButton(type: .system)
    private let mainImageView = UIImageView()
    private let advertiserLabel = UILabel()
    
    private var clickURL: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 12
        layer.masksToBounds = true
        layer.borderColor = UIColor.systemGray4.cgColor
        layer.borderWidth = 1
        
        adBadge.text = " Ad "
        adBadge.font = .systemFont(ofSize: 10, weight: .bold)
        adBadge.textColor = .white
        adBadge.backgroundColor = .systemOrange
        adBadge.layer.cornerRadius = 4
        adBadge.layer.masksToBounds = true
        adBadge.translatesAutoresizingMaskIntoConstraints = false
        addSubview(adBadge)
        
        headlineLabel.font = .boldSystemFont(ofSize: 18)
        headlineLabel.numberOfLines = 2
        
        bodyLabel.font = .systemFont(ofSize: 14)
        bodyLabel.textColor = .secondaryLabel
        bodyLabel.numberOfLines = 0
        
        advertiserLabel.font = .systemFont(ofSize: 12, weight: .medium)
        advertiserLabel.textColor = .tertiaryLabel
        
        mainImageView.contentMode = .scaleAspectFill
        mainImageView.clipsToBounds = true
        mainImageView.backgroundColor = .systemGray6
        mainImageView.layer.cornerRadius = 8
        
        ctaButton.backgroundColor = .systemBlue
        ctaButton.setTitleColor(.white, for: .normal)
        ctaButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        ctaButton.layer.cornerRadius = 8
        ctaButton.addTarget(self, action: #selector(didTapCTA), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [advertiserLabel, headlineLabel, mainImageView, bodyLabel, ctaButton])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            adBadge.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            adBadge.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            
            mainImageView.heightAnchor.constraint(equalTo: stack.widthAnchor, multiplier: 0.6),
            ctaButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    func configure(with data: NativeAdData) {
        headlineLabel.text = data.headline
        bodyLabel.text = data.body
        advertiserLabel.text = data.advertiserName ?? "Sponsored"
        ctaButton.setTitle(data.ctaText, for: .normal)
        self.clickURL = data.clickURL
        
        // Simple image loader for demonstration
        if let url = URL(string: data.imageURL) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.mainImageView.image = image
                    }
                }
            }.resume()
        }
    }

    @objc private func didTapCTA() {
        guard let urlString = clickURL, let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
}
