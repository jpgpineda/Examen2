//
//  APIError.swift
//  Bankodemia
//
//  Created by javier pineda on 01/12/26.
//

import Foundation

/// Valores del campo `error` del contrato `{ "error": "...", "message": "..." }`.
enum APIErrorCode: Equatable {
    case unauthorized
    case expired
    case invalidBody
    case invalidAmount
    case insufficientFunds
    case sameAccount
    case noAccount
    case notFound
    case beneficiaryNotFound
    case destAccountNotFound
    case accountExists
    case internalError
    /// Código que el servidor agregó después de escribir este cliente.
    /// Existe para que un deploy nuevo no rompa la app.
    case unknown(String)

    init(code: String) {
        switch code {
        case "unauthorized":           self = .unauthorized
        case "expired":                self = .expired
        case "invalid_body":           self = .invalidBody
        case "invalid_amount":         self = .invalidAmount
        case "insufficient_funds":     self = .insufficientFunds
        case "same_account":           self = .sameAccount
        case "no_account":             self = .noAccount
        case "not_found":              self = .notFound
        case "beneficiary_not_found":  self = .beneficiaryNotFound
        case "dest_account_not_found": self = .destAccountNotFound
        case "account_exists":         self = .accountExists
        case "internal_error":         self = .internalError
        default:                       self = .unknown(code)
        }
    }

    var rawCode: String {
        switch self {
        case .unauthorized:        return "unauthorized"
        case .expired:             return "expired"
        case .invalidBody:         return "invalid_body"
        case .invalidAmount:       return "invalid_amount"
        case .insufficientFunds:   return "insufficient_funds"
        case .sameAccount:         return "same_account"
        case .noAccount:           return "no_account"
        case .notFound:            return "not_found"
        case .beneficiaryNotFound: return "beneficiary_not_found"
        case .destAccountNotFound: return "dest_account_not_found"
        case .accountExists:       return "account_exists"
        case .internalError:       return "internal_error"
        case .unknown(let code):   return code
        }
    }

    /// Texto de respaldo por si el servidor manda `message` vacío.
    var defaultMessage: String {
        switch self {
        case .unauthorized:
            return "Tu sesión no es válida. Inicia sesión de nuevo."
        case .expired:
            return "Esta API educativa ha expirado."
        case .invalidBody:
            return "Falta un campo obligatorio o no tiene un formato válido."
        case .invalidAmount:
            return "El monto debe ser un número entero positivo."
        case .insufficientFunds:
            return "Saldo insuficiente para realizar la transferencia."
        case .sameAccount:
            return "No puedes transferir a tu propia cuenta."
        case .noAccount:
            return "Todavía no tienes una cuenta."
        case .notFound, .beneficiaryNotFound:
            return "Beneficiario no encontrado."
        case .destAccountNotFound:
            return "La cuenta destino del beneficiario no existe."
        case .accountExists:
            return "Este usuario ya tiene una cuenta."
        case .internalError:
            return "Ocurrió un error inesperado en el servidor."
        case .unknown(let code):
            return "Error del servidor (\(code))."
        }
    }
}

/// DTO del cuerpo de error que devuelve la API en cualquier status 4xx/5xx.
struct APIErrorResponse: Decodable {
    let error: String
    let message: String
}

/// Único tipo de error que lanza la capa de red.
enum APIError: LocalizedError, Equatable {
    /// El servidor respondió con el contrato de error conocido.
    case api(code: APIErrorCode, message: String, status: Int)
    /// Falla de transporte: sin internet, timeout, DNS.
    case network(URLError)
    /// La respuesta llegó, pero el JSON no coincide con el modelo.
    case decoding(String)
    /// No se pudo construir la URL a partir de `APIConfig` + `Endpoint`.
    case invalidURL
    /// No hay usuario autenticado, o Firebase no pudo entregar el ID token.
    case missingToken
    /// Status fuera de 2xx sin el contrato de error esperado.
    case unexpectedStatus(Int, body: String?)

    var errorDescription: String? {
        switch self {
        case .api(_, let message, _):
            return message
        case .network(let urlError):
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return "Sin conexión a internet. Revisa tu red e inténtalo de nuevo."
            case .timedOut:
                return "La petición tardó demasiado. Inténtalo de nuevo."
            case .cannotFindHost, .cannotConnectToHost:
                return "No se pudo contactar al servidor."
            default:
                return urlError.localizedDescription
            }
        case .decoding(let detail):
            return "No se pudo leer la respuesta del servidor. (\(detail))"
        case .invalidURL:
            return "La URL de la petición no es válida."
        case .missingToken:
            return "Tu sesión no está activa. Inicia sesión de nuevo."
        case .unexpectedStatus(let status, _):
            return "El servidor respondió con un estado inesperado (\(status))."
        }
    }
}

extension APIError {
    /// Código del contrato, cuando el error viene del servidor.
    var code: APIErrorCode? {
        if case .api(let code, _, _) = self { return code }
        return nil
    }

    var statusCode: Int? {
        switch self {
        case .api(_, _, let status):        return status
        case .unexpectedStatus(let s, _):   return s
        default:                            return nil
        }
    }

    /// `true` cuando hay que cerrar sesión y regresar a Welcome.
    var requiresReauthentication: Bool {
        code == .unauthorized || self == .missingToken
    }

    /// `true` cuando la API del curso ya expiró: no sirve reintentar.
    var isAPIExpired: Bool {
        code == .expired
    }
}
