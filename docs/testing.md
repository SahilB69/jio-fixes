# Testing

## Host test-suite (no device, no root, no network)

```
bash tests/run.sh            # all cases
bash tests/run.sh -k c200a   # filter
KEEP=1 bash tests/run.sh     # keep the sandbox for inspection
```

The suite copies the repository into a temporary sandbox, substitutes `getprop`,
`pm`, `settings`, `cmd`, `dumpsys`, `ui_print`, `abort`, `set_perm*`, `chcon`,
`mkswap`, `swapon`, `swapoff` and `sha256sum`, and then executes the real
`customize.sh`, `service.sh`, `post-fs-data.sh` and `bin/jio-fixes` — not copies of
their logic. Sysfs/procfs access is redirected through `JF_SYSFS` to a fake tree.

Covered:

| Case | Asserts |
|---|---|
| `k200a-default` | firmware + debloat + overlays + keylayouts + hosts + boot art staged, official YouTube untouched, plan values, payload dropped, restore kit installed |
| `c200a-default` | nothing staged, no `system/` tree, no `system.prop`, stock plan |
| `c200a-optin` | user choices applied, profile caps enforced (`keylayout`, `bt_audio`), allowlisted custom debloat only |
| `unsupported` / `near_match` / `empty_identity` | abort before any write; `23.1.110` is not a prefix match |
| `bad_config` | injection, unknown key, duplicate and traversal values are rejected; defaults kept |
| `conflict` | another module owning the same path is skipped and reported, install continues |
| `youtube` | official app never replaced; own bridge preserved on upgrade; user-installed provider never shadowed |
| `service-busy-swap` | live swap is not reset, deferral recorded, CPU floor raised, settings journaled |
| `service-resize` | 768 MiB LZ4 applied, swap active again |
| `service-no-plan` | missing plan.conf means zero mutations |
| `guard` | 3 failed boots then module-scoped disable, no other module touched |
| `restore` | dry-run is read-only, originals restored, unset keys deleted, user edits preserved |
| `packer` | explicit shipping list, no dev material, manifest generated, LF enforced |

CI runs `sh -n`, blocking shellcheck (with the Android/mksh exceptions documented in
the workflow), the suite and the packager, on Ubuntu, and uploads the built ZIP.

A note on check visibility: the workflow file arrives with this PR, and workflows
from a fork need maintainer approval before they run in the base repository. Until
then the PR shows no checks; the same workflow runs green on every push to the fork
branch and the run URL is linked in the PR conversation.

## Device validation checklist

Fill this in per build and attach it to the PR. One change at a time.

### Install / upgrade

- [ ] Fresh install on `JMSK200A 23.1.11`; `plan.conf` matches expectations
- [ ] Upgrade from v1.39 with an existing bridge: user apps still launch
- [ ] Fresh install on `JMSC200A 25.1.9`: nothing staged, box identical to before
- [ ] `bin/jio-fixes status` after reboot shows applied/skipped correctly

### Device behaviour (`JMSC200A`, default plan)

- [ ] HDMI input, Live TV, Settings, DocumentsUI picker, installer UI (open a
      trusted APK and tap through), remote pairing, accessibility services
- [ ] HOME unchanged, silent startup, no repeatable crashes in `logcat -b crash`
- [ ] Three cold boots (power-on → responsive HOME) and two standby cycles

### Opt-ins

- [ ] `home=talkies`: HOME switches, survives reboot, falls back if Talkies is removed
- [ ] `cpu=schedutil_500` / `zram=lz4_768`: read back effective values; measure
      launch latency, reloads, swap use, temperature, throttling
- [ ] `animations=0.5`, `cec=on`: verify in Settings UI and with the TV
- [ ] `bt_audio=auto` on K200A: connect/disconnect, banner, volume mode, first-second
      audio, reconnects after standby

### Rollback

- [ ] `restore --dry-run` lists the expected keys
- [ ] `restore` reverts, keeps later user edits, archives the journal
- [ ] Disable + reboot returns the box to the pre-install state for kernel features

## Measuring performance claims

Record stock → CPU-only → CPU+ZRAM on the same boot type with the same workload
(Talkies → streaming app → music → Talkies), a fixed warm-up and the same network.
Report medians, not single samples, and state what was installed. No speedup claim
without comparable measurements.
