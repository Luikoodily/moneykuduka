# Ledger

Offline iPhone ledger. Slice 1 is the app shell only. No accounts, no database, no network.

Scheme: `Ledger`. Bundle id: `app.ledger.local`. App Group: `group.app.ledger.local`.

Build and test on a Mac. Commands, Xcode version, and the simulator choice are in `docs/MAC-BUILD-SETUP.md`. Do not pick a simulator name until `xcodebuild -showdestinations` lists it.

This tree was created on Windows. `xcodebuild` has not been run. Slice 1 is not complete until the Mac build and the package tests are green. See `docs/VALIDATION-REPORT.md` and `docs/SLICE-1-MAC-VALIDATION.md`.
