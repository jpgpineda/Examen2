import Foundation

protocol ProfileView: AnyObject {
    func manageLoader(_ isLoading: Bool)
    func showProfile(_ item: ProfileItem?)
    func showProfileStatus(_ message: String?)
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
    private var isLoading = false

    init(authRepository: AuthRepositoryProtocol,
         userRepository: UserRepositoryProtocol) {
        self.authRepository = authRepository
        self.userRepository = userRepository
    }

    func viewWillAppear() {
        guard !isLoading else { return }
        isLoading = true
        view?.manageLoader(true)
        view?.showProfile(nil)
        view?.showProfileStatus(nil)

        Task { @MainActor [weak self] in
            guard let self = self else { return }
            defer {
                self.isLoading = false
                self.view?.manageLoader(false)
            }

            guard let user = self.authRepository.currentUser else {
                self.view?.showProfileStatus("No hay una sesión activa.")
                return
            }

            //Firestore.
            do {
                if let profile = try await self.userRepository.fetch(userId: user.id) {
                    self.view?.showProfile(Self.item(from: profile))
                } else {
                    self.view?.showProfileStatus("No tienes un perfil guardado.")
                }
            } catch {
                self.view?.showProfileStatus("No se pudo cargar el perfil: \(error.localizedDescription)")
            }
        }
    }

    private static func item(from profile: UserProfile) -> ProfileItem {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateFormat = "dd/MM/yyyy"
        return ProfileItem(name: profile.name,
                           lastName: profile.lastName,
                           userName: profile.userName,
                           email: profile.email,
                           phone: profile.phone,
                           bornDate: formatter.string(from: profile.bornDate),
                           genre: profile.genre == .male ? "Masculino" : "Femenino")
    }
}
