//
//  ProfileViewController.swift
//  Bankodemia
//
//  Created by Facultad de Contaduría y Administración on 08/12/26.
//


import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var lastNameLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var bornDateLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var balanceLabel: UILabel!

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
    private static let placeholder = "—"

    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showProfile(_ item: ProfileItem) {
        messageLabel.isHidden = true
        messageLabel.text = nil
        nameLabel.text = item.name
        lastNameLabel.text = item.lastName
        userNameLabel.text = item.userName
        emailLabel.text = item.email
        phoneLabel.text = item.phone
        bornDateLabel.text = item.bornDate
        genreLabel.text = item.genre
    }

    func showProfileMessage(_ message: String) {
        messageLabel.text = message
        messageLabel.isHidden = false
        [nameLabel, lastNameLabel, userNameLabel, emailLabel,
         phoneLabel, bornDateLabel, genreLabel].forEach { $0?.text = Self.placeholder }
    }

    func showAccount(number: String, balance: String) {
        accountNumberLabel.text = number
        balanceLabel.text = balance
    }

    func showAccountMessage(_ message: String) {
        accountNumberLabel.text = message
        balanceLabel.text = Self.placeholder
    }
}
