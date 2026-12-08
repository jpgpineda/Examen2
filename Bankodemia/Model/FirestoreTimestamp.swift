//
//  FirestoreTimestamp.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// Fecha de Firestore serializada como JSON por la API:
/// `{ "_seconds": 1717325400, "_nanoseconds": 0 }`
///
/// Aparece en `Account.createdAt`, `Beneficiary.createdAt` / `updatedAt`
/// y `Transaction.date`.
struct FirestoreTimestamp: Decodable, Equatable {
    let seconds: Int64
    let nanoseconds: Int

    var date: Date {
        Date(timeIntervalSince1970: TimeInterval(seconds) + TimeInterval(nanoseconds) / 1_000_000_000)
    }

    private enum CodingKeys: String, CodingKey {
        case seconds = "_seconds"
        case nanoseconds = "_nanoseconds"
    }

    init(seconds: Int64, nanoseconds: Int = 0) {
        self.seconds = seconds
        self.nanoseconds = nanoseconds
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.seconds = try container.decode(Int64.self, forKey: .seconds)
        self.nanoseconds = try container.decodeIfPresent(Int.self, forKey: .nanoseconds) ?? 0
    }
}
