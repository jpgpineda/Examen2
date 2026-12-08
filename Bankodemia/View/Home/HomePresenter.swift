//
//  HomePresenter.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol HomeView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showErrorMessage(_ message: String)
    func showMessage(title: String, message: String)
    func showGreeting(email: String)
    func showAccount(number: String, balance: String, isBalanceHidden: Bool)
    func showTransactions(_ items: [HomeTransactionItem])
    func askDepositAmount()
    func askBeneficiary(_ options: [BeneficiaryOption])
    func askTransferDetails(beneficiaryId: String, beneficiaryName: String)
    func showMoreOptions(accountNumber: String)
}

/// Movimiento ya formateado para pintarse. El presenter se encarga del formato
/// para que la celda no tenga que saber de centavos ni de timestamps de Firestore.
struct HomeTransactionItem: Equatable {
    let id: String
    let title: String
    let detail: String
    let amount: String
    let isIncoming: Bool
}

/// Beneficiario reducido a lo que necesita el selector de transferencia.
struct BeneficiaryOption: Equatable {
    let id: String
    let title: String
}

final class HomePresenter {
    weak var view: HomeView?

    private let authRepository: AuthRepositoryProtocol
    private let accountRepository: AccountRepositoryProtocol
    private let beneficiaryRepository: BeneficiaryRepositoryProtocol
    private let transactionRepository: TransactionRepositoryProtocol

