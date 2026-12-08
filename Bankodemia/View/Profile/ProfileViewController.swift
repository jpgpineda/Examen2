//
//  ProfileViewController.swift
//  Bankodemia
//

import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var lastNameLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var bornDateLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var balanceLabel: UILabel!
    @IBOutlet weak var accountStatusLabel: UILabel!

    private let presenter: ProfilePresenter

    init(presenter: ProfilePresenter) {
        self.presenter = presenter
        super.init(nibName: "ProfileViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        presenter.viewDidLoad()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // El título vive en el XIB, igual que en Home y Beneficiarios.
        navigationController?.setNavigationBarHidden(true, animated: animated)
        presenter.viewWillAppear()
    }

    @IBAction func logoutTapped(_ sender: UIButton) {
        presenter.didTapLogout()
    }
}

// MARK: - ProfileView

extension ProfileViewController: ProfileView {
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showProfile(_ item: ProfileItem) {
        nameLabel.text = item.name
        lastNameLabel.text = item.lastName
        userNameLabel.text = item.userName
        emailLabel.text = item.email
        phoneLabel.text = item.phone
        bornDateLabel.text = item.bornDate
        genreLabel.text = item.genre
    }

    func showStatusMessage(_ message: String?) {
        statusLabel.text = message
        statusLabel.isHidden = message == nil
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showAccount(number: String, balance: String) {
        accountNumberLabel.text = number
        balanceLabel.text = balance
    }

    func showAccountMessage(_ message: String?) {
        accountStatusLabel.text = message
        accountStatusLabel.isHidden = message == nil
    }
}
