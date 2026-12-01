import os
import shutil
import zipfile

BASE = r'C:\Users\neo\.gemini\antigravity-cli\brain\16110043-0e05-432b-af4a-da2df3a3963d\scratch'
MOD_DIR = os.path.join(BASE, 'jio-fixes')
FW_23 = os.path.join(MOD_DIR, 'fw_patches', '23.1.11')
OUT_23 = os.path.join(BASE, 'out_23_1_11')
OUT_ZIP = os.path.join(BASE, 'jio-fixes-compatible.zip')

os.makedirs(FW_23, exist_ok=True)
for fn in ['services.jar', 'PackageInstaller.apk', 'DroidTvSettings.apk']:
    shutil.copy2(os.path.join(OUT_23, fn), os.path.join(FW_23, fn))

# Ensure LF line endings on all shell/prop/updater scripts
lf_files = [
    'customize.sh',
    'module.prop',
    'post-fs-data.sh',
    'service.sh',
    'system.prop',
    os.path.join('META-INF', 'com', 'google', 'android', 'update-binary'),
    os.path.join('META-INF', 'com', 'google', 'android', 'updater-script'),
]
for rel in lf_files:
    p = os.path.join(MOD_DIR, rel)
    raw = open(p, 'rb').read()
    fixed = raw.replace(b'\r\n', b'\n')
    if fixed != raw:
        print('Normalized CRLF -> LF:', rel)
        open(p, 'wb').write(fixed)

# Build Magisk module zip with forward slashes and proper compression
if os.path.exists(OUT_ZIP):
    os.remove(OUT_ZIP)

with zipfile.ZipFile(OUT_ZIP, 'w', compression=zipfile.ZIP_DEFLATED) as z:
    for dp, dns, fns in os.walk(MOD_DIR):
        dns.sort()
        fns.sort()
        for fn in fns:
            full = os.path.join(dp, fn)
            rel = os.path.relpath(full, MOD_DIR).replace('\\', '/')
            # Store pre-compressed archives/apks/jars or deflate? Magisk unzip handles both; standard zip deflates or stores.
            # Keep .apk/.jar/.zip stored for fast Magisk unzip, deflate scripts/configs
            if rel.endswith('.zip'):
                z.write(full, rel, compress_type=zipfile.ZIP_STORED)
            else:
                z.write(full, rel, compress_type=zipfile.ZIP_DEFLATED)

print("Built:", OUT_ZIP, os.path.getsize(OUT_ZIP))
with zipfile.ZipFile(OUT_ZIP, 'r') as z:
    bad = z.testzip()
    assert bad is None, f"Corrupt zip entry: {bad}"
    for info in z.infolist():
        print(f"  {info.filename:65s} {info.file_size:10d}")
    # Verify LF on customize.sh and module.prop inside zip
    for chk in ['customize.sh', 'module.prop', 'service.sh', 'post-fs-data.sh', 'META-INF/com/google/android/update-binary']:
        assert b'\r' not in z.read(chk), f"CR found in {chk}"
print("Zip integrity & LF verification PASSED!")
