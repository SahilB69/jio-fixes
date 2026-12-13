# Recovery

Three separate mechanisms, because they cover different failures.

## 1. Boot guard (automatic)

`lib/guard.sh` counts boots that never reached a healthy start:

* `post-fs-data.sh` increments a counter per distinct boot id.
* `service.sh` clears it **only** after boot completed, Package Manager answers and a
  HOME activity resolves.
* After **3** consecutive incomplete boots, the module writes `disable` inside its own
  directory and stops touching anything else on that boot. It does not reboot, does
  not disable other modules and does not clear data.

Limits, stated honestly:

* A failure before `post-fs-data.sh` runs (bad mount, broken firmware payload) is not
  counted.
* The `disable` file takes effect on the **next** boot, because module files are
  already mounted when `post-fs-data.sh` runs.
* If the box cannot boot far enough to run scripts at all, use the manual route below.

## 2. Manual disable (always available)

From a PC with ADB, or from TWRP:

```
adb shell "PATH=/debug_ramdisk:/sbin:$PATH; su -c 'touch /data/adb/modules/jio-fixes/disable'"
adb reboot
```

Any Magisk module can also be removed from a bootlooped device with:

```
adb shell "PATH=/debug_ramdisk:/sbin:$PATH; su -c 'magisk --remove-modules'"
```

Disabling is not the same as reverting: settings written by `service.sh` persist
after the module is disabled. Use the journal to revert them.

## 3. Journal and restore

Before its first write to a setting, `service.sh` records:

```
kind     namespace  key                    original        applied
settings global     hdmi_control_enabled   0               1
pkg      com.android.music  -              enabled         disabled
note     role.ASSISTANT     -              before          com.google.android.katniss
```

Location: `/data/adb/jio-fixes/state/journal.tsv` (root-only).

```
sh /data/adb/modules/jio-fixes/bin/jio-fixes journal
sh /data/adb/modules/jio-fixes/bin/jio-fixes restore --dry-run
sh /data/adb/modules/jio-fixes/bin/jio-fixes restore
```

Restore rules:

* A key is reverted **only** if its current value still equals what the module
  applied. If the user changed it later, it is kept and reported.
* A key that was unset before is **deleted**, never set to the string `null`.
* Package state is restored to its recorded original (`enabled`/`disabled`).
* Afterwards the journal is archived, so a second `restore` is a no-op.

The restore kit is copied to `/data/adb/jio-fixes/restore/` at install time, so it
still works after the module directory is gone.

## Order of operations for removal

1. `bin/jio-fixes restore --dry-run` and read it.
2. `bin/jio-fixes restore`.
3. Disable/remove the module in Magisk.
4. Reboot.

`uninstall.sh` does not restore settings: Android services are not guaranteed during
removal, so it only preserves the journal and prints the commands above.

## What is intentionally not restored automatically

* Kernel state (CPU floor, ZRAM layout) — transient; a reboot restores defaults.
  `restore` does not attempt to re-lay out a live swap device.
* Caches invalidated by an install (`/data/system/package_cache`) — rebuilt by
  Android.
* Anything the user changed after the module applied it.

## Reporting a bootloop

Include: device identity (`getprop ro.product.model`, `ro.build.display.id`,
`ro.build.version.sdk`, `ro.product.cpu.abi`), the resolved `plan.conf`, the tail of
`/cache/magisk.log`, `bin/jio-fixes status` and the journal (redact serials).
