//
//  ProfilePresenter.swift
//  Bankodemia
//

import Foundation

protocol ProfileView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showProfile(_ item: ProfileItem)
    func showStatusMessage(_ message: String?)
    func showErrorMessage(_ message: String)
}

/// Perfil ya formateado para mostrarse en pantalla.
struct ProfileItem: Equatable {
    let name: String
    let lastName: String
    let userName: String
    let email: String
    let phone: String
    let bornDate: String
    let genre: String

    /// Lo que se muestra mientras no hay perfil (sin guardar o con error).
    static let empty = ProfileItem(name: "—", lastName: "—", userName: "—",
                                   email: "—", phone: "—", bornDate: "—", genre: "—")
}

final class ProfilePresenter {
    weak var view: ProfileView?

    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let onLogout: () -> Void
    private var isLoading = false

    init(authRepository: AuthRepositoryProtocol,
         userRepository: UserRepositoryProtocol,
         onLogout: @escaping () -> Void) {
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.onLogout = onLogout
    }

    func viewDidLoad() {
        view?.showStatusMessage(nil)
    }

    /// C2: se consulta cada vez que se entra al tab, para mostrar datos frescos.
    func viewWillAppear() {
        loadProfile()
    }

    /// C3: cierra la sesión en Firebase y regresa a Welcome por medio del Coordinator.
    func didTapLogout() {
        do {
            try authRepository.signOut()
            onLogout()
        } catch {
            view?.showErrorMessage("No se pudo cerrar sesión: \(error.localizedDescription)")
        }
    }

    // MARK: - C2. Carga del perfil

    private func loadProfile() {
        guard !isLoading else { return }

        guard let user = authRepository.currentUser else {
            view?.showProfile(.empty)
            view?.showStatusMessage("No hay una sesión activa.")
            return
        }

        isLoading = true
        view?.manageLoader(true)

        Task { @MainActor [weak self] in
            guard let self = self else { return }
            // Pase lo que pase, el loader se quita al terminar.
            defer {
                self.isLoading = false
                self.view?.manageLoader(false)
            }

            do {
                if let profile = try await self.userRepository.fetch(userId: user.id) {
                    self.view?.showProfile(Self.item(from: profile))
                    self.view?.showStatusMessage(nil)
                } else {
                    // El usuario existe en Auth pero nunca completó "Información personal".
                    self.view?.showProfile(.empty)
                    self.view?.showStatusMessage("Todavía no tienes tu información personal guardada.")
                }
            } catch {
                self.view?.showProfile(.empty)
                self.view?.showStatusMessage("No se pudo cargar tu perfil. Inténtalo de nuevo.")
                self.view?.showErrorMessage(error.localizedDescription)
            }
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateStyle = .long
        return formatter
    }()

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
