//
//  BeneficiariesViewController.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import UIKit

final class BeneficiariesViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!

    private let presenter: BeneficiariesPresenter
    private var items: [BeneficiaryItem] = []

    init(presenter: BeneficiariesPresenter) {
        self.presenter = presenter
        super.init(nibName: "BeneficiariesViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // La tabla también se configura aquí para que la pantalla no dependa
        // únicamente de las conexiones del XIB al entrar al tab.
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(BeneficiaryCell.nib,
                           forCellReuseIdentifier: BeneficiaryCell.reuseIdentifier)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // La lista tiene su propio título en el XIB; la barra solo aparece
        // en el formulario, que sí necesita el botón de regresar.
        navigationController?.setNavigationBarHidden(true, animated: animated)
        presenter.viewWillAppear()
    }

    @IBAction func addTapped(_ sender: UIButton) {
        presenter.didTapAdd()
    }
}

// MARK: - BeneficiariesView

extension BeneficiariesViewController: BeneficiariesView {
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showErrorMessage(_ message: String) {
        // El error también debe dejar un estado visible; de lo contrario,
        // después de ocultar el loader la pantalla queda vacía.
        self.items = []
        tableView.reloadData()
        emptyStateLabel.isHidden = false
        emptyStateLabel.text = "No se pudieron cargar los beneficiarios.\n\(message)"
        showErrorAlert(message: message)
    }

    func showBeneficiaries(_ items: [BeneficiaryItem]) {
        self.items = items
        tableView.reloadData()

        #if DEBUG
        print("🩺 [Beneficiarios] en ventana: \(view.window != nil) · frame: \(view.frame) · loader pegado: \(hasStuckLoader) · filas: \(items.count)")
        #endif

        emptyStateLabel.isHidden = !items.isEmpty
        emptyStateLabel.text = items.isEmpty
            ? "Todavía no tienes beneficiarios.\nToca Agregar para registrar el primero."
            : nil
    }

    func confirmDelete(_ item: BeneficiaryItem) {
        let alert = UIAlertController(title: "Borrar beneficiario",
                                      message: "¿Seguro que quieres borrar a \(item.alias)? Esta acción no se puede deshacer.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Borrar", style: .destructive) { [weak self] _ in
            self?.presenter.deleteConfirmed(id: item.id)
        })
        present(alert, animated: true)
    }
}

// MARK: - UITableView

extension BeneficiariesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BeneficiaryCell.reuseIdentifier,
                                                       for: indexPath) as? BeneficiaryCell else {
            return UITableViewCell()
        }
        cell.configure(with: items[indexPath.row])
        return cell
    }
}

extension BeneficiariesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didSelectItem(at: indexPath.row)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Borrar") { [weak self] _, _, completion in
            self?.presenter.didRequestDelete(at: indexPath.row)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
