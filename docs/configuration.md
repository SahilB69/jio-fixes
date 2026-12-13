# Configuration

Optional. Without a config file the module runs the profile defaults
(`profiles/<profile>.conf`), which reproduce v1.39 behaviour on `JMSK200A` and
change nothing on `JMSC200A`.

## Where

```
/data/adb/jio-fixes/config.conf      # 0600, root-owned, directory 0700
```

The file is read at **install time**. Create it before installing (or reinstall the
ZIP afterwards) — editing it on a booted box does not unmount files that were
already staged.

Example (opt in on a `JMSC200A`):

```ini
home=talkies
inactivity=off
telemetry_block=on
cpu=schedutil_500
zram=lz4_768
animations=0.5
cec=on
```

## Keys

| Key | Values | Default K200A | Default C200A | Effect |
|---|---|---|---|---|
| `home` | `keep` `talkies` `stock` | keep | keep | select HOME once; verified, with fallback |
| `youtube` | `auto` `preserve` `bridge` | auto | preserve | `auto` keeps an existing bridge only; never replaces another signer |
| `debloat` | `none` `legacy` `custom` | legacy | none | `.replace` markers; journaled package state, no uninstall |
| `debloat_custom` | space-separated component names | — | — | only with `debloat=custom`; must exist in `payload/k200a/debloat.allowlist` |
| `telemetry_block` | `on` `off` | on | off | OTA/TR-069/ACS hosts entries |
| `boot_art` | `stock` `atv11` | atv11 | stock | boot animation |
| `boot_video_mute` | `on` `off` | on | off (capped) | `persist.vendor.media.bootvideo=0` |
| `wake_chime` | `on` `off` | off | on | silences the wake chime asset |
| `keylayout` | `vendor` `none` | vendor | none (capped) | `Vendor_2717`, `Vendor_057a` keylayouts |
| `cpu` | `stock` `schedutil_500` | schedutil_500 | stock | raises a schedutil floor to a listed 500 MHz |
| `zram` | `stock` `lz4_768` | lz4_768 | stock | 768 MiB LZ4, refused while swap is in use |
| `animations` | `stock` `0.5` | 0.5 | stock | three window/transition/animator scales |
| `cec` | `stock` `on` | on | stock | `hdmi_control_enabled` only |
| `inactivity` | `keep` `off` | off | keep | Jio inactivity popup settings |
| `assistant` | `keep` `katniss` | katniss | keep | ASSISTANT role + voice services |
| `provisioning` | `keep` `on` | on | keep | setup/provisioning flags |
| `adb_keepalive` | `off` `on` | on | off | keep ADB enabled + `persist.sys.usb.config` |
| `google_fix` | `auto` `off` | auto | off | repair one installed Google provider module |
| `bt_audio` | `off` `auto` | auto | off (capped) | `JioBtAudioHelper` |
| `bt_toggle` | `off` `on` | on | off | `BluetoothToggle` shortcut app |

## parsing rules

* `key=value`, one per line, `#` starts a comment.
* Unknown keys, invalid values, duplicates and non-`key=value` lines are rejected.
* A rejected file is **ignored entirely** and the profile defaults are used; the
  installer says so. There is no partial application and no `source`/`eval` of the
  file, so a malformed line cannot execute code.
* `caps.<key>` in the profile limits what a profile supports. Requesting something
  outside the cap falls back to the profile default with a message.
* `debloat_custom` names are checked against `payload/k200a/debloat.allowlist`;
  anything else is ignored.

## Changing behaviour later

| Change | How |
|---|---|
| anything that mounts files (debloat, overlays, hosts, boot art, keylayouts, helper apps, firmware) | edit config, reinstall the ZIP, reboot |
| kernel/settings features (cpu, zram, animations, cec, inactivity, assistant, provisioning, adb) | edit config, reinstall, reboot (service.sh re-applies; journal keeps originals) |
| revert everything the module changed | `bin/jio-fixes restore --dry-run` then `restore` (see `docs/recovery.md`) |

## Verify what actually happened

```
sh /data/adb/modules/jio-fixes/bin/jio-fixes status
```

`status` shows the stored plan, what the last boot applied/skipped, conflicts, the
boot-guard counter, the journal size and the current kernel values. `plan.conf`
inside the module directory is the authoritative resolved plan the boot scripts
obey.
