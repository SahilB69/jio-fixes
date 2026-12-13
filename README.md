# Jio STB Fixes (`jio-fixes`)

Model-aware Magisk module for Jio set-top boxes. It replaces v1.39's "apply
everything everywhere" behaviour with **one exact device profile per supported
build**: unsupported devices are left completely untouched, and every optional
change is a named, reversible switch.

| Profile | Firmware binaries | Default behaviour |
|---|---|---|
| `JMSK200A` `23.1.11` | pre-patched set, hash-verified | identical to v1.39 |
| `JMSC200A` `25.1.9` | stock kept | changes nothing unless you ask |

Anything else — another model, another firmware, or an incomplete identity —
aborts during install before a single file is staged.

## Install

1. *(optional)* write `/data/adb/jio-fixes/config.conf` — see
   [docs/configuration.md](docs/configuration.md).
2. Grab `jio-fixes.zip` from [Releases](../../releases).
3. Magisk → **Modules** → **Install from storage** → select the ZIP → reboot.

Check the result:

```
sh /data/adb/modules/jio-fixes/bin/jio-fixes status
```

## Preview before you install

Read-only, no root required, nothing is written:

```
tools/preview.sh --serial 192.168.1.50:5555
```

It prints the device identity, the resolved plan for that build, the current
CPU/ZRAM/settings state, installed modules and any other module that owns the same
paths.

## Features

Everything below is a per-feature option; see
[docs/configuration.md](docs/configuration.md) for the full table.

* **Debloat** (`debloat=legacy|custom|none`) — systemless `.replace` markers. Package
  state, when a build needs it, is journaled and reversible. **Nothing is ever
  uninstalled.**
* **Telemetry/OTA sinkhole** (`telemetry_block`) — Jio OTA, TR-069, ACS, heartbeat,
  push and ad endpoints in `hosts`.
* **Boot animation** (`boot_art`) and wake-chime/boot-video suppression.
* **HDMI-CEC** (`cec`) — enables CEC only; volume routing and TV power-off stay as
  the user set them.
* **Animations** (`animations`) — window/transition/animator scales at 0.5×.
* **Performance** (`cpu`, `zram`) — raise a supported `schedutil` floor to 500 MHz and
  optionally use 768 MiB LZ4 ZRAM. ZRAM is only relaid out when swap is provably
  unused, and the old state is restored if any step fails.
* **Bluetooth audio helper** (`bt_audio`) — `JioBtAudioHelper`: connect/disconnect
  banner, BT/IR volume mode switching for Jio and Airtel Omni remotes, A2DP pre-warm.
* **Bluetooth toggle** (`bt_toggle`) — `BluetoothToggle` shortcut app.
* **Inactivity popup suppression** (`inactivity`), **Assistant/Katniss wiring**
  (`assistant`), **provisioning flags** (`provisioning`), **ADB persistence**
  (`adb_keepalive`), **HOME selection** (`home`).
* **Google package repair** (`google_fix=auto`) — fixes the layout of *one already
  installed* known provider module (GSF on `product`, merged privapp permissions,
  `lib/arm` extraction). Multiple providers is a conflict and is skipped.
* **Vendor keylayouts**, product overlays, and firmware patches — only on the build
  they were made for.

## What changed from v1.39

* Unsupported devices: **no more "universal fixes"** that hide apps and uninstall
  packages on a model nobody tested.
* No `pm uninstall` of YouTube TV / Bluetooth Toggle. If a different signer already
  provides the package, the bundled app is not staged at all.
* Every persistent setting is journaled before its first write, and can be reverted.
* A module-scoped boot guard replaces the "count boots and hope" behaviour: after
  three boots without a healthy start, only `jio-fixes` is disabled, with no reboot
  loop.
* ZRAM is no longer reset while it holds live pages.
* Conflicts with other modules are reported instead of overwritten.

Full detail in [CHANGELOG.md](CHANGELOG.md).

## Files

```
customize.sh          plan resolution + selective staging (fails closed)
service.sh            late_start features, journaled settings, health ack
post-fs-data.sh       boot guard, Google provider repair, bootanim restart
fix_mgm.sh            provider-aware Google layout repair (sourced)
uninstall.sh          preserves state, prints recovery steps
lib/                  detection, config parsing, journal, guard
profiles/             one exact identity per supported build
payload/              everything mountable, staged only when selected
bin/jio-fixes         status / plan / journal / restore / ack
tools/preview.sh      read-only preflight
tests/                host suite (no device needed)
docs/                 compatibility, configuration, recovery, testing
src/pack_module.py    explicit shipping list, manifests, LF/duplicate checks
```

## Recovery

Short version: `bin/jio-fixes restore --dry-run`, then `restore`, then disable the
module and reboot. Manual disable from a bootlooped box:

```
adb shell "PATH=/debug_ramdisk:/sbin:$PATH; su -c 'touch /data/adb/modules/jio-fixes/disable'"
adb reboot
```

Details, limits and what is *not* restored automatically:
[docs/recovery.md](docs/recovery.md).

## Requirements

Magisk 24+ (magic mount), Android 11 / SDK 30, 32-bit ARM. The `JMSC200A` profile is
detection- and staging-validated; its Bluetooth helper and vendor keylayouts are not
validated on that box yet and are therefore capped off.

## Credits

* `JioBtAudioHelper`, `BluetoothToggle`, the GlobalKey shortcut set, the ATV11 boot
  animation and the original 23.1.11 firmware patches: this project's author and the
  community members who produced them.
* ATV11 boot animation: [khurramrizvi/atv11_bootanimation](https://github.com/khurramrizvi/atv11_bootanimation).
* Google layout knowledge (GSF on `product`, privapp merge, `lib/arm`) is shared with
  other Jio STB fix projects; the code here is independent and provider-agnostic.

## License

No license file is present in this repository, so no license is granted beyond what
GitHub's terms allow. Do not redistribute the ZIP or its bundled binaries without the
maintainer's permission.
