import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var lastNameLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var bornDateLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var balanceLabel: UILabel!
    @IBOutlet weak var profileStatusLabel: UILabel!
    @IBOutlet weak var accountStatusLabel: UILabel!
    @IBOutlet weak var logoutButton: UIButton!

    private let presenter: ProfilePresenter

    init(presenter: ProfilePresenter) {
        self.presenter = presenter
        super.init(nibName: "ProfileViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        presenter.viewWillAppear()
    }

    @IBAction func logoutTapped(_ sender: UIButton) {
        presenter.didTapLogout()
    }
}

extension ProfileViewController: ProfileView {
    func manageLoader(_ isLoading: Bool) {
        logoutButton.isEnabled = !isLoading
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showProfile(_ item: ProfileItem?) {
        nameLabel.text = item?.name ?? "—"
        lastNameLabel.text = item?.lastName ?? "—"
        userNameLabel.text = item?.userName ?? "—"
        emailLabel.text = item?.email ?? "—"
        phoneLabel.text = item?.phone ?? "—"
        bornDateLabel.text = item?.bornDate ?? "—"
        genreLabel.text = item?.genre ?? "—"
    }

    func showProfileStatus(_ message: String?) {
        profileStatusLabel.text = message
        profileStatusLabel.isHidden = message == nil
    }

    func showAccount(number: String, balance: String) {
        accountNumberLabel.text = number
        balanceLabel.text = balance
    }

    func showAccountStatus(_ message: String?) {
        accountStatusLabel.text = message
        accountStatusLabel.isHidden = message == nil
    }
}
