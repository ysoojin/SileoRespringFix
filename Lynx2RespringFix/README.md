# Lynx2RespringFix RootHide v0.6.3

Fixes a repeat-use issue in v0.6.2: after the first successful Lynx Apply → Confirm, the tweak's `sRespringScheduled` guard could remain true for the rest of the Settings app process lifetime, so later Apply actions did not restart SpringBoard.

## Behavior
- Hooks only `-[LynxRootListController respring]` for Lynx 2.5.4 inside Settings.
- Uses RootHide's `killall SpringBoard` **one second after** Apply → Confirm, following the timing of the previously tested `0.6.2~delay1` build.
- Guards against rapid duplicate Apply requests, then **clears the guard two seconds after the respring attempt**, including successful spawns, so future Apply actions can respring again.
- No extra test/diagnostic popups or broad process hooks; the original Lynx respring is never invoked as a fallback.
- Does not change SileoRespringFix or iCleanerPro RootHide.

## Installation and test

Download the package from [v0.6.3 Releases](https://github.com/ysoojin/SileoRespringFix/releases/tag/lynx2-roothide-v0.6.3) and upgrade via RootHide Sileo. **Force-quit Settings from the app switcher after installation, then relaunch Settings**. This is important because the old v0.6.2 guard remains in the memory of an already-running Settings process.

Use a harmless Lynx preference and Apply → Confirm. Check the hourglass and the setting's appearance, then repeat another Apply only after SpringBoard is fully running. The one-second delay was previously tested successfully; the reset of the guard in 0.6.3 still needs a device test.

Tested environment so far: iPhone 14 Pro Max, iOS 17.0, Dopamine RootHide, Lynx 2.5.4, ClockChime / Immortalizer. Other configurations are unverified.

## Build
```sh
cd Lynx2RespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
