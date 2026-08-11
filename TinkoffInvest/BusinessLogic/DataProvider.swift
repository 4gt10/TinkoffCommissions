//
//  DataProvider.swift
//  TinkoffInvest
//
//  Created by Артур Чернов on 19.02.2022.
//

import Foundation

protocol DataProvider {
    func fetchAccounts() async throws -> [Account]
    func fetchOperations(forAccountWithId id: String) async throws -> [OperationItem]
}

final class DataProviderImpl: NSObject {
    private lazy var session: URLSession = {
        URLSession(configuration: .default, delegate: self, delegateQueue: nil)
    }()
    private let token: String

    init(token: String) {
        self.token = token
    }
}

extension DataProviderImpl: DataProvider {
    func fetchAccounts() async throws -> [Account] {
        let (data, _) = try await session.data(for: API.accounts.urlRequest(token: token))
        return try JSONDecoder().decode(AccountsPayload.self, from: data).accounts
    }

    func fetchOperations(forAccountWithId id: String) async throws -> [OperationItem] {
        var all: [OperationItem] = []
        var cursor: String? = nil
        repeat {
            let request = API.operationsByCursor(accountId: id, cursor: cursor).urlRequest(token: token)
            let (data, _) = try await session.data(for: request)
            let payload = try JSONDecoder().decode(OperationsByCursorPayload.self, from: data)
            all.append(contentsOf: payload.items)
            cursor = payload.hasNext ? payload.nextCursor : nil
        } while cursor != nil
        return all
    }
}

extension DataProviderImpl: URLSessionDelegate {
    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust
        else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        var anchors: [SecCertificate] = []
        for name in ["RussianTrustedRootCA", "RussianTrustedSubCA"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "cer"),
               let data = try? Data(contentsOf: url),
               let cert = SecCertificateCreateWithData(nil, data as CFData) {
                anchors.append(cert)
            }
        }

        if anchors.isEmpty {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        SecTrustSetAnchorCertificates(serverTrust, anchors as CFArray)
        SecTrustSetAnchorCertificatesOnly(serverTrust, false)

        var error: CFError?
        if SecTrustEvaluateWithError(serverTrust, &error) {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        } else {
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }
}
