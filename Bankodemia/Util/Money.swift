//
//  Money.swift
//  Bankodemia
//
//  Created by javier pineda on 03/12/26.
//

import Foundation

/// La API maneja todo el dinero como enteros en centavos.
/// Este tipo es el único lugar donde se convierte a/desde texto,
/// y usa `Decimal` para que no haya errores de redondeo de punto flotante.
enum Money {
    static let locale = Locale(identifier: "es_MX")

    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Money.locale
        formatter.currencyCode = "MXN"
        formatter.currencySymbol = "$"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    /// 5000 → "$50.00"
    static func formatted(cents: Int) -> String {
        let amount = Decimal(cents) / 100
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "$0.00"
    }

    /// 2500 con signo → "+$25.00" / "−$25.00"
    static func formatted(cents: Int, isIncoming: Bool) -> String {
        (isIncoming ? "+" : "−") + formatted(cents: abs(cents))
    }

    /// "50", "50.5", "1,234.56" → centavos. `nil` si no es un monto positivo válido.
    /// Lo necesita la pantalla de transferencia para armar el `amount` del endpoint.
    static func cents(from text: String) -> Int? {
        let cleaned = text
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleaned.isEmpty,
              var amount = Decimal(string: cleaned, locale: Locale(identifier: "en_US_POSIX")),
              amount > 0 else {
            return nil
        }

        amount *= 100
        var rounded = Decimal()
        NSDecimalRound(&rounded, &amount, 0, .plain)

        let cents = NSDecimalNumber(decimal: rounded).intValue
        return cents > 0 ? cents : nil
    }
}
