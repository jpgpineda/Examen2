//
//  ProfilePresenter.swift
//  Bankodemia
//

import Foundation

protocol ProfileView: AnyObject {
    func showProfile(_ item: ProfileItem)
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
}

final class ProfilePresenter {
    weak var view: ProfileView?

    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let onLogout: () -> Void

    init(authRepository: AuthRepositoryProtocol,
         userRepository: UserRepositoryProtocol,
         onLogout: @escaping () -> Void) {
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.onLogout = onLogout
    }

    func viewDidLoad() {
        // C2: aquí se carga el perfil del usuario autenticado.
    }
}
