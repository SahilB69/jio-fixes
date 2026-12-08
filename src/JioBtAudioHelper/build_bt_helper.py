import argparse
import glob
import os
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
MOD_ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
SCRATCH = os.environ.get(
    "JIO_SCRATCH",
    os.path.join(HERE, ".build"),
)
PROJ = os.path.join(SCRATCH, "bt_audio_helper")
KW_SMALI = os.path.join(SCRATCH, "smali", "JioUniversalSetup_kw")
TMP_UNI = os.path.join(SCRATCH, "tmp_jio_uni")
JAVA = os.environ.get("JAVA_EXE", r"C:\Program Files\Java\jre1.8.0_513\bin\java.exe")
FW_DIR = os.path.join(SCRATCH, "apktool_fw")
OUT_APK = os.path.join(MOD_ROOT, "system", "app", "JioBtAudioHelper", "JioBtAudioHelper.apk")

APKTOOL_YML = """!!brut.androlib.meta.MetaInfo
apkFileName: JioBtAudioHelper.apk
compressionType: false
doNotCompress:
- assets/ir_db
- lib/armeabi-v7a/libirlearn.so
- resources.arsc
isFrameworkApk: false
packageInfo:
  forcedPackageId: '127'
  renameManifestPackage: null
sdkInfo:
  minSdkVersion: '28'
  targetSdkVersion: '29'
sharedLibrary: false
sparseResources: false
unknownFiles: {}
usesFramework:
  ids:
  - 1
  tag: null
version: 2.9.3
versionInfo:
  versionCode: '1'
  versionName: '1.0'
"""

ACTIVITY_COMPAT_SMALI = """.class public Landroidx/core/app/ActivityCompat;
.super Ljava/lang/Object;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static checkSelfPermission(Landroid/content/Context;Ljava/lang/String;)I
    .registers 3
    if-nez p0, :cond_5
    const/4 v0, -0x1
    return v0
    :cond_5
    invoke-virtual {p0, p1}, Landroid/content/Context;->checkSelfPermission(Ljava/lang/String;)I
    move-result v0
    return v0
.end method

.method public static requestPermissions(Landroid/app/Activity;[Ljava/lang/String;I)V
    .registers 3
    return-void
.end method
"""


def find_tool(explicit: str, env_var: str, filename: str) -> str:
    candidates = []
    if explicit:
        candidates.append(explicit)
    if os.environ.get(env_var):
        candidates.append(os.environ[env_var])
    candidates.extend([
        os.path.join(SCRATCH, "tools", filename),
        os.path.join(MOD_ROOT, "tools", filename),
        os.path.join(HERE, "tools", filename),
    ])
    candidates.extend(
        glob.glob(
            os.path.join(
                os.path.expanduser("~"),
                ".gemini",
                "antigravity-cli",
                "brain",
                "*",
                "scratch",
                "tools",
                filename,
            )
        )
    )
    for c in candidates:
        if c and os.path.isfile(c):
            return c
    raise FileNotFoundError(
        f"Could not locate {filename}; pass --{filename.split('.')[0].split('-')[0]} or set {env_var}"
    )


def ensure_patched(path: str, old: str, new: str, label: str, already_marker: str = "") -> None:
    with open(path, encoding="utf-8") as f:
        norm = f.read().replace("\r\n", "\n")
    if new in norm or (already_marker and already_marker in norm):
        return
    assert old in norm, f"{label} pattern not found in {path}!"
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(norm.replace(old, new, 1))


def apply_kehwin_patches() -> None:
    # Guard KwGattManager.requestCoarseLocWpermission() so Service Context never ClassCastExceptions
    ensure_patched(
        os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwGattManager.smali"),
        "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    check-cast v2, Landroid/app/Activity;",
        "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    instance-of v3, v2, Landroid/app/Activity;\n\n    if-eqz v3, :cond_17\n\n    check-cast v2, Landroid/app/Activity;",
        "requestCoarseLocWpermission",
        already_marker="instance-of v3, v2, Landroid/app/Activity;",
    )

    # Capture writeCharacteristic + BluetoothGatt in KwBluetoothGattCallback for fast 08 F5 mode switching
    ensure_patched(
        os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwBluetoothGattCallback.smali"),
        "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;",
        "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;\n\n    sput-object p4, Lcom/jiofix/btaudio/JioRemoteController;->lastGatt:Landroid/bluetooth/BluetoothGatt;\n\n    sput-object v4, Lcom/jiofix/btaudio/JioRemoteController;->lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;",
        "write characteristic",
    )

    # Enforce Kehwin SDK BLE device name whitelist so non-Jio remotes do not get extra GATT connections
    ensure_patched(
        os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "utils", "KwBleUtil.smali"),
        "    const/4 v0, 0x0\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z",
        "    const/4 v0, 0x1\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z",
        "isLimitDeviceName",
    )


