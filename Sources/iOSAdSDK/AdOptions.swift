import UIKit

// MARK: - Load options (mở rộng sau: extraParams, requestOptions…)

/// Tham số cho lệnh load ad. Hiện chỉ placementId; sau có thể thêm extraParams.
public struct LoadOptions: Sendable {
    public let placementId: String

    public init(placementId: String) {
        self.placementId = placementId
    }

    /// Rút gọn: load(placementId: "id") tương đương load(options: LoadOptions(placementId: "id")).
    public static func with(placementId: String) -> LoadOptions {
        LoadOptions(placementId: placementId)
    }
}

// MARK: - Show options (viewController, animated, callback khi dismiss)

/// Tham số cho lệnh show ad. Truyền viewController và optional callback khi đóng.
public struct ShowOptions {
    /// View controller dùng để present ad.
    public let viewController: UIViewController
    /// Có animate khi present/dismiss hay không.
    public let animated: Bool
    /// Gọi khi ad đã dismiss (trên main queue). Dùng khi không cần dùng delegate didDismiss.
    public let onDismiss: (() -> Void)?

    public init(
        viewController: UIViewController,
        animated: Bool = true,
        onDismiss: (() -> Void)? = nil
    ) {
        self.viewController = viewController
        self.animated = animated
        self.onDismiss = onDismiss
    }

    /// Rút gọn: show(from: vc) tương đương show(options: ShowOptions(viewController: vc)).
    public static func from(
        _ viewController: UIViewController,
        animated: Bool = true,
        onDismiss: (() -> Void)? = nil
    ) -> ShowOptions {
        ShowOptions(
            viewController: viewController,
            animated: animated,
            onDismiss: onDismiss
        )
    }
}
