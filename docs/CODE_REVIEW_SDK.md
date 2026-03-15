# Code Review: iOSAdSDK – Implementation & Refactor Đề xuất

## 1. Phân tích thay đổi / Hiện trạng

- **SDK** có entry point `SDK.configure(...)`, các format: Banner, MREC, Interstitial, App Open, Rewarded, Rewarded Interstitial, Native, In-stream, Playable.
- Mỗi format có **concrete class** (ví dụ `InterstitialAd`, `RewardedAd`) với `load(placementId:)`, `show(from:)` và **delegate** (protocol) cho callback.
- App phải tạo instance cụ thể (`InterstitialAd()`) và gán delegate; khi load xong thì gọi `ad.show(from: self)` trong delegate.

---

## 2. Chất lượng code

| Điểm | Đánh giá |
|------|----------|
| **Cấu trúc** | Tách ViewModel, UseCase, Repository rõ; phù hợp clean architecture. |
| **Đặt tên** | Nhất quán: `load(placementId:)`, `show(from:)`, delegate method đặt tên rõ. |
| **Trùng lặp** | Full-screen ads (Interstitial, AppOpen, Rewarded, RewardedInterstitial) dùng chung `FullScreenAdViewModel` + `FullScreenAdRepository` → tốt. |
| **Delegate** | Mỗi format một protocol riêng → app phải conform nhiều protocol; có thể gom callback chung cho full-screen (optional). |

**Nên sửa (medium):**

- **InterstitialAd, RewardedAd, …** đều tạo `FullScreenAdViewModel` trong `lazy var` và gắn closure gọi delegate. Đoạn closure `[weak self]` + `guard let self` lặp lại nhiều nơi → có thể gom vào helper (e.g. `FullScreenAdCallbacksBuilder`) để giảm duplicate.
- **RewardedAd** / **RewardedInterstitialAd**: `defaultMockReward` và `skipDelaySeconds` hardcode trong file → nên đưa vào tham số (options) khi load/show hoặc config.

---

## 3. Bảo mật

| Điểm | Đánh giá |
|------|----------|
| **Input** | `placementId` truyền thẳng vào use case; có kiểm tra config (placementIds) ở tầng khác không? Cần đảm bảo **validate placementId** nằm trong `SDK.current?.placementIds` trước khi gọi network. |
| **Secret** | Không thấy hardcode secret; `appId`/placement từ configure → ổn. |
| **Lỗi** | `SDKAdError` đủ case; khi network/parse lỗi nên tránh leak chi tiết server ra app (đã có `networkError(underlying:)` cho debug). |

**Nên sửa (medium):**

- **Validation placementId**: Trong `FullScreenAdRepository`/`DisplayAdRepository` (hoặc UseCase), nên kiểm tra `SDK.current?.placementIds.contains(placementId)` và trả về `.invalidPlacement` nếu không nằm trong config.

---

## 4. Hiệu năng

| Điểm | Đánh giá |
|------|----------|
| **Query DB** | Không dùng DB; chỉ in-memory config. |
| **Async** | Load ad gọi use case với completion; chưa dùng async/await (có thể refactor sau, không bắt buộc). |
| **Main thread** | `SDK.configure` completion dispatch main; delegate thường gọi từ ViewModel/closure → cần đảm bảo delegate methods được gọi trên main (UI update). |

**Optional:**

- Trong `FullScreenAdViewModel.load`, completion từ repository có được dispatch về main queue chưa? Nếu repository gọi từ URLSession callback (background), nên `DispatchQueue.main.async { completion?(...) }` để delegate luôn trên main.

---

## 5. Mong muốn: Truyền tham số, chỉ protocol, show, callback

### 5.1 Truyền tham số

- Hiện tại: `load(placementId: String)`, `show(from: UIViewController)`.
- **Đề xuất**: Thêm (optional) struct tham số để sau này mở rộng không phá API:
  - **Load**: ví dụ `LoadOptions(placementId: String, extraParams: [String: String]? = nil)` hoặc chỉ mở rộng `placementId` + dictionary optional.
  - **Show**: ví dụ `ShowOptions(presentingViewController: UIViewController, animated: Bool = true)` hoặc struct chứa `viewController` + sau này thêm transition, orientation lock, v.v.

→ App vẫn có thể gọi `load(placementId: "id")` (dùng default options), nhưng khi cần có thể truyền options đầy đủ.

### 5.2 Chỉ các protocol (public API)

- Hiện tại: App dùng **concrete class** `InterstitialAd`, `RewardedAd`, … và cast delegate về đúng type.
- **Đề xuất**: Public API chỉ expose **protocol**:
  - Ví dụ: `InterstitialAdProtocol` (có `load`, `show`, `delegate: InterstitialAdDelegate`).
  - Module SDK export: `InterstitialAdProtocol`, `InterstitialAdDelegate`; **không** export `InterstitialAd` (hoặc export với tên khác chỉ để factory tạo).
  - Factory: `SDK.makeInterstitialAd() -> InterstitialAdProtocol` (trả về instance conform protocol).

