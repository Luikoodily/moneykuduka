import GRDB
import XCTest
@testable import LedgerPersistence

final class DatabaseFoundationTests: XCTestCase {
    func testD1MigratesEmptyMemoryDatabase() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.read { db in
            let names = try String.fetchAll(db, sql: """
                SELECT name FROM sqlite_master
                WHERE type = 'table'
                  AND name NOT LIKE 'sqlite_%'
                  AND name != 'grdb_migrations'
                ORDER BY name
                """)
            XCTAssertEqual(names, [
                "account_groups",
                "accounts",
                "app_settings",
                "budget_amounts",
                "budgets",
                "categories",
                "currencies",
                "notes",
                "schedule_occurrences",
                "schedules",
                "tags",
                "transaction_photos",
                "transaction_tags",
                "transactions",
            ])
            XCTAssertEqual(try Int.fetchOne(db, sql: "PRAGMA foreign_keys") ?? -1, 1)
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM currencies") ?? -1, 5)
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT decimal_places FROM currencies WHERE code = 'JPY'") ?? -1, 0)
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT decimal_places FROM currencies WHERE code = 'USD'") ?? -1, 2)
        }
    }

    func testD2ParentDeleteIsRejected() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.write { db in
            try insertCategory(db, id: "parent", parent: nil)
            try insertCategory(db, id: "child", parent: "parent")
            XCTAssertThrowsError(try db.execute(sql: "DELETE FROM categories WHERE id = 'parent'")) { error in
                XCTAssertTrue(error is DatabaseError)
            }
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM categories WHERE id = 'parent'") ?? -1, 1)
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM categories WHERE id = 'child'") ?? -1, 1)
        }
    }

    func testD3ExpenseWithoutCategoryIsRejected() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.write { db in
            try insertAccount(db, id: "cash")
            XCTAssertThrowsError(
                try db.execute(sql: """
                    INSERT INTO transactions (
                      id, kind, amount_minor, base_amount_minor, currency_code,
                      account_id, counter_account_id, category_id, occurred_on,
                      note, schedule_id, occurrence_on, created_at, updated_at
                    ) VALUES (
                      'tx', 'expense', 100, 100, 'USD',
                      'cash', NULL, NULL, '2026-01-16',
                      '', NULL, NULL, 't', 't'
                    )
                    """)
            ) { error in
                XCTAssertTrue(error is DatabaseError)
            }
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM transactions") ?? -1, 0)
        }
    }

    func testD4TransferToSameAccountIsRejected() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.write { db in
            try insertAccount(db, id: "cash")
            XCTAssertThrowsError(
                try db.execute(sql: """
                    INSERT INTO transactions (
                      id, kind, amount_minor, base_amount_minor, currency_code,
                      account_id, counter_account_id, category_id, occurred_on,
                      note, schedule_id, occurrence_on, created_at, updated_at
                    ) VALUES (
                      'tx', 'transfer', 5000, 5000, 'USD',
                      'cash', 'cash', NULL, '2026-01-20',
                      '', NULL, NULL, 't', 't'
                    )
                    """)
            ) { error in
                XCTAssertTrue(error is DatabaseError)
            }
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM transactions") ?? -1, 0)
        }
    }

    func testD5SecondSettingsRowIsRejected() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.write { db in
            try db.execute(sql: """
                INSERT INTO app_settings (id, base_currency_code, month_start_day, theme, created_at, updated_at)
                VALUES (1, 'USD', 1, 'system', 't', 't')
                """)
            XCTAssertThrowsError(
                try db.execute(sql: """
                    INSERT INTO app_settings (id, base_currency_code, month_start_day, theme, created_at, updated_at)
                    VALUES (2, 'USD', 1, 'system', 't', 't')
                    """)
            ) { error in
                XCTAssertTrue(error is DatabaseError)
            }
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM app_settings") ?? -1, 1)
        }
    }

    func testD6SecondActiveBudgetForCategoryIsRejected() throws {
        let database = try LedgerDatabase.makeInMemory()
        try database.queue.write { db in
            try insertCategory(db, id: "food", parent: nil)
            try db.execute(sql: """
                INSERT INTO budgets (id, name, category_id, archived, created_at, updated_at)
                VALUES ('b1', 'Food', 'food', 0, 't', 't')
                """)
            XCTAssertThrowsError(
                try db.execute(sql: """
                    INSERT INTO budgets (id, name, category_id, archived, created_at, updated_at)
                    VALUES ('b2', 'Food again', 'food', 0, 't', 't')
                    """)
            ) { error in
                XCTAssertTrue(error is DatabaseError)
            }
            XCTAssertEqual(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM budgets") ?? -1, 1)
        }
    }

    func testM1SecondMigrationKeepsRows() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ledger-m1-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let path = LedgerDatabaseLocation.databaseURL(in: directory).path

        let database = try LedgerDatabase(path: path)
        try database.queue.write { db in
            try insertCategory(db, id: "food", parent: nil)
        }
        let before = try database.queue.read { db in
            try rowCounts(db)
        }

        try LedgerMigrator.migrator.migrate(database.queue)
        _ = try LedgerDatabase(path: path)

        let after = try database.queue.read { db in
            try rowCounts(db)
        }
        XCTAssertEqual(after, before)
        XCTAssertEqual(after["currencies"], 5)
        XCTAssertEqual(after["categories"], 1)
    }

    func testDatabaseFileNameStaysInsideCallerContainer() {
        let container = URL(fileURLWithPath: "/tmp/ledger-container", isDirectory: true)
        let url = LedgerDatabaseLocation.databaseURL(in: container)
        XCTAssertEqual(url.lastPathComponent, "ledger.sqlite")
        XCTAssertEqual(url.deletingLastPathComponent().lastPathComponent, "ledger-container")
    }
}

private func insertCategory(_ db: Database, id: String, parent: String?) throws {
    if let parent {
        try db.execute(
            sql: """
                INSERT INTO categories (id, name, parent_id, kind, archived, sort_order, created_at, updated_at)
                VALUES (?, ?, ?, 'expense', 0, 0, 't', 't')
                """,
            arguments: [id, id, parent]
        )
    } else {
        try db.execute(
            sql: """
                INSERT INTO categories (id, name, parent_id, kind, archived, sort_order, created_at, updated_at)
                VALUES (?, ?, NULL, 'expense', 0, 0, 't', 't')
                """,
            arguments: [id, id]
        )
    }
}

private func insertAccount(_ db: Database, id: String) throws {
    try db.execute(
        sql: """
            INSERT INTO accounts (
              id, name, group_id, kind, currency_code, opening_balance_minor,
              card_statement_day, card_due_day, archived, sort_order, created_at, updated_at
            ) VALUES (?, ?, NULL, 'cash', 'USD', 0, NULL, NULL, 0, 0, 't', 't')
            """,
        arguments: [id, id]
    )
}

private func rowCounts(_ db: Database) throws -> [String: Int] {
    let names = try String.fetchAll(db, sql: """
        SELECT name FROM sqlite_master
        WHERE type = 'table'
          AND name NOT LIKE 'sqlite_%'
          AND name != 'grdb_migrations'
        """)
    var counts: [String: Int] = [:]
    for name in names {
        guard name.allSatisfy({ $0.isLetter || $0 == "_" }) else {
            continue
        }
        counts[name] = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM \"\(name)\"") ?? 0
    }
    return counts
}
