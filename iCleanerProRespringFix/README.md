# iCleaner Pro Respring Fix — Test6 (v0.1.5 proclog)

## Why this build exists

The user's test5 log shows **one** launchctl invocation containing `backboardd` and **one** successful `replace_launchctl_backboardd` event. It does not prove any backboardd command was left unmodified. Despite that replacement, ClockChime's ⏳ disappeared.

Afterwards, test5 logged **two distinct kill(target, SIGTERM=15)** calls (followed by signal=0 checks). The target process names could not be determined from test5.

## What Test6 changes

- **Keeps exactly the same command interception and replacement behavior as Test5.**
- Adds a `v=test6` marker to diagnostic records.
- Logs the known `launchctl` verb (`stop`, `kickstart`, etc.).
- Tries to resolve the *executable name only* of the target for each `kill(pid, signal)` call using `proc_name`.
- Does **not** change or suppress `kill()` calls.

Logging remains app-scoped to iCleaner Pro; no change to SileoRespringFix or global process restarts. No shell arguments or full paths are written.

## How to test

1. Install `0.1.5~proclog` from the `icleaner-roothide-v0.1.5-proclog` prerelease directly using RootHide Sileo. It upgrades the iCleaner test5 package.
2. Fully close and reopen iCleaner Pro. Check that `v=test6 event=loaded` appears in Filza at `/var/mobile/Documents/iCleanerProRespringFix.log`.
3. Only if comfortable, perform a noncritical operation and accept iCleaner's own Respring **once**.
4. Send the newest lines with `v=test6`, particularly `event=kill ... target_name=...`, whether or not the ClockChime ⏳ remains.

If `target_name=ClockChime` appears, that would support direct termination as a cause. If target names are unavailable/unknown or different, the cause is still undetermined.

For routine usage, cancel iCleaner's own Respring and use the previously successful Control Center Respring. Do not modify iOS 17.0, Dopamine RootHide, Immortalizer, NiceBarX, or SileoRespringFix for this test.

## Build
```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
