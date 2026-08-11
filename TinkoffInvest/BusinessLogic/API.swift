//
//  API.swift
//  TinkoffInvest
//
//  Created by Артур Чернов on 19.02.2022.
//

import Foundation

enum API {
    enum Method: String {
        case get = "GET"
        case post = "POST"
    }

    case accounts
    case operationsByCursor(accountId: String, cursor: String?)

    var baseURL: URL {
        let base = "https://invest-public-api.tinkoff.ru/rest/tinkoff.public.invest.api.contract.v1"
        switch self {
        case .accounts:
            return URL(string: "\(base).UsersService/")!
        case .operationsByCursor:
            return URL(string: "\(base).OperationsService/")!
        }
    }

    var path: String {
        switch self {
        case .accounts:           return "GetAccounts"
        case .operationsByCursor: return "GetOperationsByCursor"
        }
    }

    var method: Method { .post }

    func headers(token: String) -> [String: String] {
        [
            "Authorization": "Bearer \(token)",
            "Accept": "application/json",
            "Content-Type": "application/json"
        ]
    }

    var parameters: [String: Any] {
        switch self {
        case .accounts:
            return [:]
        case let .operationsByCursor(accountId, cursor):
            var params: [String: Any] = [
                "accountId": accountId,
                "from": Date(timeIntervalSince1970: 0).ISO8601Format(),
                "limit": 100,
                "operationTypes": ["OPERATION_TYPE_BROKER_FEE"],
                "state": "OPERATION_STATE_EXECUTED"
            ]
            if let cursor { params["cursor"] = cursor }
            return params
        }
    }

    func urlRequest(token: String) -> URLRequest {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = headers(token: token)
        request.httpMethod = method.rawValue
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        return request
    }
}
