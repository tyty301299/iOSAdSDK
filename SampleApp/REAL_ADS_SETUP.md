# Cấu hình key thật để hiển thị quảng cáo (AdMob)

## Key có sai không?

**Không.** Key (App ID, Ad Unit ID) trong Info.plist đã được đọc và truyền đúng vào `SDK.configure`. Bạn thấy "Sample Rewarded Ad" / "Sample Interstitial Ad" là vì **iOSAdSDK hiện đang dùng mock loader** — không gọi API AdMob, không request creative thật. Để hiển thị **quảng cáo thật** từ AdMob cần thêm Google Mobile Ads SDK và load/present bằng GAD* (xem bước dưới).

---

## Bước 1: Lấy key từ AdMob

1. Vào [Google AdMob](https://admob.google.com) và đăng nhập.
2. **Ứng dụng:** Thêm app iOS (hoặc chọn app có sẵn) → lấy **App ID** (dạng `ca-app-pub-xxxxxxxx~yyyyyyyyyy`).
3. **Đơn vị quảng cáo:** Tạo các ad unit tương ứng format:
   - Banner  
   - Interstitial  
   - Rewarded  
   - Rewarded Interstitial  
   - App Open (tùy chọn)  
   - Native (tùy chọn)  
   Mỗi ad unit có **Ad unit ID** (dạng `ca-app-pub-xxxxxxxx/zzzzzzzzzz`).

---

## Bước 2: Điền key vào Info.plist

Mở **SampleApp/Info.plist** và điền giá trị (thay chuỗi rỗng `""`):

| Key | Ý nghĩa | Ví dụ |
|-----|--------|--------|
| `GADApplicationIdentifier` | AdMob App ID (bắt buộc) | `ca-app-pub-123456789~0123456789` |
| `AdMobBannerUnitId` | Ad Unit ID Banner | `ca-app-pub-xxx/111` |
| `AdMobInterstitialUnitId` | Ad Unit ID Interstitial | `ca-app-pub-xxx/222` |
| `AdMobRewardedUnitId` | Ad Unit ID Rewarded | `ca-app-pub-xxx/333` |
| `AdMobRewardedInterstitialUnitId` | Ad Unit ID Rewarded Interstitial | `ca-app-pub-xxx/444` |
| `AdMobAppOpenUnitId` | Ad Unit ID App Open | `ca-app-pub-xxx/555` |
| `AdMobNativeUnitId` | Ad Unit ID Native | `ca-app-pub-xxx/666` |

Chỉ cần điền **GADApplicationIdentifier** là app đã dùng “key thật” cho cấu hình; các Ad Unit ID điền theo format bạn thực sự dùng.

---

## Bước 3: Thêm Google Mobile Ads SDK (Swift Package)

1. Trong Xcode: **File → Add Package Dependencies...**
2. Dán URL:  
   `https://github.com/googleads/swift-package-manager-google-mobile-ads.git`
3. Chọn **Up to Next Major Version**, thêm package và thêm **GoogleMobileAds** vào target SampleApp.

---

## Bước 4: Khởi tạo SDK khi có App ID

Trong **AppDelegate.swift**, trong `application(_:didFinishLaunchingWithOptions:)`, gọi khởi tạo AdMob **sau** `configureSDK()` khi đã có key thật:

```swift
import GoogleMobileAds

// Trong application(_:didFinishLaunchingWithOptions:):
configureSDK()
if RealAdKeys.hasRealKeys, let appId = RealAdKeys.admobAppId {
    GADMobileAds.sharedInstance().start(completionHandler: nil)
}
```

Lưu ý: Hiện tại **iOSAdSDK** vẫn dùng **mock loader** (không gọi API AdMob). Ở bước này bạn mới **cấu hình key thật** và **khởi tạo** Google Mobile Ads. Để **hiển thị quảng cáo thật** trong từng màn hình (Banner, Interstitial, Rewarded...), cần thêm code dùng `GADBannerView`, `GADInterstitialAd`, `GADRewardedAd` v.v. với các Ad Unit ID từ `RealAdKeys` (ví dụ trong `FormatDetailViewController`). Tài liệu: [AdMob iOS quick start](https://developers.google.com/admob/ios/quick-start).

---

## Tóm tắt

| Bước | Việc cần làm |
|------|----------------|
| 1 | Lấy App ID và Ad Unit ID từ AdMob console. |
| 2 | Điền `GADApplicationIdentifier` và các `AdMob*UnitId` vào **Info.plist**. |
| 3 | Thêm package **Google Mobile Ads** (SPM) vào project. |
| 4 | Gọi `GADMobileAds.sharedInstance().start()` khi `RealAdKeys.hasRealKeys`. |
| 5 | (Đã làm) Trong **FormatDetailViewController**: khi `RealAdKeys.hasRealKeys` và có Ad Unit ID tương ứng, màn **Banner** dùng `GADBannerView`, màn **Interstitial** dùng `GADInterstitialAd`, màn **Rewarded** dùng `GADRewardedAd` (load + present) với ID từ `RealAdKeys`. |

Khi chưa điền key: app dùng **mock** (placement IDs mặc định). Khi đã điền key và thêm bước 3–4: app gọi `GADMobileAds.sharedInstance().start()` và các màn Banner / Interstitial / Rewarded hiển thị **quảng cáo thật** qua GAD* (bước 5 đã tích hợp sẵn).
