# Slice 1 implementation

## Roadmap objective

Xcode app, Swift 6, the five modules, empty home shell, App Group id, no third-party UI.

Acceptance: the app launches to an empty Daily screen. It does not request network permission.

Tests: the target builds. No UI test.

## What landed

| Piece | Where |
|---|---|
| App target, Swift 6, iOS 17, strict concurrency | `Ledger.xcodeproj/project.pbxproj` |
| Shared scheme | `Ledger.xcodeproj/xcshareddata/xcschemes/Ledger.xcscheme` |
| Empty Daily screen | `Modules/LedgerFeatures` `DailyHomeView`, `DailyHomeModel` |
| Design tokens | `LedgerColor`, `LedgerMetrics.minimumHitTarget` |
| Domain marker | `LedgerDomainModule` so the module is not empty |
| App Group id | `AppContainer.groupIdentifier` and `App/Ledger.entitlements` |
| Launch check | `LaunchConfiguration` fails fast if the id is empty |

The empty title is `No transactions on this date`, from the Phase 4 screen spec. The Add button is not here. The editor is slice 5. Calendar, Monthly, Total, and Note are later slices. The mission forbids those screens in slice 1.

`DailyHomeModel` is `@MainActor` and `@Observable`. The view holds it in `@State`.

## Why this matches Phase 4

The module table in `02-architecture.md` is the package graph. Money math, GRDB, and repositories are later slices. Putting a queue in this slice would start slice 2.

The App Group entitlement exists before any container path is written. No view contains a file path.

No third-party package is linked. No network client is compiled.

## Tests added, not executed

| Test | Expect |
|---|---|
| `DailyHomeModelTests.testLaunchesOnEmptyDaily` | Title `Daily`, empty copy, domain module name, App Group id has no slash |
| `AppContainerTests.testGroupIdentifierIsNotAFilePath` | `group.app.ledger.local`, no slash |
| `LedgerDomainModuleTests.testModuleName` | `LedgerDomain` |
| `LedgerMetricsTests.testMinimumHitTarget` | 44 |

No UI test, as the roadmap says.

## Left for slice 2

GRDB `DatabaseQueue`, migrator id `v1`, `PRAGMA foreign_keys = ON` on every open, seed currencies, tests D1–D6 and M1. Do not open the database from `DailyHomeView`.
