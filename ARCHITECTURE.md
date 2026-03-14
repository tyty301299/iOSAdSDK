# iOSAdSDK – Clean Architecture & MVVM

This document describes the layered architecture and dependency direction used in the SDK. The **public API** (SDK, views, ad classes, delegates) is unchanged; only the internal structure follows Clean Architecture and MVVM.

## Layers

### 1. Domain

- **Location:** `Sources/iOSAdSDK/Domain/`
- **Responsibilities:** Entities and use case *protocols* (interfaces). No dependency on Data or Presentation.
- **Contents:**
  - **Entities/** – Domain models (e.g. `DisplayAdPayload`) used by use cases and presentation.
  - **UseCases/** – Protocols only, e.g.:
    - `LoadDisplayAdUseCaseProtocol` – `execute(placementId:size:completion:)`
    - `LoadFullScreenAdUseCaseProtocol` – `execute(placementId:completion:)`
- Public types such as `Reward`, `NativeAdData`, `SDKAdError`, `ATTStatus`, `AdSize` remain at the package root (or in a Core group) and stay public.

### 2. Data

- **Location:** `Sources/iOSAdSDK/Data/`
- **Responsibilities:** Repository *implementations* that conform to use case protocols. They validate (config, placement, consent) and call data sources (e.g. mock loaders).
- **Contents:**
  - **Core/** – Shared validation (e.g. `ConfigValidator`).
  - **Repositories/** – e.g. `DisplayAdRepository` (implements `LoadDisplayAdUseCaseProtocol`), `FullScreenAdRepository` (implements `LoadFullScreenAdUseCaseProtocol`). They use `SDK.current`, validate placement and consent, then call the corresponding loader and map results to domain types.
- Mock loaders (`MockBannerLoader`, `MockFullScreenLoader`, etc.) stay as data sources; no business logic in loaders.

### 3. Presentation

- **Location:** `Sources/iOSAdSDK/Presentation/`
- **Responsibilities:** ViewModels and Views/Ad classes. ViewModels depend only on **Domain** (use case protocols).
- **Contents:**
  - **ViewModels/** – e.g. `DisplayAdViewModel` (shared for Banner, MREC, Adaptive, Sticky), `FullScreenAdViewModel` (Interstitial, App Open, Rewarded, Rewarded Interstitial). Each receives a use case protocol (injected) and callbacks; on load/show they call the use case and notify via the existing **delegate** API.
  - **Views/** – Public views (`BannerAdView`, `MRECAdView`, etc.) and ad classes (`InterstitialAd`, `AppOpenAd`, etc.) live at package root for public visibility; they hold a ViewModel and delegate to it (e.g. `load(placementId:)` → `viewModel.load(placementId:)`). Presenter view controllers (`FullScreenAdPresenterViewController`, `RewardedAdPresenterViewController`) remain in the module and are used by the Ad classes.

## Dependency Direction

- **Domain** ← **Data** (repositories implement use case protocols).
- **Domain** ← **Presentation** (ViewModels depend on use case protocols only).
- **Domain** does not depend on Data or Presentation.

```
Presentation (ViewModels, Views, Ad classes)
       ↓ depends on
Domain (entities, use case protocols)
       ↑ implemented by
Data (repositories, loaders)
```

## MVVM in This SDK

- **Model:** Domain entities and payloads (`DisplayAdPayload`, `Reward`, `NativeAdData`, etc.).
- **ViewModel:** One per ad format (or shared). Calls the use case when load is requested; holds state (loading, loaded payload, error); notifies the **delegate** so the public delegate API is unchanged. The app still uses the existing delegate pattern; no Observable/Binding to the app.
- **View:** Public views and ad controllers. They hold a ViewModel and call `viewModel.load(placementId:)` or use `viewModel.loadedPayload` for show. Delegate callbacks are invoked by the ViewModel’s callbacks (which the View configures to call `delegate?.bannerAdDidLoad(self)`, etc.).

## Injection

ViewModels are created by the View/Ad class (e.g. in `BannerAdView` or `InterstitialAd`) with the concrete repository as the use case implementation. For tests, a mock use case can be injected if the type supports it (e.g. via an internal initializer or test-only factory).

## Remaining Formats (Not Yet Refactored)

The same pattern can be applied to:

- **Native** – `LoadNativeAdUseCaseProtocol`, `NativeAdRepository`, `NativeAdViewModel`; `NativeAd` / `NativeBannerAd` use the ViewModel.
- **In-Stream Video** – `LoadInStreamVideoAdUseCaseProtocol`, `InStreamVideoAdRepository`, `InStreamVideoAdViewModel`.
- **Playable** – `LoadPlayableAdUseCaseProtocol`, `PlayableAdRepository`, `PlayableAdViewModel`.

Pipelines (`NativePipeline`, `InStreamVideoPipeline`, `PlayablePipeline`) would be replaced by Repository implementing the use case protocol and the corresponding View/Ad class using a ViewModel.

## Running Tests

From the package root, run tests with Xcode (⌘U) or:

```bash
swift test --destination 'platform=iOS Simulator,name=iPhone 16'
```

All existing unit tests use the public API only (SDK.configure, views, delegates) and should pass without change.
