//
//  BeneficiaryFormPresenter.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol BeneficiaryFormView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showErrorMessage(_ message: String)
    func showTitle(_ title: String, saveTitle: String)
    func fillForm(name: String, lastName: String, accountNumber: String, alias: String)
    func showNameError(_ message: String?)
    func showLastNameError(_ message: String?)
    func showAccountError(_ message: String?)
    func showAliasError(_ message: String?)
}

/// Sirve para alta y edición: si recibe un beneficiario, hace `PUT`; si no, `POST`.
final class BeneficiaryFormPresenter {
    weak var view: BeneficiaryFormView?

    private let repository: BeneficiaryRepositoryProtocol
    private let beneficiary: Beneficiary?
    private let onSaved: () -> Void

    init(repository: BeneficiaryRepositoryProtocol,
         beneficiary: Beneficiary?,
         onSaved: @escaping () -> Void) {
        self.repository = repository
        self.beneficiary = beneficiary
        self.onSaved = onSaved
    }

    func viewDidLoad() {
        guard let beneficiary = beneficiary else {
            view?.showTitle("Nuevo beneficiario", saveTitle: "Agregar")
            return
        }

        view?.showTitle("Editar beneficiario", saveTitle: "Guardar cambios")
        view?.fillForm(name: beneficiary.name,
                       lastName: beneficiary.lastName,
                       accountNumber: beneficiary.accountNumber,
                       alias: beneficiary.alias)
    }

    func didTapSave(name: String, lastName: String, accountNumber: String, alias: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let accountNumber = accountNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let alias = alias.trimmingCharacters(in: .whitespacesAndNewlines)

        guard validate(name: name, lastName: lastName, accountNumber: accountNumber, alias: alias) else {
            return
        }

        let input = BeneficiaryInput(name: name,
                                     lastName: lastName,
                                     accountNumber: accountNumber,
                                     alias: alias)

        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                if let existing = self.beneficiary {
                    let updated = try await self.repository.update(id: existing.id, input: input)
                    print("👥 [Beneficiario] PUT /beneficiaries/\(updated.id) → \(updated.alias)")
                } else {
                    let created = try await self.repository.create(input)
                    print("👥 [Beneficiario] POST /beneficiaries → \(created.id) · \(created.alias)")
                }

                self.view?.manageLoader(false)
                self.onSaved()
            } catch {
                let code = (error as? APIError)?.code?.rawCode ?? "sin código"
                print("👥 [Beneficiario] error · \(code) · \(error.localizedDescription)")

                self.view?.manageLoader(false)
                self.view?.showErrorMessage(error.localizedDescription)
            }
        }
    }

    // MARK: - Validación

    /// La API responde `invalid_body` si falta un campo; esto lo atrapa antes
    /// de gastar la llamada y marca cuál campo falla.
    private func validate(name: String, lastName: String, accountNumber: String, alias: String) -> Bool {
        var isValid = true

        if name.isEmpty {
            view?.showNameError("El nombre es obligatorio")
            isValid = false
        } else {
            view?.showNameError(nil)
        }

        if lastName.isEmpty {
            view?.showLastNameError("El apellido es obligatorio")
            isValid = false
        } else {
            view?.showLastNameError(nil)
        }

        if accountNumber.isEmpty {
            view?.showAccountError("El número de cuenta es obligatorio")
            isValid = false
        } else if !accountNumber.allSatisfy(\.isNumber) {
            view?.showAccountError("El número de cuenta solo puede tener dígitos")
            isValid = false
        } else {
            view?.showAccountError(nil)
        }

        if alias.isEmpty {
            view?.showAliasError("El alias es obligatorio")
            isValid = false
        } else {
            view?.showAliasError(nil)
        }

        return isValid
    }
}