def prepare_from_scratch() -> None:
    if os.path.exists(PROJ):
        shutil.rmtree(PROJ)
    os.makedirs(PROJ, exist_ok=True)

    shutil.copy2(os.path.join(HERE, "AndroidManifest.xml"), os.path.join(PROJ, "AndroidManifest.xml"))
    with open(os.path.join(PROJ, "apktool.yml"), "w", encoding="utf-8", newline="\n") as f:
        f.write(APKTOOL_YML)

    os.makedirs(os.path.join(PROJ, "assets"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "ir_db"), os.path.join(PROJ, "assets", "ir_db"))
    os.makedirs(os.path.join(PROJ, "lib", "armeabi-v7a"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "libirlearn.so"), os.path.join(PROJ, "lib", "armeabi-v7a", "libirlearn.so"))

    for sub in (r"com\kehwin\irsetupsdk", r"com\google\gson", r"android\bluetooth"):
        shutil.copytree(os.path.join(KW_SMALI, sub), os.path.join(PROJ, "smali", sub))

    compat_path = os.path.join(PROJ, "smali", "androidx", "core", "app", "ActivityCompat.smali")
    os.makedirs(os.path.dirname(compat_path), exist_ok=True)
    with open(compat_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(ACTIVITY_COMPAT_SMALI)


def prepare_from_staged_apk(java: str, apktool: str) -> None:
    if os.path.exists(PROJ):
        shutil.rmtree(PROJ)
    cmd = [java, "-jar", apktool, "d", "-f", OUT_APK, "-o", PROJ]
    if os.path.isdir(FW_DIR):
        cmd.extend(["-p", FW_DIR])
    subprocess.run(cmd, check=True)
    shutil.copy2(os.path.join(HERE, "AndroidManifest.xml"), os.path.join(PROJ, "AndroidManifest.xml"))


def main() -> None:
    parser = argparse.ArgumentParser(description="Build and sign JioBtAudioHelper.apk")
    parser.add_argument("--apktool", default="", help="Path to apktool.jar")
    parser.add_argument("--signer", default="", help="Path to uber-apk-signer.jar")
    parser.add_argument("--java", default=JAVA, help="Path to java binary")
    args = parser.parse_args()

    apktool = find_tool(args.apktool, "APKTOOL_JAR", "apktool.jar")
    signer = find_tool(args.signer, "UBER_APK_SIGNER_JAR", "uber-apk-signer.jar")
    java = args.java if os.path.isfile(args.java) else "java"

    if os.path.isdir(KW_SMALI) and os.path.isdir(TMP_UNI):
        prepare_from_scratch()
    else:
        assert os.path.isfile(OUT_APK), f"Missing staged APK at {OUT_APK}"
        prepare_from_staged_apk(java, apktool)

    apply_kehwin_patches()

    smali2_dst = os.path.join(PROJ, "smali_classes2")
    if os.path.exists(smali2_dst):
        shutil.rmtree(smali2_dst)
    shutil.copytree(os.path.join(HERE, "smali_classes2"), smali2_dst)

    os.makedirs(SCRATCH, exist_ok=True)
    unsigned_apk = os.path.join(SCRATCH, "JioBtAudioHelper_unsigned.apk")
    signed_dir = os.path.join(SCRATCH, "JioBtAudioHelper_signed")
    if os.path.exists(unsigned_apk):
        os.remove(unsigned_apk)
    if os.path.exists(signed_dir):
        shutil.rmtree(signed_dir)

    build_cmd = [java, "-jar", apktool, "b", PROJ, "-o", unsigned_apk]
    if os.path.isdir(FW_DIR):
        build_cmd[4:4] = ["-p", FW_DIR]
    subprocess.run(build_cmd, check=True)
    subprocess.run([java, "-jar", signer, "--apks", unsigned_apk, "--out", signed_dir], check=True)

    built = [os.path.join(signed_dir, fn) for fn in os.listdir(signed_dir) if fn.endswith(".apk")]
    assert len(built) == 1, f"Expected 1 signed APK, got {built}"
    os.makedirs(os.path.dirname(OUT_APK), exist_ok=True)
    shutil.copy2(built[0], OUT_APK)
    print("BUILT & STAGED APK:", OUT_APK, os.path.getsize(OUT_APK))


if __name__ == "__main__":
    main()
