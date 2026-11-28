# SileoRespringFix — RootHide build

This fork builds a **native RootHide** package of [Nightwind's SileoRespringFix](https://github.com/NightwindDev/SileoRespringFix). It changes Sileo's Respring button from `sbreload` to `killall SpringBoard`.

## Why not use RootHide Patcher?

RootHide Patcher deliberately rejects package identifiers containing `sileo`. Renaming a package to bypass its compatibility check does **not** establish that the tweak is compatible. This fork uses the official RootHide Theos package scheme instead.

## Build

Install [roothide/theos](https://github.com/roothide/theos) and its iOS SDK, then run:

```sh
make clean
make package THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1
```

Find the `*_iphoneos-arm64e.deb` file under `packages/`. Install that file **directly** in the RootHide Sileo; do **not** feed it back into RootHide Patcher.

### GitHub Actions

Open the **Actions** tab, select **Build RootHide DEB**, and run the workflow (or open a pull request). After a successful run, download the `SileoRespringFix-RootHide` artifact and extract the `.deb` before installing it.

## Changes in this fork

- Uses `THEOS_PACKAGE_SCHEME=roothide` and no longer pins a missing iPhoneOS14.4 SDK.
- Resolves RootHide's randomized jailbreak directory using `jbroot("/usr/bin/killall")`.
- Links against `libroothide`.
- Preserves the original Sileo application bundle filter and package identifier.

## Important

This build has **not been device-tested**. Sileo's internal classes may have changed since the original 2023 tweak, so successful compilation and installation do not prove that the button hook works. The tweak restarts SpringBoard; only test when your device is stable. You can still choose **Respring Later** in Sileo and respring from Control Center instead.

The original project is MIT licensed.
