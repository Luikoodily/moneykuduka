# Ledger

Offline iPhone ledger. Slice 1 is the app shell only. No accounts, no database, no network.

Scheme: `Ledger`. Bundle id: `app.ledger.local`. App Group: `group.app.ledger.local`.

Build and test on a Mac. Commands, Xcode version, and the simulator choice are in `docs/MAC-BUILD-SETUP.md`. Do not pick a simulator name until `xcodebuild -showdestinations` lists it.

Slice 1 was built on a Mac. See `docs/MAC-BUILD-TEST-REPORT.md`. Slice 2 adds the local database in `LedgerPersistence` and is not validated until the Mac commands in `docs/SLICE-2-IMPLEMENTATION-REPORT.md` pass.
