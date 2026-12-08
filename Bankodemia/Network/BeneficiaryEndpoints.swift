//
//  BeneficiaryEndpoints.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// `GET /beneficiaries` — lista (posiblemente vacía) de los beneficiarios propios.
struct ListBeneficiaries: Endpoint {
    typealias Response = [Beneficiary]

    let path = "/beneficiaries"
    let method: HTTPMethod = .get
}

/// `POST /beneficiaries`
struct CreateBeneficiary: Endpoint {
    typealias Response = Beneficiary

    let input: BeneficiaryInput

    let path = "/beneficiaries"
    let method: HTTPMethod = .post

    var body: (any Encodable)? { input }
}

/// `GET /beneficiaries/{id}`
struct GetBeneficiary: Endpoint {
    typealias Response = Beneficiary

    let id: String

    var path: String { "/beneficiaries/" + id.pathEscaped }
    let method: HTTPMethod = .get
}

/// `PUT /beneficiaries/{id}` — reemplaza los cuatro campos.
struct UpdateBeneficiary: Endpoint {
    typealias Response = Beneficiary

    let id: String
    let input: BeneficiaryInput

    var path: String { "/beneficiaries/" + id.pathEscaped }
    let method: HTTPMethod = .put

    var body: (any Encodable)? { input }
}

/// `DELETE /beneficiaries/{id}`
struct DeleteBeneficiary: Endpoint {
    typealias Response = DeleteResult

    let id: String

    var path: String { "/beneficiaries/" + id.pathEscaped }
    let method: HTTPMethod = .delete
}

private extension String {
    /// Evita que un id con caracteres raros rompa la construcción de la URL.
    var pathEscaped: String {
        addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? self
    }
}
