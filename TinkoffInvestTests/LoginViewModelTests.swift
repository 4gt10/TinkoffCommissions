import XCTest
import Combine
@testable import TinkoffCommissions

final class MockKeychainService: KeychainServiceProtocol {
    var storedToken: String?
    var saveShouldSucceed = true

    func save(token: String) -> Bool {
        guard saveShouldSucceed else { return false }
        storedToken = token
        return true
    }

    func load() -> String? { storedToken }

    @discardableResult
    func delete() -> Bool {
        storedToken = nil
        return true
    }
}

final class LoginViewModelTests: XCTestCase {
    var keychain: MockKeychainService!
    var sut: LoginViewModel!
    var cancellables: Set<AnyCancellable> = []

    override func setUp() {
        super.setUp()
        keychain = MockKeychainService()
        sut = LoginViewModel(keychain: keychain)
    }

    func test_init_tokenIsNil_whenKeychainEmpty() {
        XCTAssertNil(sut.token)
    }

    func test_init_loadsTokenFromKeychain() {
        keychain.storedToken = "existing-token"
        let vm = LoginViewModel(keychain: keychain)
        XCTAssertEqual(vm.token, "existing-token")
    }

    func test_save_updatesPublishedToken() {
        let expectation = XCTestExpectation(description: "token published")
        sut.$token
            .dropFirst()
            .sink { token in
                XCTAssertEqual(token, "new-token")
                expectation.fulfill()
            }
            .store(in: &cancellables)

        let result = sut.save(token: "new-token")
        XCTAssertTrue(result)
        wait(for: [expectation], timeout: 1)
    }

    func test_save_returnsFalse_whenKeychainFails() {
        keychain.saveShouldSucceed = false
        let result = sut.save(token: "token")
        XCTAssertFalse(result)
        XCTAssertNil(sut.token)
    }

    func test_logout_setsTokenNil() {
        keychain.storedToken = "some-token"
        sut = LoginViewModel(keychain: keychain)
        sut.logout()
        XCTAssertNil(sut.token)
        XCTAssertNil(keychain.storedToken)
    }
}
