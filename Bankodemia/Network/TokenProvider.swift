//
//  TokenProvider.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation
import FirebaseAuth

/// Entrega el ID token que va en el header `Authorization`.
/// Es la única frontera entre la capa de red y Firebase: `APIClient`
/// no importa `FirebaseAuth`, así que se puede testear con un provider falso.
protocol TokenProviderProtocol {
    func currentToken(forcingRefresh: Bool) async throws -> String
}

extension TokenProviderProtocol {
    func currentToken() async throws -> String {
        try await currentToken(forcingRefresh: false)
    }
}

final class FirebaseTokenProvider: TokenProviderProtocol {
    private let auth: Auth

    init(auth: Auth = Auth.auth()) {
        self.auth = auth
    }

    /// El ID token dura 1 hora. Con `forcingRefresh: false` Firebase devuelve
    /// el token en caché y lo renueva solo cuando está por expirar, así que
    /// no hace falta administrar la expiración a mano.
    func currentToken(forcingRefresh: Bool) async throws -> String {
        guard let user = auth.currentUser else {
            throw APIError.missingToken
        }

        do {
            let result = try await user.getIDTokenResult(forcingRefresh: forcingRefresh)
            return result.token
        } catch let urlError as URLError {
            throw APIError.network(urlError)
        } catch {
            throw APIError.missingToken
        }
    }
}

#if DEBUG
/// Para pruebas y para pegar un token sacado de Postman sin pasar por el login.
struct StaticTokenProvider: TokenProviderProtocol {
    let token: String

    func currentToken(forcingRefresh: Bool) async throws -> String {
        token
    }
}
#endif
