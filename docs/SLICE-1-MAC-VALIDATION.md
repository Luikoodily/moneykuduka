# Slice 1 Mac validation

Status of every row: NOT RUN. Nothing below was executed on a Mac. A box stays empty until that command succeeds there.

- [ ] Xcode installed. NOT RUN. Need Xcode 16 or newer. `xcodebuild -version`.
- [ ] Correct Xcode selected. NOT RUN. `xcode-select -p` points at that Xcode.app `Contents/Developer`.
- [ ] Swift compiler available. NOT RUN. `swift --version` is Swift 6 or newer, from that Xcode.
- [ ] iOS Simulator runtime available. NOT RUN. `xcrun simctl list devices available` shows an iPhone on iOS 17 or newer.
- [ ] Project cloned successfully. NOT RUN.
- [ ] Xcode project opens without errors. NOT RUN. Open `Ledger.xcodeproj`. Local packages resolve.
- [ ] Ledger scheme builds successfully. NOT RUN. Scheme name is `Ledger`. Bundle id `app.ledger.local`.
- [ ] App launches in iPhone Simulator. NOT RUN.
- [ ] Empty Daily screen displays correctly. NOT RUN. Title `Daily`. Body text `No transactions on this date`.
- [ ] App Group entitlement is valid. NOT RUN. Source value `group.app.ledger.local`. Confirm with `codesign -d --entitlements :-` on the built `Ledger.app` after a team is selected.
- [ ] All five modules compile. NOT RUN. App build plus the four package test commands.
- [ ] All Slice 1 tests pass. NOT RUN.

Tests, all NOT RUN:

- [ ] `LedgerDomainModuleTests.testModuleName`
- [ ] `LedgerMetricsTests.testMinimumHitTarget`
- [ ] `AppContainerTests.testGroupIdentifierIsNotAFilePath`
- [ ] `DailyHomeModelTests.testLaunchesOnEmptyDaily`

Commands are in `docs/MAC-BUILD-SETUP.md`. Do not mark Slice 1 complete from this file until those boxes are checked from real command output.
