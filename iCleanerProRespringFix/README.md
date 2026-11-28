# iCleaner Pro Respring Fix — test7 (v0.2.0, methodhook1)

## Original iCleaner Pro 7.10.0 DEB analysis

The user supplied `com.exile90.icleanerpro_7.10.0_iphoneos-arm64e.deb` and the `test6` diagnostic log.

Analysis of the actual Mach-O binary (`Applications/iCleaner.app/iCleaner`) found the **Objective-C class method** `+[ICThisDevice respring]`. Its disassembly shows:

1. `-[ICDaemon stopDaemonWithIdentifier:@"com.apple.backboardd"]`
2. `+[NSThread sleepForTimeInterval:5.0]`
3. `-[ICDaemon stopTasks:]`, including `"backboardd"`, `"SpringBoard"`, and `"sbreload"`.

The test6 log independently confirms the app sent **SIGTERM (15)** to `SpringBoard` and `backboardd`:

```text
event=kill target_name=SpringBoard sig=15
event=kill target_name=backboardd sig=15
```

This explains why intercepting individual `launchctl` commands in earlier test builds was insufficient.

## What test7 changes

**Instead of intercepting `posix_spawn`, `launchctl`, or `kill` globally**, the tweak hooks the actual `+[ICThisDevice respring]` method.

When iCleaner Pro calls that method, test7 **does not execute the original method**. It spawns only the RootHide `killall SpringBoard` executable, leaving `backboardd` alone.

This is scoped to the iCleaner app bundle using the tweak filter and a bundle-ID check. The installed SileoRespringFix and other apps remain unchanged.

**Experimental:** This method hook is based on iCleaner Pro **7.10.0**, not tested on the user's device yet. Other iCleaner versions may differ. If spawning `killall` fails, the tweak deliberately does not fall back to iCleaner's more disruptive original Respring.

## How to test

1. Install `0.2.0~methodhook1` from release `icleaner-roothide-v0.2.0-methodhook1` using RootHide Sileo; it replaces the previous iCleaner tweak.
2. Fully close and reopen iCleaner Pro.
3. Check `/var/mobile/Documents/iCleanerProRespringFix.log` for `v=test7 event=loaded_method_hook`.
4. When ClockChime shows its ⏳ indicator, run a **nonessential** cleanup or tweak change, and confirm iCleaner's own Respring once.
5. Check the indicator and the latest `v=test7` log lines.

Successful interception generates `event=ICThisDevice_respring_intercepted` followed by `event=springboard_only_spawn_result result=0`.

If iCleaner does not restart or unexpectedly behaves, use CC Respring and uninstall this experimental tweak. Do not alter iOS 17.0, Dopamine RootHide, Immortalizer, NiceBarX, or SileoRespringFix.

## Build

With RootHide Theos:

```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
