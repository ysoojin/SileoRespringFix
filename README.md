# SileoRespringFix and iCleaner Pro Respring Fix — RootHide

This fork contains two RootHide-native tweaks. Both have been tested on **iOS 17.0, Dopamine RootHide** with ClockChime and Immortalizer; the user confirmed that the ⏳ indicator remains after a respring.

## SileoRespringFix

RootHide-native port of [Nightwind's SileoRespringFix](https://github.com/NightwindDev/SileoRespringFix). When Sileo presents the post-installation Respring action, the tweak uses `killall SpringBoard` rather than `sbreload`.

- Package ID: `com.nightwind.sileorespringfix`
- Version: **0.1.0**
- Release: [SileoRespringFix RootHide](https://github.com/ysoojin/SileoRespringFix/releases/tag/sileo-roothide-v0.1.0)

The original package identifier and copyright are retained. RootHide binaries are built natively with RootHide Theos instead of using RootHide Patcher.

## iCleaner Pro Respring Fix

Hooks the native `+[ICThisDevice respring]` method in **iCleaner Pro 7.10.0**, replacing iCleaner's original backboardd/SpringBoard restart sequence with a SpringBoard-only respring.

- Package ID: `com.ysoojin.icleanerprorespringfix`
- Version: **0.2.1**
- Release: [iCleaner Pro Respring Fix RootHide](https://github.com/ysoojin/SileoRespringFix/releases/tag/icleaner-roothide-v0.2.1)

This version **does not write diagnostic logs** and does not hook generic process-launch or kill APIs. It is limited to the iCleaner app.

## Installation

Download the `*_iphoneos-arm64e.deb` package from the relevant GitHub Release and install it directly in RootHide Sileo. Do not use RootHide Patcher.

Both package IDs remain the same, so installing these releases updates earlier builds. Once updated to iCleaner Pro Respring Fix 0.2.1, the tweak will not append to the old `/var/mobile/Documents/iCleanerProRespringFix.log` file. If desired, delete that old file manually in Filza.

## Build

Install [RootHide Theos](https://github.com/roothide/theos) and a supported iOS SDK.

```sh
# Sileo
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1

# iCleaner Pro
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```

The two GitHub Actions workflows on `main` build native DEBs and publish them directly to Releases. Both can also be run manually.

## Compatibility

The observed results are specific to the tested iOS 17.0 / RootHide environment and iCleaner Pro 7.10.0. Other versions have not been verified. If a respring from iCleaner fails, a known alternative is to cancel its prompt and respring through Control Center.

Original SileoRespringFix is MIT-licensed; see [LICENSE](LICENSE). Copyright (c) 2023 Nightwind.
