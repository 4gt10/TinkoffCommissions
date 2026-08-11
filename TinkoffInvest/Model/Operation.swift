//
//  Operation.swift
//  TinkoffInvest
//
//  Created by Артур Чернов on 19.02.2022.
//

import Foundation

struct OperationItem: Decodable {
    struct Payment: Decodable {
        let currency: String
        let units: String
        let nano: Int
    }
    let type: String
    let payment: Payment
}

struct OperationsByCursorPayload: Decodable {
    let hasNext: Bool
    let nextCursor: String?
    let items: [OperationItem]
}
