# Jio STB Fixes (`jio-fixes`)

Magisk module providing core Android TV usability fixes for **Jio JMSK200A (`23.1.11`)** and **JMSB200A (`24.1.39` / `25.1.9`)**, with universal fallback support for other firmware builds.

## Download & Install

1. Grab the latest `jio-fixes.zip` from **[Releases](../../releases)**.
2. Open **Magisk** on your Jio STB → **Modules** → **Install from storage** → select `jio-fixes.zip`.
3. Reboot the STB.

## Features

- **Bluetooth Audio Helper & Global Remote Key Handler (`system/app/JioBtAudioHelper`, `com.jiofix.btaudio`):**
  - Displays a sleek connect/disconnect overlay banner (`BtBannerOverlay`) when Bluetooth A2DP headphones connect or disconnect.
  - Automatically switches the WEIDA RTL8762C Jio BLE Remote (`JioRemoteController`) between **Bluetooth volume mode** (`08 F5 00`) when A2DP headphones connect and **Universal TV IR mode** (`08 F5 01`, preserving `07 F9 01`) when headphones disconnect, so volume keys seamlessly control Bluetooth headphone volume while connected and TV volume via IR when disconnected (initializing the Kehwin SDK only when a Jio remote is bonded/connected so Airtel-only setups avoid 500ms background polling).
  - Automatically switches Airtel Xstream / Omni BLE remotes (`057a:00b7`, `OmniRemoteController`, Omni SSU GATT service `c88d51cb-efda-4708-8e72-cd9e79110171` / characteristic `ea3dddca-cee7-4ada-becf-83e1a94d092a`) between **BT HID volume mode** (`D0 2F 00 02 01 0E`) when A2DP headphones connect and **TV IR volume mode** (`D0 2F 00 02 01 00`) when headphones disconnect, preserving ATVV microphone streaming while Bluetooth audio is active.
  - Eliminates 1–1.5s skipped audio at the start of cold Bluetooth A2DP playback (`ACTION_WARM_A2DP`, `WarmA2dpRunnable`) by pre-warming the A2DP PCM output in `BtAudioService` when `MediaFocusControl.requestAudioFocus()` grants audio focus while BT A2DP is actively connected, paired with a 60s `ro.audio.flinger_standbytime_ms=60000` standby timeout in `system.prop`.
  - Handles Jio & Airtel BLE remote global keys (`GlobalKeyReceiver`, enforced via `GlobalKeyManager` overrides in `services.jar` plus `res/xml/global_keys.xml` in `DoubleTapHomeOverlay.apk`) to launch **Netflix** (`KEYCODE_F7`), **Hotstar** (`KEYCODE_F8`), **JioCinema** (`KEYCODE_F9`), **YouTube** (`KEYCODE_F10`, supporting `com.google.android.youtube.tv`, `org.smarttube.stable`, and `com.jio.yt`), **Prime Video** (`KEYCODE_F11` → `com.amazon.amazonvideo.livingroom`), **All Apps** (`KEYCODE_F12` → `android.intent.action.ALL_APPS`), **Android TV Settings** (`KEYCODE_SETTINGS` → `com.android.tv.settings`), **Live TV** (`KEYCODE_TV` → `com.fenyx.jtv`), and **Bluetooth Toggle** (`KEYCODE_F5` → `com.sahil.btshortcut`), while leaving `KEYCODE_F6` and `KEYCODE_HELP` unmapped.
- **Seamless Bluetooth Connect/Disconnect (`service.sh`):**
  - Disables `com.jio.remote.btserver` (preventing virtual `MobileRemote` QWERTY input creation/removal on headphone ACL events that forces launcher/video reloads), alongside `com.rjil.jiostbsetting`, `com.jio.stb.jioservice`, and `com.jio.stb.rcuupdate` (freeing background memory and letting `android.settings.WIFI_SETTINGS` / `android.settings.SETTINGS` open Android TV Settings directly).
- **Google Cast & Screen Casting Fix (`customize.sh`):**
  - Systemlessly patches `/vendor/lib/libwvhidl.so` (`mediashell_app` -> `u:r:priv_app:`) during module installation so `com.google.android.apps.mediashell` passes Widevine's `signRSA` caller check for Cast JWT authentication and screen casting without needing a `mediashell_app` SELinux domain.
- **Pre-patched Firmware Binaries (`fw_patches/` for `23.1.11`, `24.1.39`, `25.1.9`):**
  - `PackageInstaller.apk`, `DroidTvSettings.apk`, and `services.jar` (sideloading / settings / framework fixes automatically selected for matching firmware in `customize.sh`, including `BluetoothPairingDialog` focus preservation when accessibility services are enabled, `SliceFragment` reload fix after `Pair accessory` / `AddAccessoryActivity`, deterministic `GlobalKeyManager` remote key routing, Double-Tap Home behavior, HDMI-CEC hotplug wakeup when the TV powers on, `InputManagerService` / `AccessibilityManagerService` volume press-and-hold repeat preservation across accessibility `VolumeDialog` toggles, `DisplayContent` wakeup reload prevention for `0x057a` Airtel / `0x2717` Xiaomi BLE remotes, and `MediaFocusControl` Bluetooth A2DP pre-warm).
