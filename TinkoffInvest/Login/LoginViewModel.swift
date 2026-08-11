import Foundation
import Combine

final class LoginViewModel: ObservableObject {
    @Published var token: String?

    private let keychain: KeychainServiceProtocol

    init(keychain: KeychainServiceProtocol = KeychainService()) {
        self.keychain = keychain
        self.token = keychain.load()
    }

    func save(token: String) -> Bool {
        guard keychain.save(token: token) else { return false }
        self.token = token
        return true
    }

    func logout() {
        keychain.delete()
        token = nil
    }
}
