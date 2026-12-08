//
//  ProfileViewController.swift
//  Bankodemia
//

import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var balanceLabel: UILabel!
    @IBOutlet weak var profileMessageLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var lastNameLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var bornDateLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!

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
        presenter.viewWillAppear()
    }

    @IBAction func logoutTapped(_ sender: UIButton) {
        presenter.didTapLogout()
    }

    private var profileLabels: [UILabel] {
        [nameLabel, lastNameLabel, userNameLabel, emailLabel, phoneLabel, bornDateLabel, genreLabel]
    }
}

extension ProfileViewController: ProfileView {
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showProfile(_ profile: ProfileItem) {
        profileMessageLabel.isHidden = true
        nameLabel.text = profile.name
        lastNameLabel.text = profile.lastName
        userNameLabel.text = profile.userName
        emailLabel.text = profile.email
        phoneLabel.text = profile.phone
        bornDateLabel.text = profile.bornDate
        genreLabel.text = profile.genre
    }

    func showProfileUnavailable(_ message: String) {
        profileMessageLabel.text = message
        profileMessageLabel.isHidden = false
        profileLabels.forEach { $0.text = "—" }
    }

    func showAccount(number: String, balance: String) {
        accountNumberLabel.text = number
        balanceLabel.text = balance
    }

    func showAccountUnavailable(_ message: String) {
        accountNumberLabel.text = message
        balanceLabel.text = "—"
    }
}
