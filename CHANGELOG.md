# Changelog

## v1.40-model-aware (unreleased)

Compatibility-breaking by design: unsupported devices are no longer modified.

### Added

* Exact device profiles (`profiles/*.conf`) for `JMSK200A 23.1.11` and
  `JMSC200A 25.1.9`; unknown or partially matching identities abort before any write.
* Optional user configuration `/data/adb/jio-fixes/config.conf` (parsed as data, never
  sourced) with per-feature defaults and profile caps.
* Read-only preflight: `tools/preview.sh --serial ...`.
* `bin/jio-fixes status|plan|journal|restore|ack`.
* Settings/package journal and `restore` (dry-run supported), with a restore kit that
  survives module removal.
* Module-scoped boot guard: disables only `jio-fixes` after 3 boots without a healthy
  start, no forced reboot loop.
* `uninstall.sh` that preserves the journal and prints the recovery steps.
* Payload staging: firmware, debloat markers, overlays, keylayouts, hosts, boot art and
  helper APKs ship under `payload/` and are mounted only when the plan selects them.
* Conflict detection: paths owned by another module are skipped and reported.
* `docs/` (compatibility, configuration, recovery, testing), host test-suite and CI.

### Changed

* `customize.sh` resolves a plan and validates it **before** staging anything; firmware
  payloads are hash-verified and installed all-or-nothing.
* `service.sh` is feature-gated, journals every persistent write, and never updates a
  setting that is already correct.
* ZRAM relayout refuses to touch a swap device in use, verifies each step and
  re-initialises a usable swap on failure (previously it reset live swap).
* CPU floor only raises an existing `schedutil` policy to a frequency the kernel lists;
  maximum frequency, governor and `rate_limit_us` are left alone.
* `fix_mgm.sh` is provider-aware: no provider, or more than one, means no edits.
* `post-fs-data.sh` acts only when `plan.conf` exists and restarts `bootanim` only when
  a custom animation was staged.
* `src/pack_module.py` uses an explicit shipping list, verifies LF, duplicates, and
  generates firmware manifests.

### Removed

* Automatic `pm uninstall` of `com.google.android.youtube.tv` and
  `com.sahil.btshortcut`. Installing the module no longer deletes anything.
* Removing/installing `com.jio.universalsetup` and writing its private
  `shared_prefs/irlearn.xml`; the package is only put in the journaled disabled state
  when `debloat=legacy`.
* Comments in the persisted `config.prop` style file.
* `system.prop` from the repository: it is generated from the plan so properties are
  never applied unconditionally.

### Unchanged

* One module id (`jio-fixes`), one release ZIP, same install flow.
* Defaults on `JMSK200A` reproduce v1.39: same debloat set, hosts, ATV11 animation,
  overlays, keylayouts, helpers, 768 MiB LZ4 / 500 MHz / 0.5x / CEC.
