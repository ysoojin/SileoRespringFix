# iCleaner Pro Respring Fix — diagnostic 1 (RootHide)

**Experimental build** for iCleaner Pro on iOS 17.0 Dopamine RootHide.

Version `0.1.0~test2` compiled but did not preserve the ClockChime ⏳ indicator during iCleaner Pro's own Respring.

This diagnostic build retains the narrowly scoped `sbreload` to `killall SpringBoard` interception and **adds passive logging** of process launch and kill functions executed *inside iCleaner Pro*. No system-wide process hooks are installed. It does not alter the actions of other commands.

Only event type, executable basename, presence of respring-related words and numeric signal details are logged; raw shell command contents and personal file paths are not recorded.

## How to test

1. Install the `*_iphoneos-arm64e.deb` from the **iCleaner diagnostic1** pre-release in RootHide Sileo. It upgrades test2.
2. Force close iCleaner Pro and reopen it.
3. In Filza, check whether `/var/mobile/Documents/iCleanerProRespringFix.log` exists. The log should show an event `loaded`. If not, this tweak did not inject or could not write the file.
4. Confirm ClockChime has the ⏳ hourglass. Perform a low-risk operation in iCleaner Pro and use **iCleaner Pro's own Respring** once.
5. After Respring, open that log in Filza and share its contents, excluding anything you prefer not to disclose. The `loaded` entry lets us distinguish injection failure from a different respring mechanism.

**Do not disable security/essential tweaks during this test.** If iCleaner asks to reboot instead of Respring, cancel that action. If you prefer the confirmed workaround, cancel iCleaner's Respring and use Control Center Respring.

This is not a verified fix. Do not change iOS 17.0 or your jailbreak setup.

## Build
```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
