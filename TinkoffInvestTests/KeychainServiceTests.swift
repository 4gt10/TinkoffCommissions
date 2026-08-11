import XCTest
@testable import TinkoffCommissions

final class KeychainServiceTests: XCTestCase {
    var sut: KeychainService!

    override func setUp() {
        super.setUp()
        sut = KeychainService(key: "test_token_key")
        sut.delete()
    }

    override func tearDown() {
        sut.delete()
        super.tearDown()
    }

    func test_load_returnsNil_whenNothingSaved() {
        XCTAssertNil(sut.load())
    }

    func test_save_and_load_roundtrip() {
        let token = "test-bearer-token-123"
        XCTAssertTrue(sut.save(token: token))
        XCTAssertEqual(sut.load(), token)
    }

    func test_delete_removesToken() {
        sut.save(token: "some-token")
        sut.delete()
        XCTAssertNil(sut.load())
    }

    func test_save_overwritesPreviousToken() {
        sut.save(token: "old-token")
        sut.save(token: "new-token")
        XCTAssertEqual(sut.load(), "new-token")
    }
}
