//
//  CommissionSummary.swift
//  TinkoffInvest
//
//  Created by Артур Чернов on 19.02.2022.
//

import Foundation

struct CommissionSummary {
    let accountName: String
    let commissionSummary: String

    private static let formatter = NumberFormatter()

    init(accountName: String, operations: [OperationItem]) {
        self.accountName = accountName
        let currencies = Set(operations.map { $0.payment.currency })
        var result = ""
        currencies.forEach { currency in
            let sum = operations
                .filter { $0.payment.currency == currency }
                .reduce(0.0) {
                    let value = Self.formatter.number(from: $1.payment.units)?.doubleValue ?? 0
                    return $0 + value
                }
            result += "\(Self.currencySymbol(with: currency.capitalized)): \(String(format: "%.2f", abs(sum)))\n"
        }
        self.commissionSummary = result
    }
}

private extension CommissionSummary {
    static func currencySymbol(with code: String) -> String {
        let locale = NSLocale(localeIdentifier: code)
        return locale.displayName(forKey: NSLocale.Key.currencyCode, value: code)?.capitalized ?? code
    }
}

extension CommissionSummary: Identifiable {
    var id: String { accountName }
}
