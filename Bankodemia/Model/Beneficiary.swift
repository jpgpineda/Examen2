//
//  Beneficiary.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// Cuerpo de `POST` y `PUT /beneficiaries`. El `PUT` reemplaza los cuatro
/// campos, así que siempre hay que mandarlos todos.
struct BeneficiaryInput: Encodable, Equatable {
    let name: String
    let lastName: String
    /// Número de la cuenta DESTINO. Para poder transferirle dinero
    /// debe corresponder a una cuenta real de otro usuario.
    let accountNumber: String
    let alias: String
}

/// Persona a la que el usuario puede enviar dinero.
struct Beneficiary: Decodable, Equatable {
    let id: String
    let ownerId: String?
    let name: String
    let lastName: String
    let accountNumber: String
    let alias: String
    let createdAt: FirestoreTimestamp?
    let updatedAt: FirestoreTimestamp?

    var fullName: String {
        "\(name) \(lastName)".trimmingCharacters(in: .whitespaces)
    }

    var input: BeneficiaryInput {
        BeneficiaryInput(name: name,
                         lastName: lastName,
                         accountNumber: accountNumber,
                         alias: alias)
    }
}

/// Respuesta de `DELETE /beneficiaries/{id}`.
struct DeleteResult: Decodable, Equatable {
    let id: String
    let deleted: Bool
}
