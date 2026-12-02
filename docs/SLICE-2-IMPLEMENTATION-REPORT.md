# Slice 2 implementation report

Local database foundation only. Slice 3 was not started. This Windows machine did not compile or run the tests.

## Inspected

- Git `main` at `99d9ea5` after the Mac evidence commit. Working tree was clean before this slice.
- `docs/MAC-BUILD-TEST-REPORT.md` and `docs/evidence/slice-1-simulator.png` are present.
- Phase 4 architecture, schema `sql/schema.sql`, and tests D1–D6 and M1.
- Existing modules. The app still links only `LedgerFeatures`. `DailyHomeView` has no database call.

Difference found: the Ledger repo had no `sql/schema.sql`. The approved DDL lives in the Phase 4 research tree. It was copied into the persistence module. The research file was not edited. `app_settings` is not seeded. Phase 4 creates that row after the user picks a currency. Slice 2 seeds currencies only.

## What landed

| File | Role |
|---|---|
| `Modules/LedgerPersistence/Package.swift` | GRDB 7.12.1, exact pin |
| `Modules/LedgerPersistence/Sources/LedgerPersistence/schema.sql` | Phase 4 `v1` DDL, unchanged |
| `Modules/LedgerPersistence/Sources/LedgerPersistence/LedgerDatabase.swift` | Queue, migrator, currency seed |
| `Modules/LedgerPersistence/Tests/LedgerPersistenceTests/DatabaseFoundationTests.swift` | D1–D6, M1, file name |
| `docs/PROJECT-STRUCTURE.md` | Notes the queue |
| `README.md` | Points here |

`DailyHomeView` was not modified. No account, category, budget, or transaction UI.

## GRDB 7.12.1

Released 30 November 2026. Requires Swift 6.1+, Xcode 16.3+, iOS 13+. The Mac that built Slice 1 has Swift 6.4.2 and Xcode 27.2. The package product used is `GRDB`, the static library. `GRDB-dynamic` was not used, so the app still links `LedgerFeatures` only and does not link Persistence a second time. The pin is exact so a later 7.x release is not picked up by itself.

## Migration

`DatabaseMigrator` id `v1`. It runs `schema.sql` with the `PRAGMA` line removed, then inserts the five currencies. GRDB wraps a migration in a transaction, and SQLite will not change `foreign_keys` inside a transaction. Foreign keys are turned on by `Configuration.foreignKeysEnabled` before that transaction. The DDL text is otherwise the Phase 4 file.

`eraseDatabaseOnSchemaChange` stays false.

File databases also set `journal_mode = WAL`. In-memory tests do not.

## Initialization

`LedgerDatabase` is an actor. It owns one `DatabaseQueue`. `init(path:)` migrates, and calling it again on the same file runs the migrator again. Applied migrations are skipped, so seed rows are not inserted twice. Tests use `:memory:` or a temporary directory. They do not open the App Group container.

`LedgerDatabaseLocation.databaseURL(in:)` only appends `ledger.sqlite` to a URL the caller already has. No view builds that URL.

## Foreign keys

`foreignKeysEnabled = true` on every queue this type opens. D2 deletes a parent that still has a child and expects the parent to remain.

## Currency seed

`INSERT OR IGNORE` of USD, EUR, GBP, JPY, and INR. Scales are 2, 2, 2, 0, and 2. Names and symbols are the display fields the table requires. No `app_settings` row is inserted.

## Tests

| Id | Behavior |
|---|---|
| D1 | 14 application tables. `PRAGMA foreign_keys` is 1. Five currencies. JPY scale 0. USD scale 2 |
| D2 | Child category blocks parent delete. Both rows remain |
| D3 | Expense with a null category is rejected. No transaction row |
| D4 | Transfer whose two accounts are the same is rejected. No transaction row |
| D5 | Second `app_settings` row is rejected. The `id = 1` row remains |
| D6 | Second active budget for one category is rejected. One budget row remains |
| M1 | Migrate again and open the same file again. Row counts stay. Currencies stay 5. The extra category stays |

`AppContainerTests` is unchanged.

## Executed here

None. `swift` and `xcodebuild` are not on this Windows machine. Do not treat Slice 2 as passed.

## Mac commands

Use the simulator from the Slice 1 report unless `-showdestinations` no longer lists it: `name=iPhone 17,OS=27.2`.

```bash
cd <REPO_DIRECTORY>
xcodebuild -project Ledger.xcodeproj -scheme Ledger -resolvePackageDependencies
xcodebuild -project Ledger.xcodeproj -scheme Ledger -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' build
```

```bash
cd Modules/LedgerDomain
xcodebuild -scheme LedgerDomain -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' test
```

```bash
cd Modules/LedgerDesign
xcodebuild -scheme LedgerDesign -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' test
```

```bash
cd Modules/LedgerPersistence
xcodebuild -scheme LedgerPersistence -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' test
```

```bash
cd Modules/LedgerFeatures
xcodebuild -scheme LedgerFeatures -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' test
```

Persistence must report `** TEST SUCCEEDED **` and include `testD1MigratesEmptyMemoryDatabase`, `testD2ParentDeleteIsRejected`, `testD3ExpenseWithoutCategoryIsRejected`, `testD4TransferToSameAccountIsRejected`, `testD5SecondSettingsRowIsRejected`, `testD6SecondActiveBudgetForCategoryIsRejected`, and `testM1SecondMigrationKeepsRows`.

The Daily screen should still show `No transactions on this date`. This slice does not open the database during launch.

## Limits

- No repository methods for accounts or transactions. Those are later slices.
- Currency display names are the minimum NOT NULL values. The codes and scales are the Phase 4 set.
- Package.resolved is produced on the Mac when GRDB is resolved. It was not generated here.
- Slice 2 is not complete until the Mac commands above pass.

## Not started

Slice 3 domain models: money parsing, period math, and the financial sum functions.
