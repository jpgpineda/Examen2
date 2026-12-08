//
//  ProfileViewController.swift
//  Bankodemia
//
//  Created by Facultad de Contaduría y Administración on 08/12/26.
//

import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var lastNameLabel: UILabel!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var phoneLabel: UILabel!
    @IBOutlet private weak var bornDateLabel: UILabel!
    @IBOutlet private weak var genreLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var logoutButton: UIButton!

    var presenter: ProfilePresenter?

    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Perfil"
        statusLabel?.isHidden = true
        activityIndicator?.hidesWhenStopped = true
        presenter?.viewDidLoad()
    }

    @IBAction private func logoutButtonTapped(_ sender: UIButton) {
        presenter?.didTapLogout()
    }
}

extension ProfileViewController: ProfileViewProtocol {
    func setLoading(_ isLoading: Bool) {
        if isLoading {
            statusLabel?.isHidden = true
            activityIndicator?.startAnimating()
        } else {
            activityIndicator?.stopAnimating()
        }
        logoutButton?.isEnabled = !isLoading
    }

    func showProfile(_ profile: UserProfile) {
        statusLabel?.isHidden = true
        nameLabel?.text = profile.name
        lastNameLabel?.text = profile.lastName
        userNameLabel?.text = profile.userName
        emailLabel?.text = profile.email
        phoneLabel?.text = profile.phone
        bornDateLabel?.text = dateFormatter.string(from: profile.bornDate)
        genreLabel?.text = profile.genre.rawValue
    }

    func showEmptyProfile(message: String) {
        statusLabel?.text = message
        statusLabel?.isHidden = false
    }

    func showError(message: String) {
        statusLabel?.text = message
        statusLabel?.isHidden = false

        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
        // Do any additional setup after loading the view.
    


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */


