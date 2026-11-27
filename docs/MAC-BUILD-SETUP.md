# Mac build setup

Slice 1 only. Scheme `Ledger`. Bundle id `app.ledger.local`. Display name `Ledger`. Deployment target iOS 17.0. Swift language mode 6.0.

The Ledger scheme builds the app. Its Test action is empty. The four test bundles live on the local packages and are run from each package directory.

## 1. Required Mac software

| Requirement | Why |
|---|---|
| macOS Sonoma 14.5 or newer | Xcode 16.0 will not install on an older macOS |
| Xcode 16.0 or newer | `SWIFT_VERSION` is 6.0. Xcode 15 cannot compile that mode. The project file can be opened by Xcode 15, and that open is not a successful build |
| iOS Simulator runtime | Any iPhone simulator whose OS is 17 or newer. Xcode 16 installs an iOS 18 runtime. An extra iOS 17 runtime is optional |
| Git | Clone and later pulls. Xcode's command line tools include Git if it is not already installed |

Install Xcode from the Mac App Store or from the Apple Developer downloads page. Open Xcode once. Accept the license. Let it install the additional components when it asks. That install provides `xcodebuild`, `swift`, and the simulator. Do not install a separate Swift toolchain.

If `xcodebuild` is missing after Xcode is installed:

```bash
sudo xcode-select -s /Applications/Xcode.app
```

Use the path of the Xcode.app you opened, if it is not `/Applications/Xcode.app`.

## 2. Environment verification

Run in Terminal:

```bash
sw_vers
xcodebuild -version
swift --version
xcode-select -p
xcrun simctl list devices available
git --version
```

A usable result looks like this:

- `sw_vers` shows product version 14.5 or higher.
- `xcodebuild -version` shows Xcode 16 or higher, plus a build number.
- `swift --version` shows Swift 6 or higher, and the toolchain path is inside the selected Xcode.app.
- `xcode-select -p` prints that Xcode's `Contents/Developer` directory, not a Command Line Tools-only path.
- `xcrun simctl list devices available` includes at least one iPhone line whose OS is 17 or newer. If the list is empty, open Xcode → Settings → Components (or Platforms) and download an iOS Simulator runtime.
- `git --version` prints a version. Any current Git is enough.

Copy the iPhone simulator name and OS from that list. Later commands call it `SIMULATOR_NAME` and `SIMULATOR_OS`. Example shape, not a required device: `platform=iOS Simulator,name=SIMULATOR_NAME,OS=SIMULATOR_OS`.

## 3. Clone

Create the private GitHub repository yourself. This document does not create one.

```bash
git clone <GITHUB_REPO_URL>
cd <REPO_DIRECTORY>
```

`<GITHUB_REPO_URL>` is the URL GitHub shows for that private repo. `<REPO_DIRECTORY>` is the folder `git clone` created.

Confirm the scheme file is present:

```bash
git rev-parse --short HEAD
test -f Ledger.xcodeproj/xcshareddata/xcschemes/Ledger.xcscheme && echo "scheme Ledger present"
```

## 4. Build and test

From the repository root.

List schemes. The app project must show `Ledger`.

```bash
xcodebuild -project Ledger.xcodeproj -list
```

List destinations for that scheme. Choose an iPhone simulator from this output. Do not invent a name that is absent here.

```bash
xcodebuild -project Ledger.xcodeproj -scheme Ledger -showdestinations
```

Build:

```bash
xcodebuild -project Ledger.xcodeproj -scheme Ledger -destination 'platform=iOS Simulator,name=SIMULATOR_NAME,OS=SIMULATOR_OS' build
```

Signing: the project does not set `DEVELOPMENT_TEAM`. The first build can stop with "Signing for Ledger requires a development team" because `App/Ledger.entitlements` requests an App Group. In Xcode, select the Ledger target, Signing & Capabilities, and choose your Personal Team. The group id stays `group.app.ledger.local`. Do not delete the entitlement to get a green build.

The App Icon set has no image. Actool may warn. A warning is not a failed build. A line that starts with `error:` is a failure. `xcodebuild` also returns a non-zero exit code on failure.

`xcodebuild -scheme Ledger test` does not run the Slice 1 tests. The scheme's Test action has no test target. Run the four package schemes from their directories. Use the same simulator you just built.

```bash
xcodebuild -scheme LedgerDomain -destination 'platform=iOS Simulator,name=SIMULATOR_NAME,OS=SIMULATOR_OS' test
```

Run that command in `Modules/LedgerDomain`. Repeat in `Modules/LedgerDesign` (`LedgerDesign`), `Modules/LedgerPersistence` (`LedgerPersistence`), and `Modules/LedgerFeatures` (`LedgerFeatures`).

A passing package ends with `** TEST SUCCEEDED **`. A failure ends with `** TEST FAILED **` and a non-zero exit code. The test names are:

| Package | Test |
|---|---|
| LedgerDomain | `LedgerDomainModuleTests.testModuleName` |
| LedgerDesign | `LedgerMetricsTests.testMinimumHitTarget` |
| LedgerPersistence | `AppContainerTests.testGroupIdentifierIsNotAFilePath` |
| LedgerFeatures | `DailyHomeModelTests.testLaunchesOnEmptyDaily` |

## 5. Xcode GUI

1. Open `Ledger.xcodeproj`. Wait until package resolution finishes. The four local packages should appear.
2. Scheme popup: `Ledger`. Destination popup: an iPhone simulator from the list in section 2.
3. If signing reports a missing team, set the Personal Team on the Ledger target. Leave the App Group capability in place.
4. Product → Build, then Product → Run.
5. To run tests, open each package scheme from Product → Scheme, or use the Terminal commands in section 4. The Ledger scheme will not list those tests.

## 6. Expected Slice 1 result

The simulator shows a navigation title `Daily` and the text:

```
No transactions on this date
```

There is no Add button, no other home mode, and no network prompt.

App Group: `App/Ledger.entitlements` and `AppContainer.groupIdentifier` are both `group.app.ledger.local`. After a signed build, this prints the same string:

```bash
codesign -d --entitlements :- ~/Library/Developer/Xcode/DerivedData/Ledger-*/Build/Products/Debug-iphonesimulator/Ledger.app
```

The DerivedData folder suffix varies. If `codesign` cannot find the app, use the Products path Xcode shows in the build log.

Five modules compile when the app build and the four package tests succeed:

| Module | Depends on |
|---|---|
| LedgerDomain | nothing |
| LedgerDesign | nothing |
| LedgerPersistence | LedgerDomain |
| LedgerFeatures | LedgerDomain, LedgerDesign, LedgerPersistence |
| Ledger app target | LedgerFeatures |

The app target links `LedgerFeatures` only. Features already links Persistence, so Persistence is not linked a second time.

Slice 2 does not start from this setup. It starts after this build and these four test commands have succeeded on the Mac.
