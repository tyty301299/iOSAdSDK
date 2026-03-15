# Code Review: Tài liệu & Hướng dẫn sử dụng (iOSAdSDK)

Review các file doc và hướng dẫn: cấu trúc, độ chính xác, đồng bộ với code, và gợi ý sửa.

---

## 1. Phân tích các file

| File | Mục đích |
|------|----------|
| **README.md** (root) | Integration guide chính: cài đặt, flow ATT/consent, 12 format, error handling, releasing. |
| **ARCHITECTURE.md** | Clean Architecture & MVVM: Domain, Data, Presentation; dependency direction. |
| **CONFIG.md** | Tham số cấu hình SDK (appId, placementIds, baseURL, verbose, ATT, consent). |
| **CHANGELOG.md** | Phiên bản 1.0.0, Phase 1–7. |
| **docs/CODE_REVIEW_SDK.md** | Code review implementation + refactor protocol/options/callback. |
| **SampleApp/README.md** | Setup Sample App (tạo project, thêm SDK, wire Scene, build). |
| **SampleApp/HUONG-DAN-CHAY.md** | Hướng dẫn chạy Sample App (tiếng Việt, từng bước). |
| **SampleApp/REAL_ADS_SETUP.md** | Cấu hình key AdMob thật, Google Mobile Ads SDK, Info.plist. |

---

## 2. Chất lượng tài liệu

### 2.1 README.md (root)

| Điểm | Đánh giá |
|------|----------|
| **Cấu trúc** | Rõ: Integration table → Installation → Privacy flow → Quick start → Từng Phase → Error handling → Risks → Releasing. |
| **Đồng bộ code** | **Thiếu:** Chưa đề cập `InterstitialAdProtocol`, `SDK.makeInterstitialAd()`, `LoadOptions`, `ShowOptions`, `show(options:completion:)`. Phase 3 vẫn chỉ ví dụ `InterstitialAd()`, chưa có ví dụ “chỉ protocol”. |
| **Bảng Key types** | Phase 3 ghi `InterstitialAd`, `InterstitialAdDelegate` — nên thêm dòng “(recommended: `InterstitialAdProtocol`, `SDK.makeInterstitialAd()`)” hoặc cập nhật ví dụ. |
| **Error handling** | Bảng `SDKAdError` đầy đủ; retry guidance rõ. |
| **Code sample** | Đúng cú pháp; có thể thêm 1 ví dụ ngắn dùng `InterstitialAdProtocol` + `ShowOptions.from(vc, onDismiss: ...)`. |

**Nên sửa:** Cập nhật Phase 3 (Interstitial) và (optional) thêm mục nhỏ “Protocol-based API” hoặc “Options & callbacks” với `LoadOptions`, `ShowOptions`, `InterstitialAdProtocol`, `makeInterstitialAd()`, `show(options:completion:)`.

### 2.2 ARCHITECTURE.md

| Điểm | Đánh giá |
|------|----------|
| **Nội dung** | Mô tả Domain / Data / Presentation và hướng phụ thuộc đúng. |
| **Đồng bộ** | Chưa nói tới protocol public API (InterstitialAdProtocol, factory). Có thể bổ sung 1 câu: “Public API can expose protocols (e.g. InterstitialAdProtocol) and factories (SDK.makeInterstitialAd()) so apps depend only on abstractions.” |
| **Remaining formats** | Ghi Native, In-Stream, Playable “not yet refactored” — vẫn đúng. |

**Optional:** Thêm đoạn ngắn “Public API (protocols & factory)” trong section Layers hoặc Dependency.

### 2.3 CONFIG.md

| Điểm | Đánh giá |
|------|----------|
| **Bảng Required/Optional** | Rõ; trùng với `SDK.configure(...)`. |
| **Plist** | Ghi “No plist keys required in Phase 1” — đúng. |

**Không cần sửa** nếu không mở rộng config qua plist.

### 2.4 CHANGELOG.md

| Điểm | Đánh giá |
|------|----------|
| **1.0.0** | Phase 1–7 và 12 format được liệt kê đủ. |
| **Thiếu** | Chưa ghi refactor Phase 3: InterstitialAdProtocol, LoadOptions, ShowOptions, SDK.makeInterstitialAd(), delegate parameter InterstitialAdProtocol, show(options:completion:). |

**Nên sửa:** Thêm entry (có thể 1.1.0 hoặc “Unreleased”): “Interstitial: added InterstitialAdProtocol, LoadOptions, ShowOptions, SDK.makeInterstitialAd(), show(options:completion:); InterstitialAdDelegate now uses InterstitialAdProtocol.”

### 2.5 docs/CODE_REVIEW_SDK.md

| Điểm | Đánh giá |
|------|----------|
| **Mục đích** | Review implementation + refactor; đã có code mẫu và breaking change. |
| **Đồng bộ** | Phản ánh đúng thay đổi đã làm (AdOptions, InterstitialAdProtocol, factory). |

**Optional:** Thêm 1 dòng “Xem thêm README.md (Protocol-based API) khi đã cập nhật README.”

### 2.6 SampleApp/README.md

| Điểm | Đánh giá |
|------|----------|
| **Bước 1–5** | Rõ: tạo project, Add Local package, thay code, wire Scene, build. |
| **Placement IDs** | Bảng đầy đủ; trùng với code. |
| **Link** | Có link REAL_ADS_SETUP.md. |
| **Thiếu** | Không nói “SampleApp đã dùng InterstitialAdProtocol và SDK.makeInterstitialAd() cho Interstitial” — có thể thêm 1 câu trong “Replace the default app code” hoặc “Ad key / Setup”. |

