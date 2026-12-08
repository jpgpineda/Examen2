//
//  HomeViewController.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class HomeViewController: UIViewController {
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var balanceLabel: UILabel!
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var toggleBalanceButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!

    private let presenter: HomePresenter
    private var items: [HomeTransactionItem] = []

    init(presenter: HomePresenter) {
        self.presenter = presenter
        super.init(nibName: "HomeViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(TransactionCell.nib,
                           forCellReuseIdentifier: TransactionCell.reuseIdentifier)
        presenter.viewDidLoad()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Home tiene su propio encabezado en el XIB; la barra solo estorba.
        navigationController?.setNavigationBarHidden(true, animated: animated)
        presenter.viewWillAppear()
    }

    // MARK: - Acciones del XIB

    @IBAction func toggleBalanceTapped(_ sender: UIButton) {
        presenter.didTapToggleBalance()
    }

    @IBAction func depositTapped(_ sender: UIButton) {
        presenter.didTapDeposit()
    }

    @IBAction func transferTapped(_ sender: UIButton) {
        presenter.didTapTransfer()
    }

    @IBAction func moreTapped(_ sender: UIButton) {
        presenter.didTapMore()
    }

    private func presentAsPopoverIfNeeded(_ controller: UIAlertController) {
        controller.popoverPresentationController?.sourceView = view
        controller.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX,
                                                                      y: view.bounds.midY,
                                                                      width: 0,
                                                                      height: 0)
    }
}

// MARK: - HomeView

extension HomeViewController: HomeView {
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        showErrorAlert(message: message)
    }

    func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }

    func showGreeting(email: String) {
        emailLabel.text = email.isEmpty ? "Bienvenido de vuelta" : email
    }

    func showAccount(number: String, balance: String, isBalanceHidden: Bool) {
        accountNumberLabel.text = number
        balanceLabel.text = balance
        toggleBalanceButton.setImage(UIImage(systemName: isBalanceHidden ? "eye.slash" : "eye"),
                                     for: .normal)
    }

    func showTransactions(_ items: [HomeTransactionItem]) {
        self.items = items
        tableView.reloadData()

        #if DEBUG
        print("🩺 [Home] en ventana: \(view.window != nil) · frame: \(view.frame) · loader pegado: \(hasStuckLoader) · filas: \(items.count)")
        #endif

        emptyStateLabel.isHidden = !items.isEmpty
        emptyStateLabel.text = "Todavía no tienes movimientos.\nDeposita o transfiere para verlos aquí."
    }

    func askDepositAmount() {
        let alert = UIAlertController(title: "Depositar",
                                      message: "¿Cuánto quieres abonar a tu cuenta?",
                                      preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "0.00"
            field.keyboardType = .decimalPad
        }
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Depositar", style: .default) { [weak self, weak alert] _ in
            self?.presenter.deposit(amountText: alert?.textFields?.first?.text ?? "")
        })
        present(alert, animated: true)
    }

    func askBeneficiary(_ options: [BeneficiaryOption]) {
        let sheet = UIAlertController(title: "Transferir a",
                                      message: nil,
                                      preferredStyle: .actionSheet)
        for option in options {
            sheet.addAction(UIAlertAction(title: option.title, style: .default) { [weak self] _ in
                self?.presenter.didPickBeneficiary(id: option.id, name: option.title)
            })
        }
        sheet.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        presentAsPopoverIfNeeded(sheet)
        present(sheet, animated: true)
    }

    func askTransferDetails(beneficiaryId: String, beneficiaryName: String) {
        let alert = UIAlertController(title: "Transferir",
                                      message: "Para \(beneficiaryName)",
                                      preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "Monto, ej. 250.00"
            field.keyboardType = .decimalPad
        }
        alert.addTextField { field in
            field.placeholder = "Concepto (opcional)"
        }
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Enviar", style: .default) { [weak self, weak alert] _ in
            let amount = alert?.textFields?.first?.text ?? ""
            let concept = alert?.textFields?.last?.text
            let trimmed = concept?.trimmingCharacters(in: .whitespacesAndNewlines)

            self?.presenter.transfer(beneficiaryId: beneficiaryId,
                                     amountText: amount,
                                     concept: (trimmed?.isEmpty ?? true) ? nil : trimmed)
        })
        present(alert, animated: true)
    }

    func showMoreOptions(accountNumber: String) {
        let sheet = UIAlertController(title: "Más opciones",
                                      message: "Cuenta \(accountNumber)",
                                      preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Copiar número de cuenta", style: .default) { _ in
            UIPasteboard.general.string = accountNumber
        })
        sheet.addAction(UIAlertAction(title: "Actualizar", style: .default) { [weak self] _ in
            self?.presenter.didTapRefresh()
        })
        sheet.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        presentAsPopoverIfNeeded(sheet)
        present(sheet, animated: true)
    }
}

// MARK: - UITableView

extension HomeViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TransactionCell.reuseIdentifier,
                                                       for: indexPath) as? TransactionCell else {
            return UITableViewCell()
        }
        cell.configure(with: items[indexPath.row])
        return cell
    }
}

extension HomeViewController: UITableViewDelegate {}
