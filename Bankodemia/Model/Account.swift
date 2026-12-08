//
//  Account.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// Cuenta del usuario autenticado. Hay una sola por usuario.
struct Account: Decodable, Equatable {
    let id: String
    let ownerId: String
    /// Número de 10 dígitos que se usa como destino en los beneficiarios.
    let accountNumber: String
    /// Saldo **en centavos**: 5000 = $50.00.
    let balance: Int
    let createdAt: FirestoreTimestamp?
}

/// Cuerpo de `PUT /account`. El monto va en centavos.
struct FundRequest: Encodable, Equatable {
    let amount: Int
}
