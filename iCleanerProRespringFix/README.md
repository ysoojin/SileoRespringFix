# iCleaner Pro Respring Diagnostics — RootHide diagnostic2 (v0.1.3)

## What the user's test4 log proved

- The tweak was injected into `com.ivanobilenchi.icleaner`.
- iCleaner spawned `launchctl` for a `backboardd` operation.
- The test4 hook successfully ran `event=replace_launchctl_backboardd`.
- Subsequently iCleaner spawned a separate `killall SpringBoard` and sent SIGTERM to two numeric PIDs.
- Despite the command substitution, the ClockChime ⏳ hourglass disappeared.

The processes behind those PIDs are **not identified by the test4 log**. They may or may not include ClockChime.

## Diagnostic2 — observation only

This package **does not rewrite any respring commands or suppress any process signals**. It adds:

- The specific `launchctl` verb (from a small allowlist) without raw command arguments.
- The executable names, when resolvable, of processes targeted by `kill(pid, signal)`, via `proc_name`.
- A `v=diagnostic2` marker so entries can be distinguished from previous tests.

Log file: `/var/mobile/Documents/iCleanerProRespringFix.log`.

Only the *iCleaner Pro* app is hooked. No other app or SpringBoard receives this tweak.

## Installation and test

1. Download the diagnostic2 `*_iphoneos-arm64e.deb` from the release `icleaner-roothide-v0.1.3-diagnostic2`.
2. Install directly using RootHide Sileo (replaces the prior iCleaner experimental tweak).
3. Force close iCleaner Pro, then reopen it. Check the log includes `v=diagnostic2 event=loaded`.
4. Test a **nonessential** cleanup operation followed by iCleaner Pro's own Respring **once**, if comfortable.
5. Send the lines with `v=diagnostic2` from the log. If `target_name=ClockChime` appears near a `sig=15`, this would support a direct process-termination explanation; absence is not conclusive.

**Prefer the already proven workaround** when you do not want additional testing: cancel iCleaner Pro's own Respring and use Control Center Respring.

No changes to iOS version, Dopamine RootHide, ClockChime, Immortalizer, NiceBarX, or SileoRespringFix are required.

## Build
```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
