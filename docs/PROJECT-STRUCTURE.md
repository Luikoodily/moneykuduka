# Project structure

Slice 1 of the Phase 4 roadmap. Five modules, one app target, an empty Daily screen.

```
ledger-ios/
  Ledger.xcodeproj          App target Ledger
  App/                      SwiftUI entry, entitlements, asset catalog
  Modules/LedgerDomain      No dependencies. Types land in slice 3
  Modules/LedgerDesign      Colors and the 44 point hit target
  Modules/LedgerPersistence Depends on Domain. App Group id only
  Modules/LedgerFeatures    Daily empty screen. Depends on the other three
  docs/
```

Dependency direction matches Phase 4:

```
LedgerApp -> LedgerFeatures
LedgerFeatures -> LedgerDomain, LedgerDesign, LedgerPersistence
LedgerPersistence -> LedgerDomain
LedgerDomain -> none
LedgerDesign -> none
```

`App/LedgerApp.swift` shows `DailyHomeView` and links only `LedgerFeatures`. `LedgerLaunch` reads `AppContainer.groupIdentifier`. The app target does not link `LedgerPersistence` again, because Features already links that static library. No view calls `FileManager` or builds a database path.

`App/Ledger.entitlements` contains `group.app.ledger.local`. The identifier string lives in `AppContainer`, not in a view.

`LedgerPersistence` opens a GRDB `DatabaseQueue` and applies migration `v1`. The Daily screen does not open the database.

GRDB is not a dependency yet. Slice 2 adds `DatabaseQueue`, `sql/schema.sql`, and the migrator. The schema file stays in the Phase 4 research tree until that slice copies it into this project.

There is no URL session, no usage-description key for the local network, and no ATS exception. Generated Info.plist only sets the display name, category, portrait, and an empty launch screen.