- **Core Android TV & Provisioning Fixes (`service.sh`, `post-fs-data.sh`, `system.prop`):**
  - Sets provisioning flags (`user_setup_complete`, `device_provisioned`, `tv_user_setup_complete`) and enables Developer Options.
  - Configures Google Assistant / Katniss (`com.google.android.katniss`) as the `android.app.role.ASSISTANT` role holder, voice interaction service, and recognition service on every boot and grants `RECORD_AUDIO`.
  - Enables HDMI-CEC (`hdmi_control_enabled`, defaults `hdmi_control_volume_control_enabled=0` if unset), disables captive portal checks, and configures Backdrop screensaver.
  - Replaces stock launcher, inactivity timer, PackageInstaller, and DroidTvSettings (`.replace` markers + overlays `DoubleTapHomeOverlay.apk` & `TvSettingsOverlay.apk`) and maps remote keys (`Vendor_2717_Product_32b9.kl`, `Vendor_057a_Product_00b7.kl`).
  - **Debloat & Telemetry Cleanup (merged from `jio-debloat`):**
    - Systemlessly hides persistent/unused bloat via `.replace`: `AKA` (`com.jio.adc.aka`), `JioAppOptimizer` (`com.jio.appoptimizer`), `JioCommandReceiver` (`com.rjil.jio.stb.commandreceiver`), `JioSDKService` (`com.jio.sdk`), `JioSTBSetup` (`com.jiostb.fti`), `PODLogService` (`com.rjil.podlogservice`), `JioTalkback` (`com.android.talkback`), and `inputsource` (`com.jio.stb.tifextn`).
    - Disables `com.google.android.feedback`, `com.jio.screensaver` (keeping Backdrop active via `active_dream`, `saved_config_dream`, and `screensaver_components`), `com.android.music`, `com.rjil.jiostbsetting`, `com.jio.stb.jioservice`, `com.jio.stb.rcuupdate`, and unused Calendar sync/provider (`com.google.android.syncadapters.calendar`, `com.android.providers.calendar`), stops the unused Live TV `lnt_dtvkit` daemon (`service.sh`), disables Android error-reporting/activity-logging flags (`send_action_app_error=0`, `activity_starts_logging_enabled=0`), and blocks Jio heartbeat/ACS/push endpoints (`jiodeviceheartbeat-v4.jio.com`, `jiodeviceheartbeat-v6.jio.com`, `dev-jiodeviceheartbeat-*.jio.com`, `acs.oss.jio.com`, `iotacs.jioconnect.com`, `auth.push.jio.com`, `ndelivery.push.jio.com`) in `system/etc/hosts`.
  - Silences Jio proprietary boot video and wakeup chime (`post-fs-data.sh`, `system/media/`) and installs the Android TV 11 ADT-3 boot animation (from [khurramrizvi/atv11_bootanimation](https://github.com/khurramrizvi/atv11_bootanimation)).
  - Auto-fixes MindTheGapps (`MGM`) module layout in `fix_mgm.sh` (both on install in `customize.sh` and before Magisk mount in `post-fs-data.sh` if `MGM` is flashed after `jio-fixes`: moves `GoogleServicesFramework` to `/product/priv-app`, merges `privapp-permissions`, extracts 32-bit `lib/arm/*.so`).
  - Prevents `com.jio.universalsetup` from wiping its local data on first run (`irlearn.xml`).

## Repository Layout

- `customize.sh`, `fix_mgm.sh`, `service.sh`, `post-fs-data.sh`, `system.prop`, `module.prop`, `META-INF/` — Magisk module scripts & metadata
- `system/` — Overlays, keylayouts, boot animation, `.replace` markers, and prebuilt `JioBtAudioHelper.apk`
- `fw_patches/` — Firmware-specific pre-patched `services.jar`, `PackageInstaller.apk`, and `DroidTvSettings.apk` (`23.1.11`, `24.1.39`, `25.1.9`)
- `src/DoubleTapHomeOverlay/` — `DoubleTapHomeOverlay.apk` manifest & XML resources (`global_keys.xml`, `integers.xml`)
- `src/JioBtAudioHelper/` — Smali source files (`smali_classes2/com/jiofix/btaudio/`), `AndroidManifest.xml`, and `build_bt_helper.py`
- `src/pack_module.py` — Zip packager & LF line-ending verifier
