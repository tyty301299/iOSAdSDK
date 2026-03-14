import UIKit
import iOSAdSDK

enum AdFormatItem: Int, CaseIterable {
    case banner = 0
    case mrec
    case adaptive
    case sticky
    case interstitial
    case appOpen
    case rewarded
    case rewardedInterstitial
    case native
    case nativeBanner
    case inStreamVideo
    case playable

    var title: String {
        switch self {
        case .banner: return "Banner"
        case .mrec: return "MREC"
        case .adaptive: return "Adaptive Banner"
        case .sticky: return "Sticky Banner"
        case .interstitial: return "Interstitial"
        case .appOpen: return "App Open"
        case .rewarded: return "Rewarded"
        case .rewardedInterstitial: return "Rewarded Interstitial"
        case .native: return "Native"
        case .nativeBanner: return "Native Banner"
        case .inStreamVideo: return "In-stream Video"
        case .playable: return "Playable"
        }
    }
}

final class MainViewController: UIViewController {

    private let tableViewController = UITableViewController(style: .plain)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Ad Formats"
        view.backgroundColor = .systemBackground

        let table = tableViewController.tableView!
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        addChild(tableViewController)
        view.addSubview(table)
        tableViewController.didMove(toParent: self)
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension MainViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        AdFormatItem.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.text = AdFormatItem(rawValue: indexPath.row)?.title ?? ""
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let format = AdFormatItem(rawValue: indexPath.row) else { return }
        let detail = FormatDetailViewController(format: format)
        navigationController?.pushViewController(detail, animated: true)
    }
}
