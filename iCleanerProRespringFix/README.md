# iCleanerPro RootHide — 0.2.3~cleanup1 (experimental)

**Not a production release.** This package builds only as a separate GitHub Actions artifact. The proven v0.2.2 Release is unchanged.

## Why this exists

On the reported **iPhone 14 Pro Max, iOS 17.0, Dopamine RootHide, iCleaner Pro 7.10.0**, iCleaner's addons Respring was fixed by the existing `+[ICThisDevice respring]` hook. But after **Clean → Yes (Respring)** the ClockChime Immortalizer ⏳ icon disappeared. Excluding ClockChime in iCleaner prevents the earlier "ClockChime Terminated" banner but not the disappearance after restarting.

Static inspection of the uploaded original DEB `com.exile90.icleanerpro_7.10.0_iphoneos-arm64e` found that the cleanup-completion alert sends `deviceAction=2`, which uses `-[UIDevice rebuildUICacheAndRespring]`. That method calls `+[ICThisDevice uicache]`, waits ~3 seconds, and then calls `-[UIDevice respring]`, which finally calls `+[ICThisDevice respring]`. Thus the existing v0.2.2 hook is too late to avoid the `uicache` step.

## Test change

This build retains the original **v0.2.2 class-method respring hook** but additionally replaces `-[UIDevice rebuildUICacheAndRespring]` with a SpringBoard-only restart, omitting `uicache`. This specifically tests whether the extra step is responsible.

**Side effect:** Any explicit "Rebuild UICache and Respring" feature using the same `UIDevice` method is also intercepted, and will *not* rebuild UICache. Revert to 0.2.2 if you need that function. No system-wide hooks or extra test dialogs.

## Cautious test

1. Do not test unless the ClockChime hourglass is already restored/healthy. A test build does not repair a previously broken hourglass.
2. Keep **ClockChime excluded** in iCleaner.
3. Upgrade only the iCleanerPro RootHide package to 0.2.3~cleanup1 using RootHide Sileo. The package ID is unchanged.
4. Fully quit and relaunch iCleaner, then run **Clean** once with minimal safe options. Only after cleaning finishes and the **Yes / Respring** prompt appears, check whether the hourglass is still visible.
5. If the hourglass has already disappeared **before** the prompt, stop: cleaning itself is still damaging its state.
6. If the hourglass remains, select the iCleaner Yes/Respring once and check whether ⏳ remains afterwards. If it disappears again, do not repeat; revert to v0.2.2 and report exactly when it disappeared.

This tweak is not confirmed to solve the issue. In particular, `uicache` is a hypothesis, not a proven cause.

No SileoRespringFix/Lynx2RespringFix source or Releases are modified.
