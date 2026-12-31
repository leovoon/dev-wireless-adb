# dev/wireless adb

<p align="center">
  <img src="res/mipmap-xxxhdpi/ic_launcher.png" width="128" alt="dev/wireless adb icon">
</p>

<p align="center">
  A tiny Android shortcut that opens <strong>Wireless debugging</strong> when Developer options is on,<br>
  and <strong>Developer options</strong> when it is off.
</p>

<p align="center">
  <img alt="Android 5.0+" src="https://img.shields.io/badge/Android-5.0%2B-3ddc84?logo=android&logoColor=white">
  <img alt="APK size: about 12 KB" src="https://img.shields.io/badge/APK-12%20KB-2496ed">
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-lightgrey">
  <a href="https://github.com/leovoon/dev-wireless-adb/releases/latest"><img alt="Download APK" src="https://img.shields.io/badge/Download-APK-2ea44f?logo=github&logoColor=white"></a>
</p>

<p align="center">
  by <a href="https://github.com/leovoon">leovoon</a>
</p>

## Why

Wireless debugging is buried in Developer options. This app is one tap:

- **Developer options on** -> opens Wireless debugging.
- **Developer options off** -> opens Developer options, so you can turn it on.
- **No background service, no ads, no dependencies, no permissions.**

## Install

Download the latest APK from [Releases](https://github.com/leovoon/dev-wireless-adb/releases/latest), then open it on your phone.

Or install with adb:

```sh
adb install -r DevWirelessAdb-release.apk
```

After install, the app appears as **dev/wireless adb**.

## Build

```sh
./build.sh release   # release key
./build.sh debug     # Android debug key
```

Needs `ANDROID_HOME` (or `ANDROID_SDK_ROOT`) with build-tools, platform 36, and a JDK.

Release builds use the local key in `.signing/` (not committed).
Keep a backup of the keystore and password. Updates must use the same key.

## Behavior

`MainActivity` checks `Settings.Global.DEVELOPMENT_SETTINGS_ENABLED`, then finishes.

When Developer options is on, it opens Developer options first, then tries to
put Wireless debugging on top of it:

1. `android.settings.WIRELESS_DEBUGGING_SETTINGS`
2. vivo Settings: `com.vivo.settings.VivoSubSettings` with extra
   `:settings:show_fragment` = `com.android.settings.development.WirelessDebuggingFragment`
3. `Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS` (Developer options)
4. `Settings.ACTION_DEVICE_INFO_SETTINGS` (About phone)

Press Back from Wireless debugging to return to Developer options.

When Developer options is off, it skips Wireless debugging and opens
`Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS` (Developer options).
If that fails, it opens About phone.

## Details

| | |
|---|---|
| Package | `com.example.devoptions` |
| Version | 1.5 (code 6) |
| Author | [leovoon](https://github.com/leovoon) |
| Min Android | 5.0 (API 21) |
| Target Android | 16 (API 36) |
| APK size | about 12 KB |
| Tested on | vivo V2463A, Android 16 |

The app has no Gradle, Android Studio, AndroidX, or library dependencies.
