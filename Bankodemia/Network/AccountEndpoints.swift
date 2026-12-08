//
//  AccountEndpoints.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// `POST /account` — crea la cuenta del usuario con balance 0.
/// Devuelve `account_exists` (409) si ya tenía una.
struct CreateAccount: Endpoint {
    typealias Response = Account

    let path = "/account"
    let method: HTTPMethod = .post
}

/// `GET /account` — consulta la cuenta del usuario.
/// Devuelve `no_account` (404) si todavía no existe.
struct GetAccount: Endpoint {
    typealias Response = Account

    let path = "/account"
    let method: HTTPMethod = .get
}

/// `PUT /account` — suma `amount` centavos al balance actual.
struct FundAccount: Endpoint {
    typealias Response = Account

    /// Monto a ingresar, en centavos.
    let amount: Int

    let path = "/account"
    let method: HTTPMethod = .put

    var body: (any Encodable)? { FundRequest(amount: amount) }
}
