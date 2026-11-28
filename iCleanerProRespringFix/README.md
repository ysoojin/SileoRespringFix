# iCleaner Pro Respring Fix — RootHide test 4 (launchctl1)

## Confirmed diagnostic evidence

The user's diagnostic1 log includes:

- `event=loaded exe=com.ivanobilenchi.icleaner`: **tweak injection works**.
- Four `posix_spawn exe=launchctl` calls around the Respring request.
- Two calls with `backboardd=1` and none with `sbreload=1`.

The diagnostic1 recording does **not** contain the exact launchctl subcommands, so the behavior of the new fix is still **unverified**.

## Test 4: narrowly scoped fix

The tweak changes only these calls, **when made inside iCleaner Pro**, to RootHide `killall SpringBoard`:

- `launchctl stop com.apple.backboardd`
- `launchctl stop system/com.apple.backboardd`
- `launchctl kickstart -k system/com.apple.backboardd`

An unrecognized launchctl call is passed through without modification. Existing sbreload interception remains as a fallback. The app-specific bundle and executable filters remain in place.

Other tools and all other `launchctl` operations are untouched. The original SileoRespringFix is unchanged.

## Testing

1. Install `0.1.2~launchctl1` from the iCleaner test-4 GitHub prerelease in RootHide Sileo (it upgrades diagnostic1).
2. Close and reopen iCleaner Pro, confirm ClockChime ⏳ is visible.
3. Test a noncritical operation and accept iCleaner Pro's own Respring once.
4. Check the ClockChime ⏳ and the log at `/var/mobile/Documents/iCleanerProRespringFix.log`.
5. If the log shows `event=replace_launchctl_backboardd`, the targeted call was replaced. If not, the launchctl command shape differs from the recognized patterns.

If the fix fails, cancel iCleaner's own Respring next time and use Control Center Respring, which is known to preserve ⏳. Do not change iOS/jailbreak or disable essential tweaks to test. If iCleaner requires a userspace reboot rather than Respring, cancel.

## Build

```sh
cd iCleanerProRespringFix
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```
