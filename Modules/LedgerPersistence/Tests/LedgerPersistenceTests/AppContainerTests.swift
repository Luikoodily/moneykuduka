import XCTest
@testable import LedgerPersistence

final class AppContainerTests: XCTestCase {
    func testGroupIdentifierIsNotAFilePath() {
        XCTAssertEqual(AppContainer.groupIdentifier, "group.app.ledger.local")
        XCTAssertFalse(AppContainer.groupIdentifier.contains("/"))
        XCTAssertFalse(AppContainer.groupIdentifier.contains("\\"))
        XCTAssertEqual(AppContainer.domainModuleName, "LedgerDomain")
    }
}
