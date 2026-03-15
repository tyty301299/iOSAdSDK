# iOSAdSDK Sample App

This folder contains the **source code only** for an iOS app that demonstrates all 12 ad formats. Because Swift Package Manager does not support app targets inside the same package, you create the Xcode project yourself and add this code.

## Step-by-step setup

1. **Create a new iOS App project in Xcode**
   - File → New → Project
   - Choose **App** under iOS
   - Product Name: `SampleApp` (or any name)
   - Interface: **Storyboard** (or SwiftUI if you prefer; then replace with the UIKit code below)
   - Language: **Swift**
   - Save the project **inside this `SampleApp` folder** so that the project file is at `SampleApp/SampleApp.xcodeproj` (or `SampleApp/YourProjectName.xcodeproj`).

2. **Add the iOSAdSDK package as a local dependency**
   - File → Add Package Dependencies (or Add Package Dependencies...)
   - Click **Add Local...** and select the **parent directory** of `SampleApp` (i.e. the folder that contains both `SampleApp` and `Package.swift` — the iOSAdSDK package root).
   - Add the **iOSAdSDK** library to your app target.

3. **Replace the default app code with the provided Swift files**
   - Delete or replace the default `ViewController.swift` and `SceneDelegate.swift` / `AppDelegate.swift` as needed.
   - Add the Swift files from this folder to your app target:
     - `AppDelegate.swift`
     - `SceneDelegate.swift`
     - `MainViewController.swift`
     - `FormatDetailViewController.swift`
   - In the project navigator, ensure these files are checked under your app target’s **Build Phases → Compile Sources**.

4. **Wire up the storyboard (if using Storyboard)**
   - Set the app’s **main interface** to your storyboard (e.g. `Main`).
   - Set the **Initial View Controller** to the one that presents `MainViewController` (e.g. a navigation controller whose root is `MainViewController`, or set the window’s root in `SceneDelegate` as in the provided code).
   - If you use the provided `SceneDelegate`, it sets the root to a `UINavigationController` with `MainViewController` as root, so you can remove the default storyboard’s initial VC and use **Scene Configuration** in Info.plist to point to `SceneDelegate` and your storyboard, or set the window’s root in code (as in the provided `SceneDelegate`).

   **Simplest:** In **Info.plist** (or target’s Info), remove the main storyboard if you want a code-only window. The provided `SceneDelegate` creates the window and sets `rootViewController` to a `UINavigationController` with `MainViewController`. So either:
   - Use **Scene Manifest** with `Scene Configuration` pointing to `SceneDelegate` and no storyboard, and create the window in `SceneDelegate` (we do this in code in the provided file), or
   - Keep Main.storyboard, set the initial VC to a Navigation Controller whose root is `MainViewController`, and give that VC the Storyboard ID so `SceneDelegate` can load it, or just let the storyboard be the initial scene.

   The provided **SceneDelegate** uses **code-only** setup: it creates a `UIWindow`, a `UINavigationController` with `MainViewController` as root, and sets the window’s root. New Xcode app templates usually add **Application Scene Manifest** with **Delegate Class** set to `SceneDelegate`; ensure `SceneDelegate.swift` is in your app target so this class is used. Leave **Storyboard** empty for the scene if you want code-only UI, or delete the main interface from the target’s **Info** so the window is created entirely in `SceneDelegate`.

5. **Build and run**
   - Select an iOS Simulator (e.g. iPhone 15), build (⌘B), and run (⌘R).
   - You should see a list of 12 ad formats. Tap one to load and show that format.

## Ad key / Setup

**Mock:** With the current MOCK SDK you do not need any external ad key. The "setup" is:

- **appId:** Any non-empty string (e.g. `"sample-app-id"`). Used only for config validation.
- **placementIds:** The list of placement IDs your app will request. The sample app uses the IDs in the table below.

Once these are set in `SDK.configure(...)` and the call succeeds, mock ads will load and show (Banner, Interstitial, Rewarded, etc.). The sample uses the **protocol-based API** for Interstitial (`InterstitialAdProtocol`, `SDK.makeInterstitialAd()`).  
To use **real AdMob keys** and show real ads: see **[REAL_ADS_SETUP.md](REAL_ADS_SETUP.md)** (get keys, add to Info.plist, add Google Mobile Ads SDK).

## Placement IDs

The sample app configures the SDK with these placement IDs (same as used in unit tests), so the mock backend returns success for them:

| Format              | Placement ID             |
|---------------------|--------------------------|
| Banner              | `banner-1`               |
| MREC                | `mrec-1`                 |
| Adaptive            | `banner-1`               |
| Sticky              | `banner-1`               |
| Interstitial        | `interstitial-1`         |
| App Open            | `appopen-1`              |
| Rewarded            | `rewarded-1`             |
| Rewarded Interstitial | `rewarded-interstitial-1` |
| Native              | `native-1`               |
| Native Banner       | `native-banner-1`        |
| In-stream Video     | `instream-video-1`       |
| Playable            | `playable-1`             |

Ensure your **Info.plist** includes the **App Transport Security** or network usage description if you later switch to a real backend. For the mock SDK, no network permission is required.
