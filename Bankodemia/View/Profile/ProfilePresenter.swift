//
//  ProfilePresenter.swift
//  Bankodemia
//

import Foundation

protocol ProfileView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showErrorMessage(_ message: String)
    func showProfile(_ profile: ProfileItem)
    func showProfileUnavailable(_ message: String)
    func showAccount(number: String, balance: String)
    func showAccountUnavailable(_ message: String)
}

struct ProfileItem: Equatable {
    let name: String
    let lastName: String
    let userName: String
    let email: String
    let phone: String
    let bornDate: String
    let genre: String
}

final class ProfilePresenter {
    weak var view: ProfileView?

    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let accountRepository: AccountRepositoryProtocol
    private let onLogout: () -> Void

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()

    init(authRepository: AuthRepositoryProtocol,
         userRepository: UserRepositoryProtocol,
         accountRepository: AccountRepositoryProtocol,
         onLogout: @escaping () -> Void) {
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.accountRepository = accountRepository
        self.onLogout = onLogout
    }

    func viewWillAppear() {
        load()
    }


    func didTapLogout() {
        do {
            try authRepository.signOut()
            onLogout()
        } catch {
            view?.showErrorMessage(error.localizedDescription)
        }
    }


    private func load() {
        guard let userId = authRepository.currentUser?.id else {
            view?.showErrorMessage("No hay una sesión activa.")
            return
        }

        view?.manageLoader(true)
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            await self.loadProfile(userId: userId)
            await self.loadAccount()
            self.view?.manageLoader(false)
        }
    }

    private func loadProfile(userId: String) async {
        do {
            if let profile = try await userRepository.fetch(userId: userId) {
                view?.showProfile(Self.item(from: profile))
            } else {
                view?.showProfileUnavailable("Todavía no completas tu información personal.")
            }
        } catch {
            view?.showProfileUnavailable("No pudimos cargar tu perfil.")
            view?.showErrorMessage(error.localizedDescription)
        }
    }

    private func loadAccount() async {
        do {
            let account = try await accountRepository.fetchAccount()
            view?.showAccount(number: account.accountNumber,
                              balance: Money.formatted(cents: account.balance))
        } catch let error as APIError where error.code == .noAccount {
            view?.showAccountUnavailable("Aún no tienes una cuenta. Entra a Inicio para crearla.")
        } catch {
            view?.showAccountUnavailable("No pudimos cargar tu cuenta.")
        }
    }

    private static func item(from profile: UserProfile) -> ProfileItem {
        ProfileItem(name: profile.name,
                    lastName: profile.lastName,
                    userName: profile.userName,
                    email: profile.email,
                    phone: profile.phone,
                    bornDate: dateFormatter.string(from: profile.bornDate),
                    genre: profile.genre == .male ? "Masculino" : "Femenino")
    }
}