    private var accountNumber = "—"
    private var balanceInCents = 0
    private var isBalanceHidden = false

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        return formatter
    }()

    init(authRepository: AuthRepositoryProtocol,
         accountRepository: AccountRepositoryProtocol,
         beneficiaryRepository: BeneficiaryRepositoryProtocol,
         transactionRepository: TransactionRepositoryProtocol) {
        self.authRepository = authRepository
        self.accountRepository = accountRepository
        self.beneficiaryRepository = beneficiaryRepository
        self.transactionRepository = transactionRepository
    }

    // MARK: - Ciclo de vida

    func viewDidLoad() {
        view?.showGreeting(email: authRepository.currentUser?.email ?? "")
    }

    /// La carga cuelga de viewWillAppear y no de viewDidLoad: así el saldo se
    /// refresca al volver de otra pestaña y la petición no arranca antes de que
    /// la vista esté montada.
    func viewWillAppear() {
        loadDashboard()
    }

    func didTapRefresh() {
        loadDashboard()
    }

    // MARK: - Saldo

    func didTapToggleBalance() {
        isBalanceHidden.toggle()
        renderAccount()
    }

    // MARK: - Depositar (PUT /account)

    func didTapDeposit() {
        view?.askDepositAmount()
    }

    func deposit(amountText: String) {
        guard let cents = Money.cents(from: amountText) else {
            view?.showErrorMessage("El monto no es válido. Escribe una cantidad mayor a cero, por ejemplo 500.00")
            return
        }

        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                let account = try await self.accountRepository.fund(amount: cents)
                self.apply(account)
                self.view?.manageLoader(false)
                self.view?.showMessage(title: "Depósito realizado",
                                       message: "Tu nuevo saldo es \(Money.formatted(cents: account.balance)).")
                self.loadDashboard()
            } catch {
                self.handle(error)
            }
        }
    }

    // MARK: - Transferir (POST /transaction)

    func didTapTransfer() {
        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                let beneficiaries = try await self.beneficiaryRepository.fetchAll()
                self.view?.manageLoader(false)

                guard !beneficiaries.isEmpty else {
                    self.view?.showMessage(title: "Sin beneficiarios",
                                           message: "Agrega uno en la pestaña Beneficiarios antes de transferir.")
                    return
                }

                self.view?.askBeneficiary(beneficiaries.map {
                    BeneficiaryOption(id: $0.id, title: "\($0.alias) · \($0.accountNumber)")
                })
            } catch {
                self.handle(error)
            }
        }
    }

    func didPickBeneficiary(id: String, name: String) {
        view?.askTransferDetails(beneficiaryId: id, beneficiaryName: name)
    }

    func transfer(beneficiaryId: String, amountText: String, concept: String?) {
        guard let cents = Money.cents(from: amountText) else {
            view?.showErrorMessage("El monto no es válido. Escribe una cantidad mayor a cero, por ejemplo 250.00")
            return
        }

        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                let transaction = try await self.transactionRepository.transfer(toBeneficiaryId: beneficiaryId,
                                                                                amount: cents,
                                                                                description: concept)
                print("🧾 [Home] POST /transaction → \(transaction.id) por \(Money.formatted(cents: transaction.amount))")

                self.view?.manageLoader(false)
                self.view?.showMessage(title: "Transferencia enviada",
                                       message: "Enviaste \(Money.formatted(cents: transaction.amount)) a la cuenta \(transaction.toAccount).")
                self.loadDashboard()
            } catch {
                self.handle(error)
            }
        }
    }

    // MARK: - Más

    func didTapMore() {
        view?.showMoreOptions(accountNumber: accountNumber)
    }

    // MARK: - Carga

    private func loadDashboard() {
        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            do {
                // El orden importa: `GET /transaction` responde `no_account`
                // si la cuenta todavía no existe, así que primero se asegura.
                let account = try await self.accountRepository.fetchOrCreateAccount()
                self.apply(account)

                let transactions = try await self.transactionRepository.fetchHistory()
                Self.log(transactions)

                self.view?.showTransactions(transactions.map(Self.item(from:)))
                self.view?.manageLoader(false)
            } catch {
                self.handle(error)
            }
        }
    }

    private func apply(_ account: Account) {
        accountNumber = account.accountNumber
        balanceInCents = account.balance
        renderAccount()
    }

    private func renderAccount() {
        view?.showAccount(number: "Cuenta \(accountNumber)",
                          balance: isBalanceHidden ? "••••••" : Money.formatted(cents: balanceInCents),
                          isBalanceHidden: isBalanceHidden)
    }

    private func handle(_ error: Error) {
        let code = (error as? APIError)?.code?.rawCode ?? "sin código"
        print("🧾 [Home] error · \(code) · \(error.localizedDescription)")

        view?.manageLoader(false)
        view?.showErrorMessage(error.localizedDescription)
    }

    // MARK: - Mapeo a la vista

    private static func item(from transaction: Transaction) -> HomeTransactionItem {
        let counterparty = transaction.isIncoming ? transaction.fromAccount : transaction.toAccount
        let date = transaction.date.map { dateFormatter.string(from: $0.date) } ?? "Sin fecha"

        return HomeTransactionItem(
            id: transaction.id,
            title: transaction.description ?? (transaction.isIncoming ? "Depósito recibido" : "Transferencia enviada"),
            detail: "\(date) · \(transaction.isIncoming ? "de" : "a") \(counterparty)",
            amount: Money.formatted(cents: transaction.amount, isIncoming: transaction.isIncoming),
            isIncoming: transaction.isIncoming
        )
    }

    // MARK: - Log de la llamada a /transaction

    /// El JSON crudo lo imprime `APIClient` cuando `ApiConfig.isLoggingEnabled`
    /// está activo; esto es la versión ya decodificada, para confirmar el mapeo.
    private static func log(_ transactions: [Transaction]) {
        print("🧾 [Home] GET /transaction → \(transactions.count) movimiento(s)")

        guard !transactions.isEmpty else {
            print("   (sin movimientos todavía: deposita o haz una transferencia)")
            return
        }

        for transaction in transactions {
            let date = transaction.date.map { dateFormatter.string(from: $0.date) } ?? "sin fecha"
            let amount = Money.formatted(cents: transaction.amount, isIncoming: transaction.isIncoming)
            let arrow = transaction.isIncoming ? "←" : "→"
            let direction = transaction.direction?.rawValue.uppercased() ?? "?"

            print("   • \(date)  \(amount)  [\(direction)]  \(transaction.fromAccount) \(arrow) \(transaction.toAccount)")
            print("     concepto: \(transaction.description ?? "sin concepto") · estado: \(transaction.status ?? "—") · id: \(transaction.id)")
        }
    }
}
