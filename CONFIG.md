# SDK Configuration

## Required IDs

| Parameter      | Required | Description |
|----------------|----------|-------------|
| **App ID**     | Yes      | Your application identifier. Pass to `SDK.configure(appId:...)`. |
| **Placement IDs** | Yes   | One or more ad unit/placement IDs. Pass to `SDK.configure(placementIds:...)`. Use a placement ID when calling `BannerAdView.load(placementId:)`. |

## Optional

| Parameter       | Default | Description |
|-----------------|---------|-------------|
| **Base URL**    | Placeholder | Backend base URL for ad requests. Override for mock or production. |
| **Verbose**     | `false` | Enable detailed SDK logging. |
| **ATT status**  | `.notDetermined` | App Tracking Transparency authorization status. Must be set before first personalized ad. |
| **Consent string** | `nil` | GDPR/TCF or CCPA consent string. Pass after user consent; required for personalized ads in regulated regions. |

## Where to set

- **Init time:** All configuration is passed to `SDK.configure(...)` when your app launches (after ATT and consent are ready).
- **Plist:** No plist keys are required in Phase 1; app ID and placement IDs are provided in code. A plist-based config may be added in a later phase.
