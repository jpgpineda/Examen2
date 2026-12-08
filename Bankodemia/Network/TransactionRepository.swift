//
//  TransactionRepository.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

protocol TransactionRepositoryProtocol {
    /// Transfiere `amount` centavos al beneficiario indicado.
    func transfer(toBeneficiaryId: String,
                  amount: Int,
                  description: String?) async throws -> Transaction
    /// Historial completo, del más reciente al más antiguo.
    func fetchHistory() async throws -> [Transaction]
}

final class TransactionRepository: TransactionRepositoryProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol) {
        self.client = client
    }

    func transfer(toBeneficiaryId: String,
                  amount: Int,
                  description: String?) async throws -> Transaction {
        let request = TransactionRequest(toBeneficiaryId: toBeneficiaryId,
                                         amount: amount,
                                         description: description)
        return try await client.send(CreateTransaction(request: request))
    }

    func fetchHistory() async throws -> [Transaction] {
        try await client.send(ListTransactions())
    }
}
