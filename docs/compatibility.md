# Compatibility

The module installs only on a device whose identity matches a profile **exactly**.
Anything else aborts before a single file is staged.

## Supported identities

| Profile | Modifies firmware binaries | Status |
|---|---|---|
| `jmsk200a-23.1.11` | yes (`fw_patches/23.1.11` equivalent, payload `fw/23.1.11`) | the original target; behaviour matches v1.39 by default |
| `jmsc200a-25.1.9` | no — stock `services.jar`, `DroidTvSettings.apk`, `PackageInstaller.apk` | second target, validated for detection and staging only |

Match inputs (`jf_match_profile` in `lib/profile.sh`):

| Field | Source |
|---|---|
| model | `ro.product.model` |
| display | `ro.build.display.id` (or `display_prefix` for the original target, see note) |
| sdk | `ro.build.version.sdk` |
| abi | `ro.product.cpu.abi` |

All four must be non-empty and equal the profile values. `ro.product.device` is
reported but never used for matching: it is `MSTB` on both known devices.

### Note on `display_prefix`

`profiles/jmsk200a-23.1.11.conf` uses `display_prefix=JioSTB-JMSK200A-23.1.11`
because the exact build id of the original target has not been confirmed by the
maintainer. The prefix match rejects a longer version (`23.1.110`) and never
matches a different model. Maintainers: replace it with the exact `display=` value
once confirmed, and record it here.

### Explicitly not supported

* JMSB200A / any other model, even at the same firmware version.
* A different firmware on a supported model. Firmware binaries are only shipped
  for a build we can name; the installer does not guess.
* Missing, truncated or contradictory properties.

Unsupported installs print the identity it saw and stop:

```
- Error: unsupported device: no exact profile for model=... display=... sdk=... abi=...
- No changes were made. Supported targets are listed in docs/compatibility.md.
```

## What each profile is allowed to change

| Area | `jmsk200a-23.1.11` | `jmsc200a-25.1.9` |
|---|---|---|
| framework / Settings / installer | pre-patched set for 23.1.11, hash-verified | untouched |
| `.replace` debloat | 36 markers (`debloat=legacy` default) | none (`debloat=none` default) |
| product overlays | with the patched Settings | not shipped |
| vendor keylayouts | `debloat`-independent, `keylayout=vendor` | capped to `none` |
| hosts sinkhole | on | off |
| boot animation | ATV11 | stock |
| ZRAM / CPU / animations / CEC | on, as in v1.39 | off |
| Bluetooth helper | on | capped off (not validated on this box yet) |

Caps live in the profile (`caps.<key>`) and are enforced at resolve time: a request
the profile does not support falls back to the profile default and is reported.

## Interactive preview

```
tools/preview.sh --serial <ip:port>      # read-only, no root required
```

It prints identity, the resolved plan, current kernel/settings state, installed
modules and competing owners of the same paths. It never writes to the device.

## Before flashing

* Back up `boot`, `boot_a`, `logo` and your current Magisk modules.
* Know how to disable modules from a bootlooped box (see `docs/recovery.md`).
* Read `docs/configuration.md` if you want anything other than the defaults.
