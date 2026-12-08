//
//  TransactionEndpoints.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// `POST /transaction` — transferencia atómica a un beneficiario propio.
/// Errores de negocio posibles: `insufficient_funds`, `invalid_amount`,
/// `same_account`, `beneficiary_not_found`, `dest_account_not_found`.
struct CreateTransaction: Endpoint {
    typealias Response = Transaction

    let request: TransactionRequest

    let path = "/transaction"
    let method: HTTPMethod = .post

    var body: (any Encodable)? { request }
}

/// `GET /transaction` — historial de movimientos enviados y recibidos,
/// del más reciente al más antiguo.
struct ListTransactions: Endpoint {
    typealias Response = [Transaction]

    let path = "/transaction"
    let method: HTTPMethod = .get
}
