# iOSAdSDK

A native iOS advertising SDK supporting multiple ad formats. Fully supports both **UIKit** and **SwiftUI**.

Integrate via **Swift Package Manager**. CocoaPods and XCFramework support are planned for a future release; use SPM for now.

---

## Installation

### Option 1: Swift Package Manager (SPM)
1. In Xcode: **File → Add Package Dependencies**
2. Enter the repository URL.
3. Add the **iOSAdSDK** library to your app target.

Or add to your `Package.swift`:
```swift
dependencies: [
    .package(url: "https://github.com/...", from: "1.0.0") 
],
targets: [
    .target(name: "YourApp", dependencies: ["iOSAdSDK"])
]
```

### Option 2: Manual Binary Integration (.xcframework)
If you prefer not to use SPM, you can integrate the pre-built `iOSAdSDK.xcframework`.
1. Download or generate `iOSAdSDK.xcframework`.
2. Drag and drop `iOSAdSDK.xcframework` into your Xcode project's navigator.
3. In your Target's **General** tab, under **Frameworks, Libraries, and Embedded Content**, ensure it is set to **Embed & Sign**.

---

## 1. SDK Configuration (Privacy & Consent)

The SDK features a built-in `PrivacyManager` to automatically handle GDPR (UMP) and ATT (App Tracking Transparency) flows. **You must call this before loading any ads.**

### UIKit Setup
```swift
import iOSAdSDK

func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    
    // Automatically prompts for ATT and GDPR Consent
    SDK.configure(
        appId: "your-app-id",
        placementIds: ["placement-banner-1", "applovin_nativead_autocache"],
        viewController: self.window?.rootViewController, // Used for presenting Consent forms
        verbose: true
    ) { success in
        if success {
            print("SDK Ready to load ads!")
        }
    }
    return true
}
```

### SwiftUI Setup
```swift
import SwiftUI
import iOSAdSDK

@main
struct MyApp: App {
    init() {
        SDK.configure(
            appId: "your-app-id",
            placementIds: ["placement-banner-1"],
            viewController: nil, // Will attempt to find root automatically
            verbose: true
        ) { _ in }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

---

## 2. Display Ads (Banner & MREC)

Display ads are embedded directly into your view hierarchy. They feature an automatic `ShimmerView` while loading.

### UIKit
```swift
let bannerView = BannerAdView(frame: .zero)
bannerView.delegate = self
view.addSubview(bannerView)

// Load Ad
bannerView.load(placementId: "banner-1")
```

### SwiftUI
```swift
var body: some View {
    VStack {
        // Banner (320x50)
        SwiftUIBannerAd(placementId: "banner-1", onAdLoaded: {
            print("Banner loaded")
        })
        .frame(width: 320, height: 50)
        
        // MREC (300x250)
        SwiftUIMRECAd(placementId: "mrec-1")
            .frame(width: 300, height: 250)
    }
}
```

---

## 3. Native Ads (Zero-Latency)

The SDK provides raw assets for you to render, OR a built-in `NativeAdTemplateView` for convenience.

> [!TIP]
> **Auto-Caching Feature**: If your placement ID contains the keyword `"autocache"` (e.g., `"applovin_nativead_autocache"`), the SDK preloads the next ad in the background. Subsequent calls return instantly with zero latency!

### UIKit
```swift
// Use Built-in Template
let templateView = NativeAdTemplateView()
view.addSubview(templateView)

let nativeAd = NativeAd()
nativeAd.delegate = self
nativeAd.load(placementId: "applovin_nativead_autocache")

func nativeAdDidLoad(_ ad: NativeAd, data: NativeAdData) {
    templateView.bind(data: data)
}
```

### SwiftUI
```swift
var body: some View {
    // Shows shimmer while loading, then seamlessly replaces with Native Ad
    SwiftUINativeAd(
        placementId: "applovin_nativead_autocache",
        onAdLoaded: { data in print("Loaded native!") }
    )
    .frame(height: 120)
}
```

---

## 4. Full-Screen Ads (Interstitial, Rewarded, AppOpen)

Full-screen ads cover the entire screen and require presentation.

### UIKit
**Interstitial:**
```swift
var interstitialAd = SDK.makeInterstitialAd()
interstitialAd?.delegate = self
interstitialAd?.load(placementId: "interstitial-id")

// Later...
interstitialAd?.show(from: self)
```

**AppOpen (Gated internally to max 1 per 4 hours):**
```swift
AppOpenAd.shared.load(placementId: "appopen-id")
AppOpenAd.shared.checkAndShowIfNeeded(from: self)
```

**Rewarded:**
```swift
let rewardedAd = RewardedAd()
rewardedAd.delegate = self
rewardedAd.load(placementId: "rewarded-id")
rewardedAd.show(from: self)

func rewardedAd(_ ad: RewardedAd, didRewardUser reward: Reward) {
    print("Earned \(reward.amount) \(reward.type)")
}
```

### SwiftUI
SwiftUI uses declarative `ViewModifiers` similar to `.sheet`. You don't need to manually pass `UIViewControllers` or track load states manually!

```swift
struct GameView: View {
    @State private var showInterstitial = false
    @State private var showRewarded = false
    
    var body: some View {
        VStack(spacing: 20) {
            Button("Next Level (Interstitial)") {
                showInterstitial = true
            }
            
            Button("Get Coins (Rewarded)") {
                showRewarded = true
            }
        }
        // Interstitial Modifier
        .showInterstitialAd(isPresented: $showInterstitial, placementId: "interstitial-id") {
            print("Interstitial closed.")
        }
        // Rewarded Modifier
        .showRewardedAd(isPresented: $showRewarded, placementId: "rewarded-id") {
            print("Ad closed")
        } onReward: { reward in
            print("User earned: \(reward.amount) \(reward.type)")
        }
        // AppOpen Modifier
        .showAppOpenAd(isPresented: .constant(true), placementId: "appopen-id")
    }
}
```

---

## 5. Advanced Formats (In-stream Video & Playable)

These formats are primarily available for UIKit, focusing on high-engagement interactive media.

### UIKit
**In-stream Video:**
```swift
let inStreamAd = InStreamVideoAd()
inStreamAd.delegate = self
inStreamAd.load(placementId: "video-id")
inStreamAd.show(from: self) // Has skip button
```

**Playable (Mini-games):**
Playables are strictly HTTPS-sandboxed in WKWebView for security.
```swift
let playableAd = PlayableAd()
playableAd.load(placementId: "playable-id")
playableAd.show(from: self)
```

---

## Error Handling

All load and show failures use `SDKAdError`.

| Error | Handling Strategy |
|-------|-----------------|
| `noFill` | Hide the ad placeholder; do not retry automatically. |
| `timeout` | Request took > 10s. Retry with exponential backoff (max 2 times). |
| `networkError` | Network request failed. Retry with exponential backoff. |
| `configMissing` | Fix configuration; do not retry. |
| `consentRequired` | Prompt user for consent; do not retry yet. |
| `adNotReady` | Call `show` only after the delegate receives `didLoad`. |
| `frequencyCapped` | App Open cap (4 hours) prevents display; expected behavior. |
