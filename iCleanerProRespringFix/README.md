# iCleanerPro RootHide

Version **0.2.2** | Package `com.ysoojin.icleanerprorespringfix`

Fixes iCleaner Pro **7.10.0**'s own Respring action in the tested iOS 17.0 / Dopamine RootHide environment. The original iCleaner implementation restarts `backboardd`, which caused ClockChime's Immortalizer ⏳ indicator to disappear. This tweak hooks `+[ICThisDevice respring]` and invokes RootHide's `killall SpringBoard` instead.

The user confirmed that the ⏳ indicator **remains visible** after respringing from iCleaner with the same method hook.

## Behavior

- Only hooks iCleaner Pro; no system-wide spawn or kill hooks
- Never invokes iCleaner's original backboardd restart as fallback
- Does not write diagnostic logs
- Leaves SileoRespringFix unchanged

## Install

Download the iCleaner Pro DEB from the [RootHide release](https://github.com/ysoojin/SileoRespringFix/releases/tag/icleaner-roothide-v0.2.2) and install directly in RootHide Sileo. The package ID is unchanged from earlier iCleaner test versions, so it upgrades the installed tweak.

If you previously tested a diagnostic build, the old `/var/mobile/Documents/iCleanerProRespringFix.log` file remains on disk until manually deleted (e.g., with Filza). Version 0.2.1 does not create or append to this file.

## Build

```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```

Keep ClockChime in iCleaner's excluded-apps list before running Clean. On the reported device, v0.2.2 was reinstalled and confirmed to preserve ClockChime's ⏳ indicator through cleaning and the completion-popup Respring. The later v0.2.3 extra uicache-bypass experiment was unnecessary for that setup and is not the maintained version.

Only iCleaner Pro 7.10.0 on the user's setup has been tested. No wider compatibility guarantee is made.

## Name-only update in 0.2.2

Version 0.2.2 changes the Sileo package display name to **iCleanerPro RootHide** and updates release documentation. The original `iCleanerProRespringFix/Tweak.xm` and package identifier are unchanged; its working respring behavior is identical to 0.2.1.
