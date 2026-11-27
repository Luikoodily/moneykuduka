import LedgerDomain
import Observation

@MainActor
@Observable
public final class DailyHomeModel {
    public let title = "Daily"
    public let emptyTitle = "No transactions on this date"
    public let domainModuleName = LedgerDomainModule.name

    public init() {}
}
