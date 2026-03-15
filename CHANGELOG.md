# Changelog

All notable changes to the iOSAdSDK are documented here.

## Unreleased / 1.1.0

- **Interstitial – Protocol-based API:** Added `InterstitialAdProtocol`, `SDK.makeInterstitialAd()`, `LoadOptions`, `ShowOptions`, and `show(options:completion:)` with optional `onDismiss` callback. `InterstitialAdDelegate` methods now take `InterstitialAdProtocol` (breaking: delegate parameter type changed from `InterstitialAd` to `InterstitialAdProtocol`).

## 1.0.0 – Phase 7

- **Phase 7:** Documentation (DocC-ready API comments, integration guide, error handling), Sample app (iOS app demonstrating all 12 ad formats), release tooling (CHANGELOG, versioning/releasing section in README).
- **Phases 1–6:** All 12 ad formats implemented:
  - **Phase 1:** Banner (320×50), configuration (app ID, placement IDs, ATT, consent), `SDKAdError`.
  - **Phase 2:** MREC (300×250), Adaptive banner, Sticky banner (top/bottom).
  - **Phase 3:** Interstitial, App Open (with frequency cap).
  - **Phase 4:** Rewarded (not skippable), Rewarded Interstitial (skippable after delay).
  - **Phase 5:** Native, Native Banner (data-only; app renders).
  - **Phase 6:** In-stream Video (pre-roll/mid-roll with Skip/Complete), Playable (WKWebView, HTTPS only).

Install via Swift Package Manager; use git tag `1.0.0` (or later) for this release.
