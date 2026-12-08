//
//  ProfilePresenter.swift
//  Bankodemia
//
//  Created by Facultad de Contaduría y Administración on 08/12/26.
//

import Foundation

protocol ProfileView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showErrorMessage(_ message: String)
    func showProfile(_ item: ProfileItem)
    func showProfileMessage(_ message: String)
    func showAccount(number: String, balance: String)
    func showAccountMessage(_ message: String)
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
        formatter.locale = Money.locale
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
            view?.showErrorMessage("No se pudo cerrar la sesión. Inténtalo de nuevo.")
        }
    }


    private func load() {
        guard let userId = authRepository.currentUser?.id else {
            view?.showProfileMessage("Tu sesión no está activa. Inicia sesión de nuevo.")
            view?.showAccountMessage("—")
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

    @MainActor
    private func loadProfile(userId: String) async {
        do {
            if let profile = try await userRepository.fetch(userId: userId) {
                view?.showProfile(Self.item(from: profile))
            } else {
                view?.showProfileMessage("Todavía no tienes un perfil guardado. Completa tu información personal para verlo aquí.")
            }
        } catch {
            print("[Perfil] error al cargar el perfil · \(error.localizedDescription)")
            view?.showProfileMessage("No se pudo cargar tu perfil.")
            view?.showErrorMessage("No se pudo cargar tu perfil. Revisa tu conexión e inténtalo de nuevo.")
        }
    }

    @MainActor
    private func loadAccount() async {
        do {
            let account = try await accountRepository.fetchAccount()
            print("[Perfil] GET /account → \(account.accountNumber) · \(account.balance) centavos")
            view?.showAccount(number: account.accountNumber,
                              balance: Money.formatted(cents: account.balance))
        } catch let error as APIError where error.code == .noAccount {
            view?.showAccountMessage("Todavía no tienes una cuenta. Entra a Inicio para crearla.")
        } catch {
            let code = (error as? APIError)?.code?.rawCode ?? "sin código"
            print("[Perfil] error de cuenta · \(code) · \(error.localizedDescription)")
            view?.showAccountMessage(error.localizedDescription)
        }
    }


    private static func item(from profile: UserProfile) -> ProfileItem {
        ProfileItem(name: profile.name,
                    lastName: profile.lastName,
                    userName: profile.userName,
                    email: profile.email,
                    phone: profile.phone,
                    bornDate: dateFormatter.string(from: profile.bornDate),
                    genre: genreText(profile.genre))
    }

    private static func genreText(_ genre: UserGenre) -> String {
        switch genre {
        case .male:   return "Masculino"
        case .female: return "Femenino"
        }
    }
}
