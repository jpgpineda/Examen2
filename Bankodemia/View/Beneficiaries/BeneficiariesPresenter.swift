//
//  BeneficiariesPresenter.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol BeneficiariesView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showErrorMessage(_ message: String)
    func showBeneficiaries(_ items: [BeneficiaryItem])
    func confirmDelete(_ item: BeneficiaryItem)
}

/// Beneficiario ya formateado para la celda.
struct BeneficiaryItem: Equatable {
    let id: String
    let alias: String
    let fullName: String
    let accountNumber: String
}

final class BeneficiariesPresenter {
    weak var view: BeneficiariesView?

    private let repository: BeneficiaryRepositoryProtocol
    private let onAddBeneficiary: () -> Void
    private let onEditBeneficiary: (Beneficiary) -> Void

    private var beneficiaries: [Beneficiary] = []
    private var loadTask: Task<Void, Never>?

    init(repository: BeneficiaryRepositoryProtocol,
         onAddBeneficiary: @escaping () -> Void,
         onEditBeneficiary: @escaping (Beneficiary) -> Void) {
        self.repository = repository
        self.onAddBeneficiary = onAddBeneficiary
        self.onEditBeneficiary = onEditBeneficiary
    }

    /// Se recarga al volver del formulario, por eso cuelga de viewWillAppear.
    func viewWillAppear() {
        loadtrmps()
    }

    func didTapAdd() {
        onAddBeneficiary()
    }

    func didSelectItem(at index: Int) {
        guard beneficiaries.indices.contains(index) else { return }
        onEditBeneficiary(beneficiaries[index])
    }

    func didRequestDelete(at index: Int) {
        guard beneficiaries.indices.contains(index) else { return }
        view?.confirmDelete(Self.item(from: beneficiaries[index]))
    }

    func deleteConfirmed(id: String) {
        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                let result = try await self.repository.delete(id: id)
                print("👥 [Beneficiarios] DELETE /beneficiaries/\(result.id) → deleted: \(result.deleted)")

                self.view?.manageLoader(false)
                self.loadtrmps()
            } catch {
                self.handle(error)
            }
        }
    }

    // MARK: - Carga

    private func loadtrmps() {
        loadTask?.cancel()
        view?.manageLoader(true)

        loadTask = Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                let list = try await self.repository.fetchAll()
                print("👥 [Beneficiarios] GET /beneficiaries → \(list.count) beneficiario(s)")

                self.beneficiaries = list
                self.view?.showBeneficiaries(list.map(Self.item(from:)))
                self.view?.manageLoader(false)
            } catch is CancellationError {
                return
            } catch {
                self.handle(error)
            }
        }
    }

    private func handle(_ error: Error) {
        let code = (error as? APIError)?.code?.rawCode ?? "sin código"
        print("👥 [Beneficiarios] error · \(code) · \(error.localizedDescription)")

        view?.manageLoader(false)
        view?.showErrorMessage(error.localizedDescription)
    }

    deinit {
        loadTask?.cancel()
    }

    private static func item(from beneficiary: Beneficiary) -> BeneficiaryItem {
        BeneficiaryItem(id: beneficiary.id,
                        alias: beneficiary.alias,
                        fullName: beneficiary.fullName,
                        accountNumber: beneficiary.accountNumber)
    }
}
