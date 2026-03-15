# iOSAdSDK

A native iOS advertising SDK supporting multiple ad formats. All **12 ad formats** are implemented (Phases 1–6). Phase 7 adds documentation, sample app, and release tooling.

Integrate via **Swift Package Manager**. CocoaPods and XCFramework support are planned for a future release; use SPM for now.

---

## Integration guide summary

| Format | Section | Key types |
|--------|---------|-----------|
| Banner | [Phase 1](#quick-start) | `BannerAdView`, `BannerAdDelegate` |
| MREC | [Phase 2](#phase-2--mrec-adaptive-sticky) | `MRECAdView`, `DisplayAdDelegate` |
| Adaptive | [Phase 2](#phase-2--mrec-adaptive-sticky) | `AdaptiveBannerAdView` |
| Sticky | [Phase 2](#phase-2--mrec-adaptive-sticky) | `StickyBannerAdView`, `StickyPosition` |
| Interstitial | [Phase 3](#phase-3--interstitial--app-open) | `InterstitialAdProtocol`, `SDK.makeInterstitialAd()`, `InterstitialAdDelegate`, `LoadOptions`, `ShowOptions` |
| App Open | [Phase 3](#phase-3--interstitial--app-open) | `AppOpenAd.shared`, `AppOpenAdDelegate` |
| Rewarded | [Phase 4](#phase-4--rewarded--rewarded-interstitial) | `RewardedAd`, `RewardedAdDelegate`, `Reward` |
| Rewarded Interstitial | [Phase 4](#phase-4--rewarded--rewarded-interstitial) | `RewardedInterstitialAd`, `RewardedInterstitialAdDelegate` |
| Native | [Phase 5](#phase-5--native--native-banner) | `NativeAd`, `NativeAdDelegate`, `NativeAdData` |
| Native Banner | [Phase 5](#phase-5--native--native-banner) | `NativeBannerAd`, `NativeBannerAdDelegate` |
| In-stream Video | [Phase 6](#phase-6--in-stream-video--playable) | `InStreamVideoAd`, `InStreamVideoAdDelegate` |
| Playable | [Phase 6](#phase-6--in-stream-video--playable) | `PlayableAd`, `PlayableAdDelegate` |

See [Error handling](#error-handling) for `SDKAdError` cases and retry guidance.

---

## Installation (SPM)

1. In Xcode: **File → Add Package Dependencies**
2. Enter the repository URL (or add a local path for development).
3. Add the **iOSAdSDK** library to your app target.

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(path: "../iOSAdSDK")  // or use url for remote
],
targets: [
    .target(name: "YourApp", dependencies: ["iOSAdSDK"])
]
```

Then in your app:

```swift
import iOSAdSDK
```

---

## Recommended app flow (Privacy & consent)

Before requesting any personalized ad:

1. **Request ATT** – Call `ATTrackingManager.requestTrackingAuthorization` and wait for the result.
2. **Collect GDPR/CCPA consent** – If your app is used in EU or California, collect consent (e.g. CMP) and obtain a consent string.
3. **Initialize the SDK** – Call `SDK.configure(appId:placementIds:attStatus:consentString:...)` with the ATT status and consent string (if any).
4. **Then load ads** – Only after configure completes, load and show ads (e.g. `BannerAdView.load(placementId:)`).

The SDK gates the first personalized ad request on consent/ATT; ensure you pass the correct `attStatus` and `consentString` at init.

---

## Quick start

### Configure (with consent/ATT)

```swift
import iOSAdSDK

// After ATT and consent are ready:
SDK.configure(
    appId: "your-app-id",
    placementIds: ["placement-banner-1"],
    attStatus: .authorized,           // from ATTrackingManager
    consentString: "optional-gdpr-or-ccpa-string",
    baseURL: nil,                    // nil = use SDK default
    verbose: false
) { success in
    if success {
        // Safe to load ads
    }
}
```

### Load and show a banner

```swift
let bannerView = BannerAdView(frame: .zero)
bannerView.delegate = self
view.addSubview(bannerView)
// Layout (e.g. 320x50 at bottom)
bannerView.load(placementId: "placement-banner-1")
```

Implement `BannerAdDelegate` for `bannerAdDidLoad`, `bannerAd(_:didFailWithError:)`, and `bannerAdDidReceiveClick`.

**Retry policy:** See [Error handling](#error-handling) for when to retry and recommended limits.

---

## Error handling

All load and show failures use ``SDKAdError``. Handle errors in your delegates and decide whether to retry or hide the ad slot.

| Error | When it occurs |
|-------|-----------------|
| `noFill` | No ad available for the placement (e.g. no inventory). |
| `networkError(underlying:)` | Network request failed; use associated value for debugging. |
| `configMissing` | SDK not configured or placement ID not in configured list. |
| `timeout` | Request timed out. |
| `invalidPlacement` | Placement ID not valid or not in configured list. |
| `invalidResponse` | Server response was invalid or unparseable. |
| `consentRequired` | Consent or ATT required before personalized ad request. |
| `adNotReady` | Show was called before the ad finished loading (e.g. Interstitial, App Open, Rewarded, In-stream, Playable). |
| `frequencyCapped` | App Open was not shown because the frequency cap (e.g. once per 4 hours) has not elapsed. |

**Recommended behavior:**

- **noFill:** Hide the ad placeholder or show a fallback; do not retry automatically.
- **networkError**, **timeout:** Retry with a maximum of 2 retries and exponential backoff. Then hide or give up.
- **configMissing**, **invalidPlacement**, **consentRequired**, **invalidResponse:** Do not retry; fix configuration or consent and try again on next user action.
- **adNotReady:** Call `show(from:)` only after the delegate has received the corresponding `didLoad` callback.
- **frequencyCapped:** Expected when App Open is gated; no action needed.

---

## Phase 2 – MREC, Adaptive, Sticky

Phase 2 adds three display formats that reuse the same load pipeline as the banner (config, placement, consent validation; mock loader).

### MREC (300×250)

Medium Rectangle ad. Create a view, set `DisplayAdDelegate`, and load by placement ID.

```swift
let mrecView = MRECAdView(frame: CGRect(x: 0, y: 0, width: 300, height: 250))
mrecView.delegate = self
view.addSubview(mrecView)
mrecView.load(placementId: "your-mrec-placement-id")
```

Implement `DisplayAdDelegate`: `displayAdDidLoad(_:)`, `displayAd(_:didFailWithError:)`, `displayAdDidReceiveClick(_:)`.

### Adaptive banner

Height depends on container width (50 pt for width &lt; 400, 90 pt otherwise). Use `AdaptiveBannerAdView.height(forContainerWidth:)` for layout; call `updateHeight(forContainerWidth:)` when the container size changes.

```swift
let adaptiveView = AdaptiveBannerAdView(frame: .zero)
adaptiveView.delegate = self
view.addSubview(adaptiveView)
let height = AdaptiveBannerAdView.height(forContainerWidth: view.bounds.width)
// Set frame or constraints for width and height
adaptiveView.load(placementId: "placement-banner-1")
```

### Sticky banner

Same 320×50 as banner, with a position (top or bottom). Set `position` to `.top` or `.bottom`; the host app applies layout so the view is pinned to the top or bottom of the container.

```swift
let stickyView = StickyBannerAdView(frame: .zero)
stickyView.delegate = self
stickyView.position = .bottom
view.addSubview(stickyView)
stickyView.load(placementId: "placement-banner-1")
```

---

## Phase 3 – Interstitial & App Open

Full-screen ads: **Interstitial** (shown on demand) and **App Open** (on app launch or return to foreground), with a shared full-screen pipeline and App Open frequency capping.

### Interstitial (full-screen on demand)

Load by placement ID; when loaded, present from your view controller. Prefer the **protocol-based API** so your app depends only on `InterstitialAdProtocol`.

```swift
var interstitialAd: InterstitialAdProtocol?
interstitialAd = SDK.makeInterstitialAd()
interstitialAd?.delegate = self
interstitialAd?.load(placementId: "your-interstitial-placement-id")
// When delegate receives interstitialAdDidLoad(_ ad: InterstitialAdProtocol), show when appropriate:
interstitialAd?.show(from: self)
```

You can also use `load(options: LoadOptions(placementId: "id"))` and `show(options: ShowOptions.from(self, onDismiss: { ... }), completion: { _ in })` for callbacks at show time. Implement `InterstitialAdDelegate`: `interstitialAdDidLoad(_:)`, `interstitialAd(_:didFailWithError:)`, `interstitialAdDidShow(_:)`, `interstitialAdDidDismiss(_:)`, and optionally `interstitialAdDidReceiveClick(_:)`. Delegate methods receive `InterstitialAdProtocol`. If you call `show(from:)` before the ad has loaded, the delegate receives `SDKAdError.adNotReady`.

### App Open (full-screen on launch / return to foreground)

Same load/show pattern as Interstitial. Use the **shared** instance and call `checkAndShowIfNeeded(from:)` from your app lifecycle so the ad can show when the app becomes active (if loaded and frequency cap allows).

```swift
// After SDK.configure and when you have a window root VC:
AppOpenAd.shared.delegate = self
AppOpenAd.shared.load(placementId: "your-appopen-placement-id")

// In AppDelegate or SceneDelegate:
func applicationDidBecomeActive(_ application: UIApplication) {
    if let root = window?.rootViewController {
        AppOpenAd.shared.checkAndShowIfNeeded(from: root)
    }
}
// Or with scenes:
func sceneDidBecomeActive(_ scene: UIScene) {
    if let windowScene = scene as? UIWindowScene, let root = windowScene.windows.first?.rootViewController {
        AppOpenAd.shared.checkAndShowIfNeeded(from: root)
    }
}
```

Implement `AppOpenAdDelegate`: `appOpenAdDidLoad(_:)`, `appOpenAd(_:didFailWithError:)`, `appOpenAdDidShow(_:)`, `appOpenAdDidDismiss(_:)`, and optionally `appOpenAdDidReceiveClick(_:)`.

### Frequency cap (App Open)

By default, App Open is shown at most **once per 4 hours**. To change the interval:

```swift
AppOpenAd.minIntervalBetweenShows = 4 * 3600  // default: 4 hours in seconds
```

If `checkAndShowIfNeeded(from:)` is called but the cap has not elapsed since the last show, the ad is not shown and the delegate receives `SDKAdError.frequencyCapped`. See [Risks](#risks) for best practices.

---

## Phase 4 – Rewarded & Rewarded Interstitial

Full-screen ads with optional reward: **Rewarded** (user must complete to earn reward; not skippable) and **Rewarded Interstitial** (skippable after a short delay; user can Skip or Complete for reward).

### Rewarded (full-screen, not skippable)

User must tap **Complete** to earn the reward; there is no Close or Skip. On Complete, the delegate receives `didRewardUser(reward:)` with a `Reward` (e.g. `amount: 10`, `type: "coin"`), then the ad dismisses and `didDismiss` is called.

```swift
let rewardedAd = RewardedAd()
rewardedAd.delegate = self
rewardedAd.load(placementId: "your-rewarded-placement-id")
// When delegate receives rewardedAdDidLoad(_:), show when appropriate:
rewardedAd.show(from: self)
```

Implement `RewardedAdDelegate`: `rewardedAdDidLoad(_:)`, `rewardedAd(_:didFailWithError:)`, `rewardedAdDidShow(_:)`, `rewardedAdDidDismiss(_:)`, and `rewardedAd(_:didRewardUser:)`. If you call `show(from:)` before load, the delegate receives `SDKAdError.adNotReady`.

### Rewarded Interstitial (full-screen, skippable)

Has a **Skip** button (enabled after a short delay, e.g. 5 seconds) and a **Complete** button. If the user taps **Skip**, the ad dismisses and only `didDismiss` is called (no reward). If the user taps **Complete**, the delegate receives `didRewardUser(reward:)` and then `didDismiss`.

```swift
let rewardedInterstitial = RewardedInterstitialAd()
rewardedInterstitial.delegate = self
rewardedInterstitial.load(placementId: "your-rewarded-interstitial-placement-id")
// When delegate receives rewardedInterstitialAdDidLoad(_:):
rewardedInterstitial.show(from: self)
```

Implement `RewardedInterstitialAdDelegate`: `rewardedInterstitialAdDidLoad(_:)`, `rewardedInterstitialAd(_:didFailWithError:)`, `rewardedInterstitialAdDidShow(_:)`, `rewardedInterstitialAdDidDismiss(_:)`, and `rewardedInterstitialAd(_:didRewardUser:)`. Skip = no reward (didDismiss only); Complete = reward then dismiss.

---

## Phase 5 – Native & Native Banner

Phase 5 adds **native** and **native banner** ads. The SDK provides **data only**—no built-in view. **Publishers must be able to pass received native assets into their own view hierarchy; SDK provides data, not a fixed UI.** The app supplies the layout: use `NativeAdData` (headline, body, imageURL, ctaText, clickURL, optional iconURL/advertiserName) to render the ad (e.g. in a feed cell or custom view) and open `clickURL` when the user taps.

### Native (full native)

Load by placement ID; on success the delegate receives the native ad data. Render it in your own UI (e.g. set image from `imageURL`, labels from `headline`/`body`, button title from `ctaText`, open `clickURL` on tap).

```swift
let nativeAd = NativeAd()
nativeAd.delegate = self
nativeAd.load(placementId: "your-native-placement-id")
// When delegate receives nativeAdDidLoad(_:data:), use data to build your view:
// - data.headline, data.body, data.ctaText
// - Load image from data.imageURL (and optionally data.iconURL)
// - On CTA or ad tap, open data.clickURL (e.g. UIApplication.shared.open)
```

Implement `NativeAdDelegate`: `nativeAdDidLoad(_:data:)`, `nativeAd(_:didFailWithError:)`.

### Native Banner (lighter variant)

Same idea as native but returns a lighter payload (e.g. shorter headline, smaller image). Use `NativeBannerAd` and render the received `NativeAdData` in your own view (e.g. a compact row or small card).

```swift
let nativeBannerAd = NativeBannerAd()
nativeBannerAd.delegate = self
nativeBannerAd.load(placementId: "your-native-banner-placement-id")
// When delegate receives nativeBannerAdDidLoad(_:data:), use data to build your view (same as native).
```

Implement `NativeBannerAdDelegate`: `nativeBannerAdDidLoad(_:data:)`, `nativeBannerAd(_:didFailWithError:)`.

---

## Phase 6 – In-stream Video & Playable

Phase 6 adds **in-stream video** (pre-roll/mid-roll with skip) and **playable** (interactive ad in a sandboxed WebView, HTTPS only). Mock only: no real video or remote playable content.

### In-stream video

Video ad that plays before or during content. Load by placement; present from your view controller. Has a **Skip** button (enabled after a delay, e.g. 5 seconds) and a **Complete** path (button or mock duration). Delegate: didLoad, didFail, didStartPlayback, didComplete, didSkip.

```swift
let inStreamAd = InStreamVideoAd()
inStreamAd.delegate = self
inStreamAd.load(placementId: "your-instream-placement-id")
// When delegate receives inStreamVideoAdDidLoad(_:), show when appropriate:
inStreamAd.show(from: self)
```

Implement `InStreamVideoAdDelegate`: `inStreamVideoAdDidLoad(_:)`, `inStreamVideoAd(_:didFailWithError:)`, `inStreamVideoAdDidStartPlayback(_:)`, `inStreamVideoAdDidComplete(_:)`, `inStreamVideoAdDidSkip(_:)`. You can embed the ad in a host view or present it modally (e.g. pre-roll before content).

### Playable

Interactive ad (e.g. mini-game) in a **WKWebView**. Load by placement; the SDK returns an **HTTPS** URL only. Present modally; the user sees the content in a sandboxed WebView and taps **Close** when done.

**Security:** Playable content must be validated and sandboxed. Only **HTTPS** URLs are loaded; `http` and custom schemes (e.g. `mraid:`) are rejected. WKWebView provides process isolation.

```swift
let playableAd = PlayableAd()
playableAd.delegate = self
playableAd.load(placementId: "your-playable-placement-id")
// When delegate receives playableAdDidLoad(_:url:), show when appropriate:
playableAd.show(from: self)
```

Implement `PlayableAdDelegate`: `playableAdDidLoad(_:url:)`, `playableAd(_:didFailWithError:)`, `playableAdDidClose(_:)`. The `url` in `didLoad` is always HTTPS. On Close, the delegate receives `playableAdDidClose(_:)` and the view controller dismisses.

---

## Phase 1 status

- [x] Swift Package (library + tests)
- [x] Configuration (app ID, placement IDs, ATT, consent, base URL)
- [x] Privacy & consent API and recommended flow
- [x] Banner API (320×50) with mock and delegate
- [x] Public error type and unit tests
- [ ] Real network and more ad formats in later phases

## Phase 2 status

- [x] MREC (300×250) with `MRECAdView` and `DisplayAdDelegate`
- [x] Adaptive banner (width-based height) with `AdaptiveBannerAdView`
- [x] Sticky banner (top/bottom) with `StickyBannerAdView` and `StickyPosition`
- [x] Shared display pipeline and unit tests

## Phase 3 status

- [x] Interstitial full-screen ad: `InterstitialAd`, `load(placementId:)`, `show(from:)`, `InterstitialAdDelegate`
- [x] App Open full-screen ad: `AppOpenAd.shared`, `load(placementId:)`, `show(from:)`, `checkAndShowIfNeeded(from:)`, `AppOpenAdDelegate`
- [x] Frequency cap for App Open (configurable, default 4 hours)
- [x] Shared full-screen pipeline and unit tests

## Phase 4 status

- [x] Reward type: `Reward` (amount, type) for delegate `didRewardUser(reward:)`
- [x] Rewarded ad: `RewardedAd`, `load(placementId:)`, `show(from:)`, `RewardedAdDelegate`; Complete only; didRewardUser then dismiss
- [x] Rewarded Interstitial: `RewardedInterstitialAd`, `RewardedInterstitialAdDelegate`; Skip (after 5s) + Complete; Skip = dismiss only, Complete = didRewardUser then dismiss
- [x] Phase 4 unit tests (load, show, reward, skip)

## Phase 5 status

- [x] Native ad data: `NativeAdData` (headline, body, imageURL, ctaText, clickURL; optional iconURL, advertiserName); data-only, app renders
- [x] Native: `NativeAd`, `load(placementId:)`, `NativeAdDelegate` (nativeAdDidLoad(_:data:), nativeAd(_:didFailWithError:)); no view from SDK
- [x] Native Banner: `NativeBannerAd`, `NativeBannerAdDelegate`; same pattern with lighter payload
- [x] Phase 5 unit tests (load success/failure for both)

## Phase 6 status

- [x] In-stream video: `InStreamVideoAd`, `load(placementId:)`, `show(from:)`, `InStreamVideoAdDelegate` (didLoad, didFail, didStartPlayback, didComplete, didSkip); placeholder view + Skip (after delay) + Complete; mock only
- [x] Playable: `PlayableAd`, `load(placementId:)`, `show(from:)`, `PlayableAdDelegate` (didLoad with HTTPS URL, didFail, didClose); WKWebView, HTTPS only, sandboxed; Close button
- [x] Phase 6 unit tests (in-stream load/show/skip/complete; playable load/show/close, HTTPS assertion, non-HTTPS rejection)

## Risks

- **App Open:** Do not show on every cold start; respect the frequency cap (e.g. once per 4 hours). Avoid showing over other active ad units or critical UI.
- **Interstitial:** Call `show(from:)` only after the delegate has received `interstitialAdDidLoad(_:)`; otherwise the delegate receives `adNotReady`.
- **Rewarded / Rewarded Interstitial:** Call `show(from:)` only after load; otherwise `adNotReady`. For Rewarded Interstitial, Skip yields `didDismiss` only; Complete yields `didRewardUser(reward:)` then `didDismiss`.
- **Native / Native Banner:** SDK provides data only; the app must render the ad (headline, body, image, CTA) and open `clickURL` on tap.
- **In-stream video:** Call `show(from:)` only after `inStreamVideoAdDidLoad(_:)`; otherwise `adNotReady`. Skip triggers `didSkip`; Complete or mock duration triggers `didComplete`.
- **Playable:** Only HTTPS URLs are loaded; content is sandboxed in WKWebView. Call `show(from:)` only after `playableAdDidLoad(_:url:)`.

## Releasing / versioning

The package does not declare a version in `Package.swift`; **Swift Package Manager uses git tags** for versioning.

To release a new version:

1. Update `CHANGELOG.md` with the new version and changes.
2. Tag the repo (e.g. `git tag 1.0.0`) and push the tag: `git push origin 1.0.0`.
3. Consumers can add the package by URL and specify the version (e.g. "Up to Next Major" from 1.0.0).

## Building and testing

- **Xcode:** Open the `iOSAdSDK` folder (the package root) in Xcode; build and run tests with **Product → Build** and **Product → Test** (use an iOS Simulator destination).
- **Command line:** From the package root, `swift build` and `swift test` require an iOS destination (e.g. use Xcode or `swift build --destination 'generic/platform=iOS Simulator'`).
