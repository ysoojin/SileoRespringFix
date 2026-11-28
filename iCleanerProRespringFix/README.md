# iCleaner Pro Respring Fix — RootHide test build

**Experimental** iCleaner Pro-only tweak for the user's RootHide iOS 17.0 setup.

## What it attempts

If **iCleaner Pro** starts `sbreload` using `posix_spawn` or `posix_spawnp` (including a simple `sh -c sbreload` invocation), the tweak substitutes RootHide's `killall SpringBoard`.

It never replaces `sbreload` globally and never injects into SpringBoard. Filtering uses the iCleaner Pro app bundle identifier `com.exile90.icleanerpro`.

**Important limitation:** iCleaner Pro is not open source. We have not established that the user's version uses either of these two APIs or `sbreload` for its post-cleaning Respring. Consequently, a successful build does **not** guarantee the fix works. If the hourglass still disappears, avoid repeatedly reinstalling; report the result so the actual command can be identified.

## Build

With RootHide Theos installed:

```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```

Install the `*_iphoneos-arm64e.deb` file directly in RootHide Sileo without Patcher.

## Safe test

1. Keep SileoRespringFix, Immortalizer and NiceBarX in their previously working configuration.
2. Install this experimental tweak from the **iCleaner-specific** GitHub Release.
3. Reopen iCleaner Pro to ensure the app-specific hook is loaded.
4. Confirm the ClockChime ⏳ indicator is visible.
5. Perform a **noncritical** iCleaner operation, accept its own Respring prompt, and check whether the indicator stays.
6. If it fails, uninstall this tweak. The proven alternative is to cancel iCleaner's Respring prompt and use the Control Center Respring.

Do not disable Immortalizer or change critical system tweaks during the test. For cleanup operations that remove cached app data or terminate running services, ⏳ may disappear regardless of the respring command.

The previous SileoRespringFix is separate and unchanged.
