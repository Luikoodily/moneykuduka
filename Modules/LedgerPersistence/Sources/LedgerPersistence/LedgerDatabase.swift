import Foundation
import GRDB

public enum LedgerDatabaseError: Error, Equatable {
    case schemaMissing
}

enum LedgerSchema {
    static func migrationSQL() throws -> String {
        guard let url = Bundle.module.url(forResource: "schema", withExtension: "sql") else {
            throw LedgerDatabaseError.schemaMissing
        }
        let text = try String(contentsOf: url, encoding: .utf8)
        return text
            .split(separator: "\n", omittingEmptySubsequences: false)
            .filter { line in
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                return !trimmed.uppercased().hasPrefix("PRAGMA")
            }
            .joined(separator: "\n")
    }
}

enum LedgerCurrencySeed {
    static func insert(_ db: Database) throws {
        try db.execute(sql: """
            INSERT OR IGNORE INTO currencies (code, name, symbol, decimal_places, sort_order) VALUES
            ('USD', 'US Dollar', '$', 2, 0),
            ('EUR', 'Euro', '€', 2, 1),
            ('GBP', 'British Pound', '£', 2, 2),
            ('JPY', 'Japanese Yen', '¥', 0, 3),
            ('INR', 'Indian Rupee', '₹', 2, 4)
            """)
    }
}

public enum LedgerMigrator {
    public static let identifier = "v1"

    public static var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        migrator.registerMigration(identifier) { db in
            try db.execute(sql: LedgerSchema.migrationSQL())
            try LedgerCurrencySeed.insert(db)
        }
        return migrator
    }
}

public enum LedgerDatabaseLocation {
    public static let fileName = "ledger.sqlite"

    public static func databaseURL(in container: URL) -> URL {
        container.appendingPathComponent(fileName, isDirectory: false)
    }
}

public actor LedgerDatabase {
    nonisolated let queue: DatabaseQueue

    public init(path: String) throws {
        var configuration = Configuration()
        configuration.foreignKeysEnabled = true
        if path != ":memory:" {
            configuration.prepareDatabase { db in
                try db.execute(sql: "PRAGMA journal_mode = WAL")
            }
        }
        let queue = try DatabaseQueue(path: path, configuration: configuration)
        self.queue = queue
        try LedgerMigrator.migrator.migrate(queue)
    }

    public static func makeInMemory() throws -> LedgerDatabase {
        try LedgerDatabase(path: ":memory:")
    }
}