→ App chỉ phụ thuộc protocol → dễ test (mock), dễ đổi implementation, không phụ thuộc concrete class.

### 5.3 Có các func show

- Đã có: `show(from: UIViewController)` cho Interstitial, App Open, Rewarded, Rewarded Interstitial, In-stream, Playable.
- **Giữ nguyên** và có thể bổ sung overload với options: `show(from: UIViewController, options: ShowOptions? = nil)` hoặc `show(options: ShowOptions)`.

### 5.4 Callback trả về

- Hiện tại: **Delegate** (didLoad, didFail, didShow, didDismiss, didRewardUser, …).
- **Đề xuất**:
  - Giữ delegate cho lifecycle nhiều sự kiện.
  - Thêm **completion** cho `show` (optional):  
    `show(from:viewController, onDismiss: (() -> Void)?)`  
    hoặc  
    `show(from:viewController, completion: (Result<Void, SDKAdError>) -> Void)`  
    để app xử lý “show xong rồi làm gì” ngay tại chỗ gọi, không bắt buộc phải dùng delegate.

---

## 6. Tóm tắt mức độ

| Mức độ | Nội dung |
|--------|----------|
| **Critical** | (Không có) |
| **Nên sửa** | 1) Validate `placementId` trong config trước khi load. 2) Đảm bảo delegate/completion luôn gọi trên main queue. 3) Giảm duplicate closure trong full-screen ads (helper/callbacks builder). |
| **Optional** | 1) Public API chỉ protocol + factory. 2) Tham số load/show qua struct (LoadOptions, ShowOptions). 3) show(from:completion:) hoặc onDismiss callback. 4) Reward/skip delay đưa vào options thay vì hardcode. |

---

## 7. Breaking change

- Nếu đổi public API từ class sang protocol + factory:
  - App hiện tại: `let ad = InterstitialAd(); ad.delegate = self` → đổi thành `let ad = SDK.makeInterstitialAd(); ad.delegate = self` (kiểu `InterstitialAdProtocol`).
  - Delegate signature giữ nguyên (vẫn nhận `InterstitialAd` trong method) sẽ conflict vì protocol type không phải class. Cần đổi delegate thành nhận `InterstitialAdProtocol` (hoặc `Any`) để không phụ thuộc concrete class. → Đây là **breaking change** với app đang dùng `InterstitialAd` trong delegate method.

---

## 8. Code mẫu đã thêm (refactor theo hướng trên)

Đã thêm vào SDK:

### 8.1 Tham số (AdOptions.swift)

- **LoadOptions(placementId:)** – struct cho load; sau có thể thêm `extraParams`.
- **ShowOptions(viewController:, animated:, onDismiss:)** – struct cho show; `onDismiss` là callback khi ad đóng (trên main).

### 8.2 Chỉ protocol (InterstitialAdProtocol + factory)

- **InterstitialAdProtocol**: `load(placementId:)`, `load(options:)`, `show(from:)`, `show(options:completion:)`, `delegate`.
- **InterstitialAdDelegate**: tất cả method nhận `InterstitialAdProtocol` (app không phụ thuộc class cụ thể).
- **SDK.makeInterstitialAd()** → trả về `InterstitialAdProtocol`.

### 8.3 Callback trả về

- **Delegate**: giữ nguyên (didLoad, didFail, didShow, didDismiss, didReceiveClick).
- **Show với callback tại chỗ**:  
  `show(options: ShowOptions.from(vc, onDismiss: { ... }), completion: { result in ... })`  
  – `onDismiss` gọi khi ad dismiss; `completion(.success(()))` cũng gọi khi dismiss.

### 8.4 Cách dùng (app chỉ dùng protocol)

```swift
// Khai báo theo protocol
var interstitialAd: InterstitialAdProtocol?

// Tạo qua factory
interstitialAd = SDK.makeInterstitialAd()
interstitialAd?.delegate = self
interstitialAd?.load(placementId: "interstitial-1")

// Trong delegate: interstitialAdDidLoad(_ ad: InterstitialAdProtocol)
ad.show(from: self)

// Hoặc với callback tại chỗ
ad.show(options: .from(self, onDismiss: { print("Closed") }), completion: { _ in })
```

### 8.5 Breaking change

- **InterstitialAdDelegate**: tham số từ `InterstitialAd` → `InterstitialAdProtocol`. App và test cần đổi chữ ký (ví dụ `func interstitialAdDidLoad(_ ad: InterstitialAdProtocol)`).
- Các format khác (Rewarded, AppOpen, …) có thể làm tương tự khi cần (RewardedAdProtocol, ShowOptions, completion/onDismiss).
