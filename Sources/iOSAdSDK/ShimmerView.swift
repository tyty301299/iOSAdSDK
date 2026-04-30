import UIKit

/// Hiệu ứng nhấp nháy xám dùng làm Placeholder khi đang tải quảng cáo.
public class ShimmerView: UIView {

    private let gradientLayer = CAGradientLayer()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupShimmer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupShimmer()
    }

    private func setupShimmer() {
        backgroundColor = UIColor(white: 0.9, alpha: 1.0)
        let lightColor = UIColor(white: 1.0, alpha: 0.5).cgColor
        let darkColor = UIColor(white: 0.9, alpha: 1.0).cgColor
        
        gradientLayer.colors = [darkColor, lightColor, darkColor]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        
        layer.addSublayer(gradientLayer)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    public func startAnimating() {
        let animation = CABasicAnimation(keyPath: "locations")
        animation.fromValue = [-1.0, -0.5, 0.0]
        animation.toValue = [1.0, 1.5, 2.0]
        animation.duration = 1.2
        animation.repeatCount = .infinity
        gradientLayer.add(animation, forKey: "shimmerAnimation")
    }

    public func stopAnimating() {
        gradientLayer.removeAnimation(forKey: "shimmerAnimation")
    }
}
