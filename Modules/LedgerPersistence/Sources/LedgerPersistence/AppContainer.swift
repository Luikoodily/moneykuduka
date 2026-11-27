import LedgerDomain

public enum AppContainer: Sendable {
    /// App Group identifier. Not a filesystem path.
    public static let groupIdentifier = "group.app.ledger.local"

    public static let domainModuleName = LedgerDomainModule.name
}
