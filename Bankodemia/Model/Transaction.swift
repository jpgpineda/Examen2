//
//  Transaction.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// Perspectiva del movimiento para quien consulta el historial.
/// Solo llega en `GET /transaction`.
enum TransactionDirection: String, Decodable, Equatable {
    case incoming = "in"
    case outgoing = "out"

    var isIncoming: Bool { self == .incoming }
}

/// Cuerpo de `POST /transaction`. El monto va en centavos.
struct TransactionRequest: Encodable, Equatable {
    let toBeneficiaryId: String
    let amount: Int
    /// Concepto del movimiento. Opcional: si es `nil` la llave no se envía.
    let description: String?

    init(toBeneficiaryId: String, amount: Int, description: String? = nil) {
        self.toBeneficiaryId = toBeneficiaryId
        self.amount = amount
        self.description = description
    }
}

/// Movimiento de la cuenta, enviado o recibido.
struct Transaction: Decodable, Equatable {
    let id: String
    /// uid de quien inició la transferencia.
    let ownerId: String?
    let fromAccount: String
    let toAccount: String
    let toBeneficiaryId: String?
    /// Números de cuenta de ambos lados.
    let participants: [String]?
    /// Monto en centavos.
    let amount: Int
    let description: String?
    let status: String?
    let date: FirestoreTimestamp?
    /// Solo viene en `GET /transaction`; en la respuesta del `POST` es `nil`.
    let direction: TransactionDirection?

    /// Cuando la API no manda `direction` (respuesta del POST), el movimiento
    /// siempre es una salida: lo inició este usuario.
    var isIncoming: Bool {
        direction?.isIncoming ?? false
    }
}
