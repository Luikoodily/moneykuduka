# Slice 1 Mac handoff report

Windows handoff only. The iOS app was not built. Slice 1 is not complete.

## 1. Inspected

- Phase 4 `PHASE4-FINAL-REPORT.md` and roadmap slice 1.
- `Ledger.xcodeproj/project.pbxproj` and `xcshareddata/xcschemes/Ledger.xcscheme`.
- `App/Ledger.entitlements`, `LedgerApp.swift`, `LaunchConfiguration.swift`.
- Packages `LedgerDomain`, `LedgerDesign`, `LedgerPersistence`, `LedgerFeatures`, including their tests.
- `.gitignore` and a search for absolute Windows paths.

## 2. Issues found

| Issue | Effect on a Mac |
|---|---|
| App target linked `LedgerFeatures` and `LedgerPersistence`. Features already links Persistence as a static library | Duplicate `AppContainer` symbols at link |
| `DEVELOPMENT_TEAM` set to an empty string | Blocks automatic signing instead of letting Xcode ask for a team |
| Ledger scheme Test action is empty | `xcodebuild -scheme Ledger test` does not run the four tests |
| App Icon set has no PNG | Actool warning. Not a failed build by itself |
| README named `iPhone 16` | That simulator may not exist. Destinations must come from `-showdestinations` |
| No Windows absolute paths in the project | None found. The old validation note named an SSH user. That name was removed before commit |

Swift 6.0 still requires Xcode 16 or newer. Opening the project in Xcode 15 is not a build.

## 3. Changes

- App target links `LedgerFeatures` only.
- `LedgerLaunch` exposes the App Group id. `LaunchConfiguration` reads that. The app file no longer imports Persistence.
- Removed the empty `DEVELOPMENT_TEAM` entries.
- `.gitignore` now also ignores `.build/`, user project files, dSYMs, and ipas.
- README no longer names a simulator device.
- Docs added: this file, `MAC-BUILD-SETUP.md`, `SLICE-1-MAC-VALIDATION.md`.

No GRDB, schema, editor, accounts, extra home modes, or network code.

## 4. Git

Initial commit is on `main`. This file is inside that commit, so it cannot print its own hash. After clone, the hash is:

```bash
git rev-parse HEAD
```

Remote: none. Not pushed.

## 5. Push from Windows

Do this yourself after you create a private GitHub repository. These commands were not run.

```bash
cd "D:/Luis-world/Learnings/Luis lab/01-AI-Lab/ledger-ios"
git remote add origin <GITHUB_REPO_URL>
git push -u origin main
```

`<GITHUB_REPO_URL>` is the private repo URL. Do not use a public repo.

## 6. Clone and build on the Mac

```bash
git clone <GITHUB_REPO_URL>
cd <REPO_DIRECTORY>
xcodebuild -project Ledger.xcodeproj -list
xcodebuild -project Ledger.xcodeproj -scheme Ledger -showdestinations
xcodebuild -project Ledger.xcodeproj -scheme Ledger -destination 'platform=iOS Simulator,name=SIMULATOR_NAME,OS=SIMULATOR_OS' build
```

Replace `SIMULATOR_NAME` and `SIMULATOR_OS` with a row from `-showdestinations`. Then run `xcodebuild -scheme <PackageName> -destination '...' test` inside `Modules/LedgerDomain`, `Modules/LedgerDesign`, `Modules/LedgerPersistence`, and `Modules/LedgerFeatures`. Full steps are in `docs/MAC-BUILD-SETUP.md`.

## 7. Compatibility

- macOS 14.5 or newer, because that is the minimum for Xcode 16.0.
- Xcode 16.0 or newer. Newer Xcode that still accepts Swift 6.0 is fine.
- iOS deployment target 17.0. Simulator OS must be 17 or newer.
- Swift comes from Xcode. No separate Swift install.

## 8. Blockers that remain

- This Windows machine cannot run `xcodebuild`.
- The earlier SSH probe timed out. It is not a build machine for this handoff.
- Simulator signing still needs a Personal Team on the Mac because of the App Group entitlement.
- Slice 1 stays open until the Mac build and the four package tests succeed.

## 9. Tests

All NOT RUN:

- `LedgerDomainModuleTests.testModuleName`
- `LedgerMetricsTests.testMinimumHitTarget`
- `AppContainerTests.testGroupIdentifierIsNotAFilePath`
- `DailyHomeModelTests.testLaunchesOnEmptyDaily`
