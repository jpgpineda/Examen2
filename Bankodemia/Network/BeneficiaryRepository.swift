//
//  BeneficiaryRepository.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol BeneficiaryRepositoryProtocol {
    func fetchAll() async throws -> [Beneficiary]
    func create(_ input: BeneficiaryInput) async throws -> Beneficiary
    func fetch(id: String) async throws -> Beneficiary
    func update(id: String, input: BeneficiaryInput) async throws -> Beneficiary
    func delete(id: String) async throws -> DeleteResult
}

final class BeneficiaryRepository: BeneficiaryRepositoryProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol) {
        self.client = client
    }

    func fetchAll() async throws -> [Beneficiary] {
        try await self.client.send(ListBeneficiaries())
    }

    func create(_ input: BeneficiaryInput) async throws -> Beneficiary {
        try await self.client.send(CreateBeneficiary(input: input))
    }

    func fetch(id: String) async throws -> Beneficiary {
        try await normalizingNotFound {
            try await self.client.send(GetBeneficiary(id: id))
        }
    }

    func update(id: String, input: BeneficiaryInput) async throws -> Beneficiary {
        try await normalizingNotFound {
            try await self.client.send(UpdateBeneficiary(id: id, input: input))
        }
    }

    func delete(id: String) async throws -> DeleteResult {
        try await normalizingNotFound {
            try await self.client.send(DeleteBeneficiary(id: id))
        }
    }

    // MARK: - Normalización del contrato

    /// La API responde `not_found` en `/beneficiaries/{id}` pero
    /// `beneficiary_not_found` en `/transaction`. Aquí se unifican para que
    /// la UI solo tenga que comparar contra un código.
    private func normalizingNotFound<T>(_ operation: () async throws -> T) async throws -> T {
        do {
            return try await operation()
        } catch let error as APIError where error.code == .notFound {
            throw APIError.api(code: .beneficiaryNotFound,
                               message: error.errorDescription ?? APIErrorCode.beneficiaryNotFound.defaultMessage,
                               status: error.statusCode ?? 404)
        }
    }
}
