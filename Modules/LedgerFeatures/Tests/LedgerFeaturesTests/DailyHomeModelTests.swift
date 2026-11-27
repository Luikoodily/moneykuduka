import XCTest
@testable import LedgerFeatures

final class DailyHomeModelTests: XCTestCase {
    @MainActor
    func testLaunchesOnEmptyDaily() {
        let model = DailyHomeModel()
        XCTAssertEqual(model.title, "Daily")
        XCTAssertEqual(model.emptyTitle, "No transactions on this date")
        XCTAssertEqual(model.domainModuleName, "LedgerDomain")
        XCTAssertEqual(LedgerLaunch.appGroupIdentifier, "group.app.ledger.local")
        XCTAssertFalse(LedgerLaunch.appGroupIdentifier.contains("/"))
    }
}
