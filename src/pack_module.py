import hashlib
import os
import sys
import zipfile

MOD_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST_DIR = os.path.join(MOD_DIR, "dist")
OUT_ZIP = os.path.join(DIST_DIR, "jio-fixes.zip")

# Explicit shipping list. Everything else in the repository (sources, tests,
# docs, CI, local artefacts) is development material and must not be installed.
INCLUDE_FILES = [
    "module.prop",
    "customize.sh",
    "service.sh",
    "post-fs-data.sh",
    "uninstall.sh",
    "fix_mgm.sh",
]
INCLUDE_DIRS = ["META-INF", "lib", "profiles", "payload", "bin"]

# Never shipped: generated at install time or local-only.
EXCLUDE_RELPATHS = {"system.prop", "plan.conf", "conflicts.txt", "payload/INVENTORY.tsv"}

TEXT_EXT = {".sh", ".prop", ".conf", ".kl", ".xml", ".md", ".txt", ".py", ".yml", ""}

LF_FILES = [
    "customize.sh",
    "service.sh",
    "post-fs-data.sh",
    "uninstall.sh",
    "fix_mgm.sh",
    "module.prop",
    "bin/jio-fixes",
    "lib/common.sh",
    "lib/profile.sh",
    "lib/guard.sh",
    "META-INF/com/google/android/update-binary",
    "META-INF/com/google/android/updater-script",
]


def sha256(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def build_fw_manifests() -> None:
    """Write payload/fw/<fw>/MANIFEST.sha256 for every firmware payload dir."""
    root = os.path.join(MOD_DIR, "payload", "fw")
    if not os.path.isdir(root):
        return
    for fw in sorted(os.listdir(root)):
        fwdir = os.path.join(root, fw)
        if not os.path.isdir(fwdir):
            continue
        lines = []
        for dp, dns, fns in os.walk(fwdir):
            dns.sort()
            for fn in sorted(fns):
                if fn == "MANIFEST.sha256":
                    continue
                full = os.path.join(dp, fn)
                rel = os.path.relpath(full, fwdir).replace("\\", "/")
                lines.append(f"{sha256(full)}  {rel}")
        manifest = os.path.join(fwdir, "MANIFEST.sha256")
        with open(manifest, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(lines) + "\n")
        print(f"manifest: payload/fw/{fw}/MANIFEST.sha256 ({len(lines)} entries)")


def collect() -> list[tuple[str, str]]:
    entries: list[tuple[str, str]] = []
    for rel in INCLUDE_FILES:
        full = os.path.join(MOD_DIR, rel)
        if not os.path.isfile(full):
            sys.exit(f"missing required file: {rel}")
        entries.append((rel, full))
    for rel_dir in INCLUDE_DIRS:
        base = os.path.join(MOD_DIR, rel_dir)
        if not os.path.isdir(base):
            continue
        for dp, dns, fns in os.walk(base):
            dns.sort()
            for fn in sorted(fns):
                full = os.path.join(dp, fn)
                rel = os.path.relpath(full, MOD_DIR).replace("\\", "/")
                if rel in EXCLUDE_RELPATHS or rel.endswith(".pyc"):
                    continue
                entries.append((rel, full))
    seen: set[str] = set()
    for rel, _ in entries:
        if rel in seen:
            sys.exit(f"duplicate zip entry: {rel}")
        seen.add(rel)
    return sorted(entries, key=lambda e: e[0])


def verify_text(rel: str, data: bytes) -> bytes:
    ext = os.path.splitext(rel)[1]
    if rel in LF_FILES or ext in TEXT_EXT:
        if b"\r\n" in data:
            print(f"normalised CRLF -> LF: {rel}")
            data = data.replace(b"\r\n", b"\n")
    return data


def main() -> None:
    build_fw_manifests()
    entries = collect()
    os.makedirs(DIST_DIR, exist_ok=True)
    tmp = OUT_ZIP + ".tmp"
    if os.path.exists(tmp):
        os.remove(tmp)

    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
        for rel, full in entries:
            with open(full, "rb") as f:
                data = f.read()
            data = verify_text(rel, data)
            info = zipfile.ZipInfo(rel)
            info.external_attr = (0o755 if rel.endswith((".sh", "jio-fixes")) else 0o644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, data)

    os.replace(tmp, OUT_ZIP)

    with zipfile.ZipFile(OUT_ZIP) as z:
        bad = z.testzip()
        assert bad is None, f"corrupt zip entry: {bad}"
        names = z.namelist()
        for chk in LF_FILES:
            if chk in names:
                assert b"\r" not in z.read(chk), f"CR found in {chk}"
        print(f"entries: {len(names)}  size: {os.path.getsize(OUT_ZIP)/1048576:.2f} MiB")
        print(f"payload fw sets: {sorted({n.split('/')[2] for n in names if n.startswith('payload/fw/')})}")
        print(f"sha256: {sha256(OUT_ZIP)}")
    print(f"built: {OUT_ZIP}")


if __name__ == "__main__":
    main()
