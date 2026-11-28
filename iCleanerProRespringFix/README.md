# iCleaner Pro Respring Fix — test5 (v0.1.4 stopall, RootHide)

## Evidence from user-supplied diagnostic2 log

- `event=loaded exe=com.ivanobilenchi.icleaner` confirms the tweak was loaded in iCleaner Pro.
- The iCleaner Respring action issued **two** `posix_spawn exe=launchctl verb=stop backboardd=1` calls.
- It also issued two `launchctl kickstart` calls with `backboardd=0`.
- There is no logged `kill` call from iCleaner itself in this diagnostic2 test, and no evidence that ClockChime was explicitly killed.

The preceding test4 version replaced one matching backboardd call, but ClockChime's ⏳ still disappeared. The exact complete launchctl argument strings were not captured.

## Experimental change in test5

Within **iCleaner Pro only**, this build now matches `launchctl stop` with a standalone `backboardd` or `com.apple.backboardd` service label in any of the first several arguments, including optional domain prefixes. It redirects matching commands to RootHide `killall SpringBoard`.

It does **not** intercept non-backboardd services, `launchctl kickstart`, or global commands. A fallback for plain `sbreload` is retained, though it was not observed in iCleaner.

The local diagnostic file is `/var/mobile/Documents/iCleanerProRespringFix.log`. If a command is redirected, it logs `event=replace_launchctl_backboardd`.

**This is not verified to fix ClockChime.** SpringBoard could restart before iCleaner finishes issuing the next command, or another system component could still affect ClockChime.

## Test and fallback

1. Install the test5 `*_iphoneos-arm64e.deb` from release `icleaner-roothide-v0.1.4-stopall` in RootHide Sileo. It replaces diagnostic2.
2. Reopen iCleaner Pro, check ClockChime's ⏳, and test only a nonessential cleaning operation.
3. Accept iCleaner's own Respring once and check ⏳.
4. If it disappears, send only the newly appended lines of the local log. Check whether `replace_launchctl_backboardd` appears.
5. For normal usage, the confirmed workaround is to cancel iCleaner's own Respring prompt and instead Respring through Control Center.

Do not change iOS, jailbreak, SileoRespringFix, Immortalizer, or critical tweak settings for this test.

## Build
```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
