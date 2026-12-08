//
//  AccountRepository.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol AccountRepositoryProtocol {
    func createAccount() async throws -> Account
    func fetchAccount() async throws -> Account
    func fund(amount: Int) async throws -> Account
    /// Resuelve el "una cuenta por usuario" de la API: consulta y, si no existe,
    /// la crea. Así ninguna pantalla tiene que conocer los códigos 404/409.
    func fetchOrCreateAccount() async throws -> Account
}

final class AccountRepository: AccountRepositoryProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol) {
        self.client = client
    }

    func createAccount() async throws -> Account {
        try await client.send(CreateAccount())
    }

    func fetchAccount() async throws -> Account {
        try await client.send(GetAccount())
    }

    func fund(amount: Int) async throws -> Account {
        try await client.send(FundAccount(amount: amount))
    }

    func fetchOrCreateAccount() async throws -> Account {
        do {
            return try await fetchAccount()
        } catch let error as APIError where error.code == .noAccount {
            do {
                return try await createAccount()
            } catch let createError as APIError where createError.code == .accountExists {
                // Carrera: la cuenta se creó entre el GET y el POST.
                return try await fetchAccount()
            }
        }
    }
}
