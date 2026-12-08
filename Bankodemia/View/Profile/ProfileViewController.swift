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
    }
}

// MARK: - ProfileView

extension ProfileViewController: ProfileView {
    func showProfile(_ item: ProfileItem) {
        nameLabel.text = item.name
        lastNameLabel.text = item.lastName
        userNameLabel.text = item.userName
        emailLabel.text = item.email
        phoneLabel.text = item.phone
        bornDateLabel.text = item.bornDate
        genreLabel.text = item.genre
    }
}
