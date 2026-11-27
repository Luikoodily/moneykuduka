import XCTest
@testable import LedgerDesign

final class LedgerMetricsTests: XCTestCase {
    func testMinimumHitTarget() {
        XCTAssertEqual(LedgerMetrics.minimumHitTarget, 44)
    }
}
