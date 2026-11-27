import XCTest
@testable import LedgerDomain

final class LedgerDomainModuleTests: XCTestCase {
    func testModuleName() {
        XCTAssertEqual(LedgerDomainModule.name, "LedgerDomain")
    }
}
