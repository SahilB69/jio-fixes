import os
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
MOD_ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
SCRATCH = os.environ.get(
    "JIO_SCRATCH",
    r"C:\Users\neo\Downloads\brain\16110043-0e05-432b-af4a-da2df3a3963d\scratch",
)
PROJ = os.path.join(SCRATCH, "bt_audio_helper")
KW_SMALI = os.path.join(SCRATCH, "smali", "JioUniversalSetup_kw")
TMP_UNI = os.path.join(SCRATCH, "tmp_jio_uni")
JAVA = os.environ.get("JAVA_EXE", r"C:\Program Files\Java\jre1.8.0_513\bin\java.exe")
TOOLS = os.path.join(SCRATCH, "tools")
APKTOOL = os.path.join(TOOLS, "apktool.jar")
SIGNER = os.path.join(TOOLS, "uber-apk-signer.jar")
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


def replace_once(text: str, old: str, new: str, label: str) -> str:
    norm = text.replace("\r\n", "\n")
    assert old in norm, f"{label} pattern not found!"
    return norm.replace(old, new, 1)


def main() -> None:
    if os.path.exists(PROJ):
        shutil.rmtree(PROJ)
    os.makedirs(PROJ, exist_ok=True)

    shutil.copy2(os.path.join(HERE, "AndroidManifest.xml"), os.path.join(PROJ, "AndroidManifest.xml"))
    with open(os.path.join(PROJ, "apktool.yml"), "w", encoding="utf-8", newline="\n") as f:
        f.write(APKTOOL_YML)

    # Copy ir_db and libirlearn.so
    os.makedirs(os.path.join(PROJ, "assets"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "ir_db"), os.path.join(PROJ, "assets", "ir_db"))
    os.makedirs(os.path.join(PROJ, "lib", "armeabi-v7a"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "libirlearn.so"), os.path.join(PROJ, "lib", "armeabi-v7a", "libirlearn.so"))

    # Copy Kehwin SDK + Gson + IBluetoothInputDevice smali
    for sub in (r"com\kehwin\irsetupsdk", r"com\google\gson", r"android\bluetooth"):
        shutil.copytree(os.path.join(KW_SMALI, sub), os.path.join(PROJ, "smali", sub))

    # Provide minimal ActivityCompat stub required by Kehwin SDK
    compat_path = os.path.join(PROJ, "smali", "androidx", "core", "app", "ActivityCompat.smali")
    os.makedirs(os.path.dirname(compat_path), exist_ok=True)
    with open(compat_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(ACTIVITY_COMPAT_SMALI)

    # Patch KwGattManager.requestCoarseLocWpermission() so Service Context never ClassCastExceptions
    kw_gm_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwGattManager.smali")
    kw_gm = replace_once(
        open(kw_gm_path, encoding="utf-8").read(),
        "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    check-cast v2, Landroid/app/Activity;",
        "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    instance-of v3, v2, Landroid/app/Activity;\n\n    if-eqz v3, :cond_17\n\n    check-cast v2, Landroid/app/Activity;",
        "requestCoarseLocWpermission",
    )
    with open(kw_gm_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_gm)

    # Capture writeCharacteristic + BluetoothGatt in KwBluetoothGattCallback for fast 08 F5 mode switching
    kw_cb_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwBluetoothGattCallback.smali")
    kw_cb = replace_once(
        open(kw_cb_path, encoding="utf-8").read(),
        "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;",
        "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;\n\n    sput-object p4, Lcom/jiofix/btaudio/JioRemoteController;->lastGatt:Landroid/bluetooth/BluetoothGatt;\n\n    sput-object v4, Lcom/jiofix/btaudio/JioRemoteController;->lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;",
        "write characteristic",
    )
    with open(kw_cb_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_cb)

    # Enforce Kehwin SDK BLE device name whitelist so non-Jio remotes do not get extra GATT connections
    kw_util_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "utils", "KwBleUtil.smali")
    kw_util = replace_once(
        open(kw_util_path, encoding="utf-8").read(),
        "    const/4 v0, 0x0\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z",
        "    const/4 v0, 0x1\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z",
        "isLimitDeviceName",
    )
    with open(kw_util_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_util)

    # Copy tracked smali_classes2 sources from repo
    shutil.copytree(os.path.join(HERE, "smali_classes2"), os.path.join(PROJ, "smali_classes2"))

    # Build and sign APK
    unsigned_apk = os.path.join(SCRATCH, "JioBtAudioHelper_unsigned.apk")
    signed_dir = os.path.join(SCRATCH, "JioBtAudioHelper_signed")
    if os.path.exists(signed_dir):
        shutil.rmtree(signed_dir)
    subprocess.run([JAVA, "-jar", APKTOOL, "b", PROJ, "-p", FW_DIR, "-o", unsigned_apk], check=True)
    subprocess.run([JAVA, "-jar", SIGNER, "--apks", unsigned_apk, "--out", signed_dir], check=True)

    built = [os.path.join(signed_dir, fn) for fn in os.listdir(signed_dir) if fn.endswith(".apk")]
    assert len(built) == 1, f"Expected 1 signed APK, got {built}"
    os.makedirs(os.path.dirname(OUT_APK), exist_ok=True)
    shutil.copy2(built[0], OUT_APK)
    print("BUILT & STAGED APK:", OUT_APK, os.path.getsize(OUT_APK))


if __name__ == "__main__":
    main()
