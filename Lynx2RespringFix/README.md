# Lynx 2 Respring Fix — RootHide v0.6.2

The device-tested 0.6.2~delay1 implementation is now released as **0.6.2**.

## Behavior

- Replaces the confirmed `-[LynxRootListController respring]` method inside Apple Settings for Lynx 2.5.4.
- On Lynx **Apply → Confirm**, schedules RootHide's `killall SpringBoard` **one second later**, allowing settings to settle.
- Does not run the original Lynx respring and does not display test dialogs.
- Does not modify the separate SileoRespringFix or iCleanerPro RootHide tweaks.

## Tested configuration and results

Device: iPhone 14 Pro Max, iOS 17.0, Dopamine RootHide, Lynx 2.5.4, ClockChime / Immortalizer.

The user confirmed that the delay test preserved the hourglass ⏳ and applied Lynx settings. Previous 0.6.1 preserved the hourglass but required another CC Respring to apply Lynx appearance changes. No compatibility guarantee beyond this configuration.

## Install

Download the arm64e DEB from [Lynx2RespringFix RootHide v0.6.2](https://github.com/ysoojin/SileoRespringFix/releases/tag/lynx2-roothide-v0.6.2). Install using RootHide Sileo, then fully quit and reopen the Settings app. The package identifier `com.ysoojin.lynx2respringfix` is unchanged, so this upgrades previous test builds.

## Build

```sh
cd Lynx2RespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