**Optional:** Thêm câu: “The sample uses the protocol-based API for Interstitial (InterstitialAdProtocol, SDK.makeInterstitialAd()).”

### 2.7 SampleApp/HUONG-DAN-CHAY.md

| Điểm | Đánh giá |
|------|----------|
| **Cấu trúc** | Tương ứng README SampleApp; tiếng Việt, từng bước. |
| **Bảng Placement IDs** | Giống README. |
| **Build từ Terminal** | Có lệnh xcodebuild; đúng. |

**Đồng bộ:** Nếu README SampleApp bổ sung “protocol-based Interstitial”, có thể nhắc tương tự trong HUONG-DAN-CHAY (1 câu).

### 2.8 SampleApp/REAL_ADS_SETUP.md

| Điểm | Đánh giá |
|------|----------|
| **Bước 1–4 + tóm tắt** | Rõ: lấy key AdMob, Info.plist, thêm Google Mobile Ads SPM, GADMobileAds.start(). |
| **Bảng key Info.plist** | Đủ GADApplicationIdentifier và các AdMob*UnitId. |
| **Lưu ý** | Giải thích rõ iOSAdSDK dùng mock; quảng cáo thật qua GAD* đã tích hợp trong FormatDetailViewController. |

**Không cần sửa** về nội dung; chỉ cần giữ đồng bộ nếu đổi tên key trong RealAdKeys.

---

## 3. Bảo mật / Rủi ro trong doc

| Điểm | Đánh giá |
|------|----------|
| **Secret** | README và REAL_ADS_SETUP không hướng dẫn hardcode key trong code; đều ghi Info.plist / configure. |
| **Rủi ro** | README có section “Risks” (App Open frequency, show only after didLoad, Native data-only, Playable HTTPS). |

**Không có vấn đề** về lộ secret trong doc.

---

## 4. Đồng bộ doc ↔ code

| Thay đổi code đã có | Doc cần cập nhật |
|---------------------|-------------------|
| `InterstitialAdProtocol`, `SDK.makeInterstitialAd()` | README Phase 3, bảng Key types; ARCHITECTURE (optional). |
| `LoadOptions`, `ShowOptions` | README: mục Options / Protocol-based API. |
| `show(options:completion:)`, `onDismiss` | README Phase 3 (ví dụ hoặc subsection). |
| `InterstitialAdDelegate` parameter `InterstitialAdProtocol` | README Phase 3 (chữ ký delegate). |
| SampleApp dùng InterstitialAdProtocol | SampleApp/README, HUONG-DAN-CHAY (1 câu). |
| Refactor 1.0.0+ | CHANGELOG: entry mới (1.1.0 hoặc Unreleased). |

---

## 5. Tóm tắt mức độ

| Mức độ | Nội dung |
|--------|----------|
| **Critical** | Không có. |
| **Nên sửa** | 1) README: cập nhật Phase 3 (Interstitial) với InterstitialAdProtocol, makeInterstitialAd(), LoadOptions, ShowOptions, show(options:completion:). 2) CHANGELOG: thêm entry cho refactor protocol/options. |
| **Optional** | 1) README: thêm subsection ngắn “Protocol-based API & options”. 2) ARCHITECTURE: 1 câu về protocol/factory. 3) SampleApp/README và HUONG-DAN-CHAY: 1 câu về sample dùng protocol cho Interstitial. |

---

## 6. Gợi ý cập nhật cụ thể

### 6.1 README.md – Phase 3 (Interstitial), thêm đoạn

Sau đoạn “Implement InterstitialAdDelegate...” có thể thêm:

```markdown
**Protocol-based API (recommended):** Use `InterstitialAdProtocol` and the factory so your app depends only on the protocol:

```swift
var interstitialAd: InterstitialAdProtocol?
interstitialAd = SDK.makeInterstitialAd()
interstitialAd?.delegate = self
interstitialAd?.load(placementId: "your-interstitial-placement-id")
// or: interstitialAd?.load(options: LoadOptions(placementId: "your-interstitial-placement-id"))
// In delegate interstitialAdDidLoad(_ ad: InterstitialAdProtocol):
ad.show(from: self)
// Or with callback: ad.show(options: .from(self, onDismiss: { ... }), completion: { _ in })
```
```

Và trong bảng Key types (Phase 3): thêm “`InterstitialAdProtocol`, `LoadOptions`, `ShowOptions`” trong cột Key types.

### 6.2 CHANGELOG.md – entry mới

```markdown
## 1.1.0 (hoặc Unreleased)

- **Interstitial:** Added protocol-based API: `InterstitialAdProtocol`, `SDK.makeInterstitialAd()`, `LoadOptions`, `ShowOptions`, `show(options:completion:)` with `onDismiss` callback. `InterstitialAdDelegate` methods now take `InterstitialAdProtocol` (breaking change for delegate parameter type).
```

---

## 7. Kết luận

- **Doc và hướng dẫn** đã đủ để tích hợp SDK, chạy Sample App, và cấu hình AdMob thật.
- **Thiếu đồng bộ** chủ yếu với refactor mới: protocol, options, callback — nên cập nhật README và CHANGELOG theo mức “Nên sửa” trên; các mục Optional giúp doc nhất quán với kiến trúc và sample code.
