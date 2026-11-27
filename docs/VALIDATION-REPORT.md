# Validation report — Slice 1

Date: 2026-11-27. Host: Windows NT 10.0.26300.

## Environment

| Check | Result |
|---|---|
| OS | Windows. Not macOS |
| `swift` | Not on PATH. Not installed |
| `xcodebuild` | Not found |
| iOS SDK | Not found |
| iOS Simulator | Not found |
| Git | 2.54.0.windows.1 |
| Remote Mac | SSH probe timed out. No build was attempted |

## Build

BLOCKED. An iOS build was not run. This report does not treat the project as compiled.

## Tests

BLOCKED. Not passed.

| Test | Status |
|---|---|
| `xcodebuild` Ledger scheme | BLOCKED. No Xcode |
| `DailyHomeModelTests` | BLOCKED |
| `AppContainerTests` | BLOCKED |
| `LedgerDomainModuleTests` | BLOCKED |
| `LedgerMetricsTests` | BLOCKED |
| UI test | Not part of slice 1 |

## Static checks on Windows

These do not replace a compiler.

- Swift sources do not contain `URLSession`, `FileManager`, `containerURL`, or `NWConnection`.
- No `NSLocalNetworkUsageDescription`, `NSBonjourServices`, or `NSAllowsArbitraryLoads`.
- `SWIFT_VERSION = 6.0` and `SWIFT_STRICT_CONCURRENCY = complete` are set on the app target.
- Entitlements key `com.apple.security.application-groups` is `group.app.ledger.local`.
- The same string is `AppContainer.groupIdentifier`.
- `DailyHomeView` does not reference that identifier or a path.
- GRDB is not imported. `schema.sql` was not copied.

## Compiler diagnostics

None collected. Xcode was not run. Expected on a Mac: the empty App Icon slot can warn at archive time. It should not be required for a simulator debug build. A missing development team can block signing because of the App Group entitlement. Do not delete the entitlement to silence that. Set a team, or use a simulator profile that includes the group.

## REA

Phase 1–4 files were not edited by this slice. The Ledger tree is `01-AI-Lab/ledger-ios`, outside `01-AI-Lab/rea`.

## Slice 2

Still not started. First Mac step for slice 1 is the `xcodebuild` command in the README. Record the real destination name if `iPhone 16` is not installed.
