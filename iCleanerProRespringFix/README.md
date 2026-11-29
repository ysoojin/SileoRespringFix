# iCleanerPro RootHide

Version **0.2.3** | Package `com.ysoojin.icleanerprorespringfix`

For **iCleaner Pro 7.10.0**, tested on an iPhone 14 Pro Max with **iOS 17.0 / Dopamine RootHide** and **ClockChime / Immortalizer**.

## Fixed behavior

- **Addon/settings Respring**: preserves the previous v0.2.2 fix for `+[ICThisDevice respring]`, using RootHide's `killall SpringBoard` instead of restarting backboardd.
- **Clean → completion popup → Respring**: v0.2.3 additionally intercepts `-[UIDevice rebuildUICacheAndRespring]`. Instead of running `uicache` and then respringing, it directly restarts only SpringBoard.
- **Device-confirmed**: with **ClockChime excluded** in iCleaner, cleaning no longer shows the ClockChime Terminated popup, and the ⏳ hourglass remains after the cleanup popup's immediate Respring. The older v0.2.2 did not preserve ⏳ through this flow.
- Only hooks inside iCleaner Pro, no system-wide kill/spawn hooks and no diagnostic dialogs or files.

## Important limitation

The same `-[UIDevice rebuildUICacheAndRespring]` method may also be used by iCleaner's **explicit rebuild UI cache** command. With v0.2.3 installed, that command does **not** rebuild the UI/icon cache; it only restarts SpringBoard. If actual UI cache rebuilding is needed, use another appropriate tool or temporarily revert to v0.2.2. This is a deliberate tradeoff to preserve the tested ClockChime behavior.

**Keep ClockChime in iCleaner's excluded-apps list.** Exclusion prevents the "ClockChime Terminated" banner during cleaning in the reported setup; the tweak alone is not intended to prevent cleaning from terminating the app.

This result is confirmed only for iCleaner Pro 7.10.0 on the reported device. Other versions/devices are unverified. Bypassing `uicache` correlates with the fix, but no general root-cause claim is made.

## Install

Download the `iphoneos-arm64e.deb` from [iCleanerPro RootHide v0.2.3](https://github.com/ysoojin/SileoRespringFix/releases/tag/icleaner-roothide-v0.2.3) and install with RootHide Sileo. This retains the same package identifier as v0.2.2 and the tested v0.2.3~cleanup1 build.

## Build

```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```

Older releases remain available, including the original working addon/settings Respring fix v0.2.2. The SileoRespringFix and Lynx2RespringFix projects are unchanged.
