//
//  JSONCoding.swift
//  Bankodemia
//
//  Created by javier pineda on 01/12/26.
//

import Foundation

extension JSONEncoder {
    static var bankodemia: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
        return encoder
    }
}

extension JSONDecoder {
    static var bankodemia: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        return decoder
    }
}

struct EmptyResponse: Decodable {
    init() {}
    init(from decoder: any Decoder) throws {}
}

struct AnyEncodable: Encodable {
    private let encodeTo: (Encoder) throws -> Void
    init(_ wrapped: any Encodable) {
        self.encodeTo = wrapped.encode
    }
    func encode(to encoder: any Encoder) throws {
        try encodeTo(encoder)
    }
}
