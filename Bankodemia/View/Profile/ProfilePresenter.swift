//
//  ProfilePresenter.swift
//  Bankodemia
//
//  Created by Facultad de Contaduría y Administración on 08/12/26.
//

import Foundation

final class ProfilePresenter {
    private weak var view: ProfileViewProtocol?
    private let userRepository: UserRepositoryProtocol
    private let authRepository: AuthRepositoryProtocol
    private let onLogout: () -> Void

    init(
        view: ProfileViewProtocol,
        userRepository: UserRepositoryProtocol,
        authRepository: AuthRepositoryProtocol,
        onLogout: @escaping () -> Void
    ) {
        self.view = view
        self.userRepository = userRepository
        self.authRepository = authRepository
        self.onLogout = onLogout
    }

    func viewDidLoad() {
        loadProfile()
    }

    func didTapRetry() {
        loadProfile()
    }

    func didTapLogout() {
        do {
            try authRepository.signOut()
            onLogout()
        } catch {
            view?.showError(message: error.localizedDescription)
        }
    }

    private func loadProfile() {
        guard let userId = authRepository.currentUser?.id, !userId.isEmpty else {
            view?.setLoading(false)
            view?.showError(message: "No se encontró una sesión activa.")
            return
        }

        view?.setLoading(true)

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.view?.setLoading(false) }

            do {
                guard let profile = try await self.userRepository.fetch(userId: userId) else {
                    self.view?.showEmptyProfile(message: "Aún no has completado tu información personal.")
                    return
                }
                self.view?.showProfile(profile)
            } catch {
                self.view?.showError(message: error.localizedDescription)
            }
        }
    }
}
