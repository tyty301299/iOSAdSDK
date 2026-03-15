# Cách chạy Sample App (iOSAdSDK)

Sample App hiện chỉ có **mã nguồn Swift**, chưa có file project Xcode. Bạn cần tạo project trong Xcode rồi thêm SDK và các file mẫu.

---

## Các bước chi tiết

### 1. Tạo project iOS trong Xcode

- **File → New → Project**
- Chọn **App** (iOS)
- **Product Name:** `SampleApp`
- **Interface:** Storyboard (khuyến nghị; code mẫu dùng UIKit)
- **Language:** Swift
- **Save:** Lưu project **vào đúng thư mục `SampleApp`** (cùng thư mục với `AppDelegate.swift`, `MainViewController.swift`, …)  
  → Kết quả: `SampleApp/SampleApp.xcodeproj`

### 2. Thêm SDK (package local)

- **File → Add Package Dependencies...**
- Bấm **Add Local...**
- Chọn **thư mục cha** của `SampleApp` (thư mục chứa cả `SampleApp` và `Package.swift` — thư mục gốc repo iOSAdSDK)
- Thêm thư viện **iOSAdSDK** vào app target của bạn

### 3. Thay code mặc định bằng code mẫu

- Xóa hoặc không dùng `ViewController.swift` mặc định.
- **Thêm 4 file** trong thư mục `SampleApp` vào app target:
  - `AppDelegate.swift`
  - `SceneDelegate.swift`
  - `MainViewController.swift`
  - `FormatDetailViewController.swift`
- Vào **Build Phases → Compile Sources** của app target, đảm bảo cả 4 file trên đều được tick (✓).

### 4. Cấu hình Scene (giao diện code-only)

Code mẫu **không dùng Storyboard**: `SceneDelegate` tạo window và đặt `MainViewController` làm root.

- Mở **Info** của target (hoặc `Info.plist`).
- Trong **Application Scene Manifest** → **Scene Configuration** → **Application Session Role** → **Item 0**:
  - **Delegate Class:** `$(PRODUCT_MODULE_NAME).SceneDelegate`
  - **Storyboard:** để trống hoặc xóa (để dùng code-only).
- Trong **Main** (hoặc Custom iOS Target Properties), xóa **Main storyboard file base name** nếu có, để app khởi động bằng `SceneDelegate` trong code.

Nếu tạo project mới, Xcode thường đã có Scene Delegate; chỉ cần đảm bảo `SceneDelegate.swift` nằm trong app target và Storyboard để trống như trên.

### 5. Build và chạy

- Chọn simulator (ví dụ **iPhone 15**, **iPhone 16**).
- **⌘B** (Build), sau đó **⌘R** (Run).
- App hiện danh sách **12 định dạng quảng cáo**; chạm từng mục để load và xem quảng cáo mẫu. Màn Interstitial dùng API theo protocol (`InterstitialAdProtocol`, `SDK.makeInterstitialAd()`).

---

## Build từ Terminal

Sau khi đã có `SampleApp.xcodeproj` trong thư mục `SampleApp`:

```bash
cd <đường-dẫn-tới-iOSAdSDK>/SampleApp
xcodebuild -scheme SampleApp -destination 'platform=iOS Simulator,name=iPhone 16' build
```

(Thay `SampleApp` / `iPhone 16` nếu bạn đặt tên khác. Để **chạy app** trên simulator, dùng Xcode: ⌘R.)

---

## Placement IDs (mock backend)

App mẫu dùng các placement ID sau (giống unit test); mock SDK trả success cho chúng:

| Định dạng            | Placement ID             |
|----------------------|--------------------------|
| Banner               | `banner-1`               |
| MREC                 | `mrec-1`                 |
| Adaptive             | `banner-1`               |
| Sticky               | `banner-1`               |
| Interstitial         | `interstitial-1`         |
| App Open             | `appopen-1`              |
| Rewarded             | `rewarded-1`             |
| Rewarded Interstitial| `rewarded-interstitial-1`|
| Native               | `native-1`               |
| Native Banner        | `native-banner-1`        |
| In-stream Video      | `instream-video-1`       |
| Playable             | `playable-1`             |

Với mock SDK không cần cấu hình mạng. Khi chuyển sang backend thật, cần cấu hình **App Transport Security** hoặc mô tả sử dụng mạng trong Info.plist nếu cần.
