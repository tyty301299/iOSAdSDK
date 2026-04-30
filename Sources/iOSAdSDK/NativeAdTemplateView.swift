import UIKit

/// View chuẩn để render quảng cáo Native.
public class NativeAdTemplateView: UIView {
    
    public let titleLabel = UILabel()
    public let bodyLabel = UILabel()
    public let iconImageView = UIImageView()
    public let callToActionButton = UIButton(type: .system)
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .white
        
        titleLabel.font = .boldSystemFont(ofSize: 16)
        bodyLabel.font = .systemFont(ofSize: 14)
        bodyLabel.textColor = .darkGray
        bodyLabel.numberOfLines = 2
        
        iconImageView.contentMode = .scaleAspectFill
        iconImageView.clipsToBounds = true
        iconImageView.layer.cornerRadius = 8
        iconImageView.backgroundColor = .lightGray
        
        callToActionButton.backgroundColor = .systemBlue
        callToActionButton.setTitleColor(.white, for: .normal)
        callToActionButton.layer.cornerRadius = 4
        callToActionButton.titleLabel?.font = .boldSystemFont(ofSize: 14)
        
        addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(bodyLabel)
        addSubview(callToActionButton)
        
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        bodyLabel.translatesAutoresizingMaskIntoConstraints = false
        callToActionButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            iconImageView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            iconImageView.widthAnchor.constraint(equalToConstant: 40),
            iconImageView.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            
            bodyLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 8),
            bodyLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            bodyLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            
            callToActionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            callToActionButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            callToActionButton.widthAnchor.constraint(equalToConstant: 80),
            callToActionButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    public func bind(data: NativeAdData) {
        titleLabel.text = data.headline
        bodyLabel.text = data.body
        callToActionButton.setTitle(data.ctaText, for: .normal)
        // Icon tải thực tế sẽ dùng Kingfisher/SDWebImage, ở đây giả lập
        if let iconUrlString = data.iconURL, let iconUrl = URL(string: iconUrlString) {
            // Lấy async hoặc dùng thư viện
        }
    }
}
