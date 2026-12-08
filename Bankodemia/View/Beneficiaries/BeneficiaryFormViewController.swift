//
//  BeneficiaryFormViewController.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class BeneficiaryFormViewController: UIViewController {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var nameErrorLabel: UILabel!
    @IBOutlet weak var lastNameTextField: UITextField!
    @IBOutlet weak var lastNameErrorLabel: UILabel!
    @IBOutlet weak var accountNumberTextField: UITextField!
    @IBOutlet weak var accountErrorLabel: UILabel!
    @IBOutlet weak var aliasTextField: UITextField!
    @IBOutlet weak var aliasErrorLabel: UILabel!
    @IBOutlet weak var saveButton: UIButton!

    private let presenter: BeneficiaryFormPresenter

    init(presenter: BeneficiaryFormPresenter) {
        self.presenter = presenter
        super.init(nibName: "BeneficiaryFormViewController", bundle: nil)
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
        // Aquí sí hace falta la barra: es la que trae el botón de regresar.
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        view.endEditing(true)
    }

    @IBAction func saveTapped(_ sender: UIButton) {
        view.endEditing(true)
        presenter.didTapSave(name: nameTextField.text ?? "",
                             lastName: lastNameTextField.text ?? "",
                             accountNumber: accountNumberTextField.text ?? "",
                             alias: aliasTextField.text ?? "")
    }
}

// MARK: - BeneficiaryFormView

extension BeneficiaryFormViewController: BeneficiaryFormView {
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showTitle(_ title: String, saveTitle: String) {
        titleLabel.text = title

        if saveButton.configuration != nil {
            saveButton.configuration?.title = saveTitle
        } else {
            saveButton.setTitle(saveTitle, for: .normal)
        }
    }

    func fillForm(name: String, lastName: String, accountNumber: String, alias: String) {
        nameTextField.text = name
        lastNameTextField.text = lastName
        accountNumberTextField.text = accountNumber
        aliasTextField.text = alias
    }

    func showNameError(_ message: String?) {
        nameErrorLabel.text = message
        nameErrorLabel.isHidden = message == nil
    }

    func showLastNameError(_ message: String?) {
        lastNameErrorLabel.text = message
        lastNameErrorLabel.isHidden = message == nil
    }

    func showAccountError(_ message: String?) {
        accountErrorLabel.text = message
        accountErrorLabel.isHidden = message == nil
    }

    func showAliasError(_ message: String?) {
        aliasErrorLabel.text = message
        aliasErrorLabel.isHidden = message == nil
    }
}
