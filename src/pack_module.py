import os
import zipfile

MOD_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST_DIR = os.path.join(MOD_DIR, "dist")
OUT_ZIP = os.path.join(DIST_DIR, "jio-fixes.zip")

EXCLUDE_DIRS = {".git", ".github", "dist", "src", "__pycache__"}
EXCLUDE_FILES = {".gitignore", ".gitattributes", "README.md"}

# Ensure LF line endings on all shell/prop/hosts/keylayout/updater scripts inside the zip
LF_FILES = [
    "customize.sh",
    "fix_mgm.sh",
    "module.prop",
    "post-fs-data.sh",
    "service.sh",
    "system.prop",
    os.path.join("system", "etc", "hosts"),
    os.path.join("system", "system_ext", "etc", "selinux", "system_ext_mac_permissions.xml"),
    os.path.join("system", "usr", "keylayout", "Vendor_057a_Product_00b7.kl"),
    os.path.join("system", "usr", "keylayout", "Vendor_2717_Product_32b9.kl"),
    os.path.join("fw_patches", "23.1.11", "SHA256SUMS"),
    os.path.join("META-INF", "com", "google", "android", "update-binary"),
    os.path.join("META-INF", "com", "google", "android", "updater-script"),
]


def main() -> None:
    os.makedirs(DIST_DIR, exist_ok=True)
    lf_arc_set = {rel.replace("\\", "/") for rel in LF_FILES}

    tmp_zip = OUT_ZIP + ".tmp"
    if os.path.exists(tmp_zip):
        os.remove(tmp_zip)

    with zipfile.ZipFile(tmp_zip, "w", compression=zipfile.ZIP_DEFLATED) as z:
        for dp, dns, fns in os.walk(MOD_DIR):
            dns[:] = sorted(d for d in dns if d not in EXCLUDE_DIRS)
            for fn in sorted(fns):
                if fn in EXCLUDE_FILES:
                    continue
                full = os.path.join(dp, fn)
                rel = os.path.relpath(full, MOD_DIR).replace("\\", "/")
                ctype = zipfile.ZIP_STORED if rel.endswith(".zip") else zipfile.ZIP_DEFLATED
                if rel in lf_arc_set:
                    with open(full, "rb") as f:
                        data = f.read().replace(b"\r\n", b"\n")
                    z.writestr(rel, data, compress_type=ctype)
                else:
                    z.write(full, rel, compress_type=ctype)

    os.replace(tmp_zip, OUT_ZIP)
    print("Built:", OUT_ZIP, os.path.getsize(OUT_ZIP))
    with zipfile.ZipFile(OUT_ZIP, "r") as z:
        bad = z.testzip()
        assert bad is None, f"Corrupt zip entry: {bad}"
        for info in z.infolist():
            print(f"  {info.filename:65s} {info.file_size:10d}")
        for chk in LF_FILES:
            arc = chk.replace("\\", "/")
            assert b"\r" not in z.read(arc), f"CR found in {arc}"
    print("Zip integrity & LF verification PASSED!")


if __name__ == "__main__":
    main()
