import os
import shutil
import subprocess
import sys

SCRATCH = r"C:\Users\neo\.gemini\antigravity-cli\brain\16110043-0e05-432b-af4a-da2df3a3963d\scratch"
PROJ = os.path.join(SCRATCH, "bt_audio_helper")
KW_SMALI = os.path.join(SCRATCH, "smali", "JioUniversalSetup_kw")
TMP_UNI = os.path.join(SCRATCH, "tmp_jio_uni")
JAVA = r"C:\Program Files\Java\jre1.8.0_513\bin\java.exe"
TOOLS = os.path.join(SCRATCH, "tools")
APKTOOL = os.path.join(TOOLS, "apktool.jar")
SIGNER = os.path.join(TOOLS, "uber-apk-signer.jar")
FW_DIR = os.path.join(SCRATCH, "apktool_fw")

ANDROID_MANIFEST = """<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.jiofix.btaudio"
    android:versionCode="1"
    android:versionName="1.0"
    platformBuildVersionCode="30"
    platformBuildVersionName="11">

    <uses-sdk android:minSdkVersion="28" android:targetSdkVersion="29" />

    <uses-permission android:name="android.permission.BLUETOOTH" />
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />

    <application
        android:label="Jio BT Audio Helper"
        android:allowBackup="false"
        android:extractNativeLibs="true"
        android:persistent="false">

        <receiver
            android:name="com.jiofix.btaudio.BootReceiver"
            android:enabled="true"
            android:exported="true"
            android:directBootAware="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.LOCKED_BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.bluetooth.adapter.action.STATE_CHANGED" />
                <action android:name="com.jiofix.btaudio.ACTION_START" />
            </intent-filter>
        </receiver>

        <service
            android:name="com.jiofix.btaudio.BtAudioService"
            android:enabled="true"
            android:exported="true" />
    </application>
</manifest>
"""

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

SMALI_FILES = {}

SMALI_FILES["smali/androidx/core/app/ActivityCompat.smali"] = r""".class public Landroidx/core/app/ActivityCompat;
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

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BootReceiver.smali"] = r""".class public Lcom/jiofix/btaudio/BootReceiver;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 6
    if-eqz p1, :cond_25
    if-nez p2, :cond_5
    goto :cond_25

    :cond_5
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    const-string v1, "android.bluetooth.adapter.action.STATE_CHANGED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_22

    const-string v1, "android.bluetooth.adapter.extra.STATE"
    const/4 v2, -0x1
    invoke-virtual {p2, v1, v2}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v1
    const/16 v2, 0xc
    if-eq v1, v2, :cond_22
    return-void

    :cond_22
    invoke-static {p1}, Lcom/jiofix/btaudio/BtAudioService;->start(Landroid/content/Context;)V

    :cond_25
    :goto_25
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtBannerOverlay$1.smali"] = r""".class Lcom/jiofix/btaudio/BtBannerOverlay$1;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtBannerOverlay;

.method constructor <init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtBannerOverlay$1;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay$1;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtBannerOverlay;->hideAnimated()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtBannerOverlay$2.smali"] = r""".class Lcom/jiofix/btaudio/BtBannerOverlay$2;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtBannerOverlay;

.method constructor <init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtBannerOverlay$2;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay$2;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtBannerOverlay;->dismissImmediate()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtBannerOverlay.smali"] = r""".class public Lcom/jiofix/btaudio/BtBannerOverlay;
.super Ljava/lang/Object;

.field private static final TAG:Ljava/lang/String; = "BtBannerOverlay"

.field private final context:Landroid/content/Context;

.field private currentView:Landroid/view/View;

.field private final handler:Landroid/os/Handler;

.field private final hideRunnable:Ljava/lang/Runnable;

.field private final removeRunnable:Ljava/lang/Runnable;

.field private final wm:Landroid/view/WindowManager;

.method public constructor <init>(Landroid/content/Context;Landroid/os/Handler;)V
    .registers 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    iput-object p2, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    const-string v0, "window"
    invoke-virtual {p1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/view/WindowManager;
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    new-instance v0, Lcom/jiofix/btaudio/BtBannerOverlay$1;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/BtBannerOverlay$1;-><init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/BtBannerOverlay$2;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/BtBannerOverlay$2;-><init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    return-void
.end method

.method private static createHeadphoneBitmap(IZ)Landroid/graphics/Bitmap;
    .registers 16
    sget-object v0, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;
    invoke-static {p0, p0, v0}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v0

    new-instance v1, Landroid/graphics/Canvas;
    invoke-direct {v1, v0}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    new-instance v2, Landroid/graphics/Paint;
    const/4 v3, 0x1
    invoke-direct {v2, v3}, Landroid/graphics/Paint;-><init>(I)V

    int-to-float v4, p0
    const/high16 v5, 0x40000000    # 2.0f
    div-float v6, v4, v5

    # Outer badge circle
    if-eqz p1, :cond_1c
    const v7, -0xe09015    # 0xFF1F6FEB (Fire TV sapphire accent)
    goto :goto_1f
    :cond_1c
    const v7, -0xb8b0a7    # 0xFF474F59 (muted slate)
    :goto_1f
    sget-object v8, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v8}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3f733333    # 0.95f
    mul-float v7, v7, v6
    invoke-virtual {v1, v6, v6, v7, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    # Subtle status ring when connected
    if-eqz p1, :cond_41
    sget-object v7, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    const v7, -0x669f5a06    # 0x9960A5FA
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3d23d70a    # 0.04f
    mul-float v7, v7, v4
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeWidth(F)V
    const v7, 0x3f6e147b    # 0.93f
    mul-float v7, v7, v6
    invoke-virtual {v1, v6, v6, v7, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    :cond_41
    # Headphone headband arc
    const/4 v7, -0x1    # 0xFFFFFFFF white
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    sget-object v7, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    sget-object v7, Landroid/graphics/Paint$Cap;->ROUND:Landroid/graphics/Paint$Cap;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeCap(Landroid/graphics/Paint$Cap;)V
    const v7, 0x3da3d70a    # 0.08f
    mul-float v7, v7, v4
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    new-instance v8, Landroid/graphics/RectF;
    const v7, 0x3e8f5c29    # 0.28f
    mul-float v9, v4, v7
    const v7, 0x3e75c28f    # 0.24f
    mul-float v10, v4, v7
    const v7, 0x3f3851ec    # 0.72f
    mul-float v11, v4, v7
    const v7, 0x3f2e147b    # 0.68f
    mul-float v12, v4, v7
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    const/high16 v9, 0x43340000    # 180.0f
    const/high16 v10, 0x43340000    # 180.0f
    const/4 v11, 0x0
    move-object v7, v1
    move-object v12, v2
    invoke-virtual/range {v7 .. v12}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    # Left and right earcups (filled rounded rects)
    sget-object v7, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    const v7, 0x3d8f5c29    # 0.07f
    mul-float v7, v7, v4

    new-instance v8, Landroid/graphics/RectF;
    const v9, 0x3e6147ae    # 0.22f
    mul-float v9, v9, v4
    const v10, 0x3ee66666    # 0.45f
    mul-float v10, v10, v4
    const v11, 0x3eb851ec    # 0.36f
    mul-float v11, v11, v4
    const v12, 0x3f3d70a4    # 0.74f
    mul-float v12, v12, v4
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    invoke-virtual {v1, v8, v7, v7, v2}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    new-instance v8, Landroid/graphics/RectF;
    const v9, 0x3f23d70a    # 0.64f
    mul-float v9, v9, v4
    const v11, 0x3f47ae14    # 0.78f
    mul-float v11, v11, v4
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    invoke-virtual {v1, v8, v7, v7, v2}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    # Connected green dot indicator bottom-right
    if-eqz p1, :cond_ce
    const v7, -0xcb2c67    # 0xFF34D399
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3f4ccccd    # 0.80f
    mul-float v8, v4, v7
    const v7, 0x3de147ae    # 0.11f
    mul-float v9, v4, v7
    invoke-virtual {v1, v8, v8, v9, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    :cond_ce
    return-object v0
.end method

.method private dp(I)I
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;
    move-result-object v0
    iget v0, v0, Landroid/util/DisplayMetrics;->density:F
    int-to-float v1, p1
    mul-float v0, v0, v1
    invoke-static {v0}, Ljava/lang/Math;->round(F)I
    move-result v0
    return v0
.end method

.method public dismissImmediate()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-eqz v0, :cond_1a

    const/4 v1, 0x0
    iput-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    if-eqz v1, :cond_1a

    :try_start_14
    invoke-interface {v1, v0}, Landroid/view/WindowManager;->removeViewImmediate(Landroid/view/View;)V
    :try_end_17
    .catch Ljava/lang/Throwable; {:try_start_14 .. :try_end_17} :catch_18

    goto :goto_1a

    :catch_18
    move-exception v0

    :cond_1a
    :goto_1a
    return-void
.end method

.method public hideAnimated()V
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-nez v0, :cond_5
    return-void

    :cond_5
    invoke-virtual {v0}, Landroid/view/View;->animate()Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const/16 v1, 0x8
    invoke-direct {p0, v1}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v1
    neg-int v1, v1
    int-to-float v1, v1
    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const-wide/16 v1, 0xfa
    invoke-virtual {v0, v1, v2}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    invoke-virtual {v0}, Landroid/view/ViewPropertyAnimator;->start()V

    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    const-wide/16 v2, 0x10e
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void
.end method

.method public show(Ljava/lang/String;ZI)V
    .registers 13
    invoke-virtual {p0}, Lcom/jiofix/btaudio/BtBannerOverlay;->dismissImmediate()V

    if-eqz p1, :cond_c
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_e
    :cond_c
    const-string p1, "Bluetooth Headphones"

    :cond_e
    if-eqz p2, :cond_2b
    if-ltz p3, :cond_27
    const/16 v0, 0x64
    if-gt p3, v0, :cond_27
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "Headphones connected  \u2022  Battery "
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, "%"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    goto :goto_2d

    :cond_27
    const-string v0, "Headphones connected"
    goto :goto_2d

    :cond_2b
    const-string v0, "Headphones disconnected"

    :goto_2d
    # v0 = subtitle string
    new-instance v1, Landroid/widget/LinearLayout;
    iget-object v2, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v1, v2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V
    const/16 v3, 0x10
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setGravity(I)V
    const/16 v4, 0x10
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    const/16 v5, 0xc
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    const/16 v6, 0x14
    invoke-direct {p0, v6}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v6
    invoke-virtual {v1, v4, v5, v6, v5}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    # Rounded background card
    new-instance v4, Landroid/graphics/drawable/GradientDrawable;
    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V
    const/16 v5, 0xe
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    int-to-float v5, v5
    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
    const v5, -0x11ebe6dd    # 0xEE141923
    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
    const/4 v5, 0x1
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v6
    const v7, 0x3dffffff
    invoke-virtual {v4, v6, v7}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V
    const/16 v4, 0xa
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    int-to-float v4, v4
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setElevation(F)V

    # Icon ImageView
    const/16 v4, 0x28
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    new-instance v6, Landroid/widget/ImageView;
    iget-object v7, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v6, v7}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V
    invoke-static {v4, p2}, Lcom/jiofix/btaudio/BtBannerOverlay;->createHeadphoneBitmap(IZ)Landroid/graphics/Bitmap;
    move-result-object v7
    invoke-virtual {v6, v7}, Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V
    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;
    invoke-direct {v7, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V
    const/16 v4, 0xe
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    iput v4, v7, Landroid/widget/LinearLayout$LayoutParams;->rightMargin:I
    invoke-virtual {v1, v6, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    # Text column
    new-instance v4, Landroid/widget/LinearLayout;
    iget-object v6, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v4, v6}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->setOrientation(I)V
    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;
    const/4 v7, -0x2
    invoke-direct {v6, v7, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    # Title TextView
    new-instance v7, Landroid/widget/TextView;
    iget-object v8, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v7, v8}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    invoke-virtual {v7, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v8, 0x41700000    # 15.0f
    invoke-virtual {v7, v8}, Landroid/widget/TextView;->setTextSize(F)V
    const v8, -0x60505    # 0xFFF9FAFB
    invoke-virtual {v7, v8}, Landroid/widget/TextView;->setTextColor(I)V
    const/4 v8, 0x0
    invoke-virtual {v7, v8, v5}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;I)V
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setSingleLine(Z)V
    sget-object v5, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V
    const/16 v5, 0x122
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setMaxWidth(I)V
    invoke-virtual {v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    # Subtitle TextView
    new-instance v5, Landroid/widget/TextView;
    iget-object v7, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v5, v7}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    invoke-virtual {v5, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v7, 0x41500000    # 13.0f
    invoke-virtual {v5, v7}, Landroid/widget/TextView;->setTextSize(F)V
    if-eqz p2, :cond_e8
    const v7, -0x6c3a03    # 0xFF93C5FD
    goto :goto_eb
    :cond_e8
    const v7, -0x635c51    # 0xFF9CA3AF
    :goto_eb
    invoke-virtual {v5, v7}, Landroid/widget/TextView;->setTextColor(I)V
    const/4 v7, 0x2
    invoke-direct {p0, v7}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v7
    invoke-virtual {v5, v2, v7, v2, v2}, Landroid/widget/TextView;->setPadding(IIII)V
    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual {v1, v4, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    # WindowManager.LayoutParams
    new-instance v2, Landroid/view/WindowManager$LayoutParams;
    const/4 v4, -0x2
    const/16 v5, 0x7f6    # TYPE_APPLICATION_OVERLAY (2038)
    const/16 v6, 0x118    # FLAG_NOT_FOCUSABLE | FLAG_NOT_TOUCHABLE | FLAG_LAYOUT_IN_SCREEN
    const/4 v7, -0x3       # PixelFormat.TRANSLUCENT
    invoke-direct/range {v2 .. v7}, Landroid/view/WindowManager$LayoutParams;-><init>(IIII)V
    const/4 v4, -0x2
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->width:I
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->height:I
    iput v5, v2, Landroid/view/WindowManager$LayoutParams;->type:I
    iput v6, v2, Landroid/view/WindowManager$LayoutParams;->flags:I
    iput v7, v2, Landroid/view/WindowManager$LayoutParams;->format:I
    const/16 v4, 0x35
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->gravity:I
    const/16 v4, 0x18
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->x:I
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->y:I

    const/4 v4, 0x0
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setAlpha(F)V
    const/16 v4, 0xc
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    neg-int v4, v4
    int-to-float v4, v4
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setTranslationY(F)V

    iget-object v4, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    if-eqz v4, :cond_15a

    :try_start_126
    invoke-interface {v4, v1, v2}, Landroid/view/WindowManager;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;

    invoke-virtual {v1}, Landroid/widget/LinearLayout;->animate()Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const/high16 v5, 0x3f800000    # 1.0f
    invoke-virtual {v4, v5}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const/4 v5, 0x0
    invoke-virtual {v4, v5}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const-wide/16 v5, 0xdc
    invoke-virtual {v4, v5, v6}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    invoke-virtual {v4}, Landroid/view/ViewPropertyAnimator;->start()V

    iget-object v4, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v5, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    const-wide/16 v6, 0xfa0
    invoke-virtual {v4, v5, v6, v7}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_149
    .catch Ljava/lang/Throwable; {:try_start_126 .. :try_end_149} :catch_14a

    goto :goto_15a

    :catch_14a
    move-exception v4
    const-string v5, "BtBannerOverlay"
    const-string v6, "addView failed"
    invoke-static {v5, v6, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :cond_15a
    :goto_15a
    return-void
.end method
"""

# Note: verify WindowManager.LayoutParams constructor in BtBannerOverlay!
# Wait: WindowManager.LayoutParams doesn't have (int unused, int w, int h, int type, int flags, int format) constructor!
# The standard constructor is <init>(IIIII)V -> (w, h, _type, _flags, _format) = p1=v2(w), p2=v3(h), p3=v4(type), p4=v5(flags), p5=v6(format) PLUS p0=instance -> 6 args -> v1..v6!
# Wait in the snippet above I accidentally passed v2 as `this` AND passed v3=0x10! THANK GOODNESS WE REVIEWED THAT!
# Also color constants: `0xEE141923` in signed 32-bit hex is `0xEE141923 - 0x100000000 = -0x11ebe6dd`, let's verify all signed colors with Python!

SMALI_FILES["smali_classes2/com/jiofix/btaudio/EdidTvLookup$TvTarget.smali"] = r""".class public Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
.super Ljava/lang/Object;

.field public final protocols:Lcom/kehwin/irsetupsdk/bean/Protocols;

.field public final vendor:Lcom/kehwin/irsetupsdk/bean/Vendor;

.method public constructor <init>(Lcom/kehwin/irsetupsdk/bean/Vendor;Lcom/kehwin/irsetupsdk/bean/Protocols;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;->vendor:Lcom/kehwin/irsetupsdk/bean/Vendor;
    iput-object p2, p0, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;->protocols:Lcom/kehwin/irsetupsdk/bean/Protocols;
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/EdidTvLookup.smali"] = r""".class public Lcom/jiofix/btaudio/EdidTvLookup;
.super Ljava/lang/Object;

.field private static final EDID_PATH:Ljava/lang/String; = "/sys/class/amhdmitx/amhdmitx0/edid"

.field private static final TAG:Ljava/lang/String; = "EdidTvLookup"

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static cloneVendorForMode(Lcom/kehwin/irsetupsdk/bean/Vendor;Z)Lcom/kehwin/irsetupsdk/bean/Vendor;
    .registers 4
    new-instance v0, Lcom/kehwin/irsetupsdk/bean/Vendor;
    invoke-direct {v0}, Lcom/kehwin/irsetupsdk/bean/Vendor;-><init>()V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getId()I
    move-result v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setId(I)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getBrand()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setBrand(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getPnd()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setPnd(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getEquipment_type()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setEquipment_type(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getEquipment_model()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setEquipment_model(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getProtocol()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setProtocol(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getCustomer_code()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setCustomer_code(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getCarrier_frequency()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setCarrier_frequency(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getSignal()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setSignal(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getTv()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setTv(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getSource()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setSource(Ljava/lang/String;)V

    if-eqz p1, :cond_5a

    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_inc(Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_dec(Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setMute(Ljava/lang/String;)V
    goto :goto_75

    :cond_5a
    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getVol_inc()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_inc(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getVol_dec()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_dec(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getMute()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setMute(Ljava/lang/String;)V

    :goto_75
    return-object v0
.end method

.method private static isEmptyMap(Ljava/util/LinkedHashMap;)Z
    .registers 2
    if-eqz p0, :cond_a
    invoke-virtual {p0}, Ljava/util/LinkedHashMap;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_8
    goto :goto_a
    :cond_8
    const/4 v0, 0x0
    return v0
    :cond_a
    :goto_a
    const/4 v0, 0x1
    return v0
.end method

.method private static lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    .registers 4
    if-eqz p1, :cond_22
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_e
    goto :goto_22

    :cond_e
    invoke-virtual {p0, p1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByBrandAccurate(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v0
    invoke-static {v0}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v1
    if-nez v1, :cond_19
    return-object v0

    :cond_19
    invoke-virtual {p0, p1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByBrand(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v0
    return-object v0

    :cond_22
    :goto_22
    const/4 v0, 0x0
    return-object v0
.end method

.method private static readEdidFields()Ljava/util/Map;
    .registers 7
    new-instance v0, Ljava/util/HashMap;
    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const/4 v1, 0x0
    :try_start_6
    new-instance v2, Ljava/io/BufferedReader;
    new-instance v3, Ljava/io/FileReader;
    const-string v4, "/sys/class/amhdmitx/amhdmitx0/edid"
    invoke-direct {v3, v4}, Ljava/io/FileReader;-><init>(Ljava/lang/String;)V
    invoke-direct {v2, v3}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_12
    .catch Ljava/lang/Throwable; {:try_start_6 .. :try_end_12} :catch_4b

    move-object v1, v2

    :goto_13
    :try_start_13
    invoke-virtual {v1}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;
    move-result-object v2
    if-eqz v2, :cond_41

    const/16 v3, 0x3a
    invoke-virtual {v2, v3}, Ljava/lang/String;->indexOf(I)I
    move-result v3
    if-lez v3, :cond_goto_next

    const/4 v4, 0x0
    invoke-virtual {v2, v4, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v4

    add-int/lit8 v3, v3, 0x1
    invoke-virtual {v2, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v5

    invoke-interface {v0, v4, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_goto_next
    goto :goto_13

    :cond_41
    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V
    :try_end_44
    .catch Ljava/lang/Throwable; {:try_start_13 .. :try_end_44} :catch_45

    goto :goto_55

    :catch_45
    move-exception v2
    :try_start_46
    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V
    :try_end_49
    .catch Ljava/lang/Throwable; {:try_start_46 .. :try_end_49} :catch_4a

    :catch_4a
    goto :goto_55

    :catch_4b
    move-exception v2
    const-string v3, "EdidTvLookup"
    const-string v4, "Failed reading EDID"
    invoke-static {v3, v4, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_55
    return-object v0
.end method

.method public static resolveTvTarget(Landroid/content/Context;Lcom/kehwin/irsetupsdk/manager/KwManager;)Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
    .registers 11
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v0

    const-string v1, "jiofix_tv_brand"
    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1

    const-string v2, "jiofix_tv_pnd"
    invoke-static {v0, v2}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2

    const-string v3, "jiofix_tv_index"
    const/4 v4, 0x0
    invoke-static {v0, v3, v4}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I
    move-result v3

    invoke-static {}, Lcom/jiofix/btaudio/EdidTvLookup;->readEdidFields()Ljava/util/Map;
    move-result-object v5

    const/4 v6, 0x0
    if-eqz v1, :cond_23

    invoke-static {p1, v1}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_23
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_35

    if-eqz v2, :cond_35
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z
    move-result v7
    if-nez v7, :cond_35
    invoke-virtual {p1, v2}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByPnd(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_35
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_49

    const-string v7, "Rx Product Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_49
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_6d

    const-string v7, "Rx Monitor Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    if-eqz v7, :cond_6d
    const-string v8, "\\s+"
    invoke-virtual {v7, v8}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;
    move-result-object v7
    array-length v8, v7
    if-lez v8, :cond_6d
    aget-object v7, v7, v4
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_6d
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_87

    const-string v7, "Rx Manufacturer Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    if-eqz v7, :cond_87
    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z
    move-result v8
    if-nez v8, :cond_87
    invoke-virtual {p1, v7}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByPnd(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_87
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_95

    const-string v7, "LG"
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_95
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_9d

    const/4 v7, 0x0
    return-object v7

    :cond_9d
    invoke-virtual {v6}, Ljava/util/LinkedHashMap;->entrySet()Ljava/util/Set;
    move-result-object v7
    invoke-interface {v7}, Ljava/util/Set;->iterator()Ljava/util/Iterator;
    move-result-object v7

    const/4 v8, 0x0
    const/4 v0, 0x0
    :goto_a6
    invoke-interface {v7}, Ljava/util/Iterator;->hasNext()Z
    move-result v1
    if-eqz v1, :cond_c2

    invoke-interface {v7}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Ljava/util/Map$Entry;
    if-nez v0, :cond_b5
    move-object v0, v1
    :cond_b5
    if-ne v8, v3, :cond_ba
    move-object v0, v1
    goto :goto_c2
    :cond_ba
    add-int/lit8 v8, v8, 0x1
    goto :goto_a6

    :cond_c2
    :goto_c2
    if-nez v0, :cond_c6
    const/4 v1, 0x0
    return-object v1

    :cond_c6
    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Lcom/kehwin/irsetupsdk/bean/Vendor;
    invoke-interface {v0}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Lcom/kehwin/irsetupsdk/bean/Protocols;

    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    const-string v5, "Resolved TV brand="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getBrand()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v5, " id="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getId()I
    move-result v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v5, " proto="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getProtocol()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    const-string v5, "EdidTvLookup"
    invoke-static {v5, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    new-instance v4, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
    invoke-direct {v4, v1, v2}, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;-><init>(Lcom/kehwin/irsetupsdk/bean/Vendor;Lcom/kehwin/irsetupsdk/bean/Protocols;)V
    return-object v4
.end method
"""

# Fix BtBannerOverlay WindowManager$LayoutParams init & colors before writing!
bt_overlay = SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtBannerOverlay.smali"]
old_lp = r"""    # WindowManager.LayoutParams
    new-instance v2, Landroid/view/WindowManager$LayoutParams;
    const/4 v4, -0x2
    const/16 v5, 0x7f6    # TYPE_APPLICATION_OVERLAY (2038)
    const/16 v6, 0x118    # FLAG_NOT_FOCUSABLE | FLAG_NOT_TOUCHABLE | FLAG_LAYOUT_IN_SCREEN
    const/4 v7, -0x3       # PixelFormat.TRANSLUCENT
    invoke-direct/range {v2 .. v7}, Landroid/view/WindowManager$LayoutParams;-><init>(IIII)V"""
new_lp = r"""    # WindowManager.LayoutParams(w, h, type, flags, format)
    new-instance v2, Landroid/view/WindowManager$LayoutParams;
    const/4 v3, -0x2
    const/4 v4, -0x2
    const/16 v5, 0x7f6    # TYPE_APPLICATION_OVERLAY (2038)
    const/16 v6, 0x118    # FLAG_NOT_FOCUSABLE | FLAG_NOT_TOUCHABLE | FLAG_LAYOUT_IN_SCREEN
    const/4 v7, -0x3       # PixelFormat.TRANSLUCENT
    invoke-direct/range {v2 .. v7}, Landroid/view/WindowManager$LayoutParams;-><init>(IIIII)V"""
assert old_lp in bt_overlay
bt_overlay = bt_overlay.replace(old_lp, new_lp)
# Also remove `invoke-direct/range {v2 .. v7}` already fixed: notice we had `<init>(IIII)V` instead of `(IIIII)V`!
SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtBannerOverlay.smali"] = bt_overlay

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController$ApplyRunnable.smali"] = r""".class Lcom/jiofix/btaudio/JioRemoteController$ApplyRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$ApplyRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$ApplyRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->maybeApply()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController$TimeoutRunnable.smali"] = r""".class Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->onTransferTimeout()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController$SaveRunnable.smali"] = r""".class Lcom/jiofix/btaudio/JioRemoteController$SaveRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$SaveRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$SaveRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->handleBigDataComplete()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController$EnableRunnable.smali"] = r""".class Lcom/jiofix/btaudio/JioRemoteController$EnableRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$EnableRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$EnableRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->handleSaveIrSuccess()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController$DoneRunnable.smali"] = r""".class Lcom/jiofix/btaudio/JioRemoteController$DoneRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$DoneRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$DoneRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->handleEnableKeySuccess()V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/JioRemoteController.smali"] = r""".class public Lcom/jiofix/btaudio/JioRemoteController;
.super Ljava/lang/Object;
.implements Lcom/kehwin/irsetupsdk/gatt/listener/OnDbInitSuccessListener;
.implements Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceGattConnectStatusListener;
.implements Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceEventListener;

.field private static final TAG:Ljava/lang/String; = "JioRemoteController"

.field private appliedMode:I

.field private final applyRunnable:Ljava/lang/Runnable;

.field private final context:Landroid/content/Context;

.field public static lastGatt:Landroid/bluetooth/BluetoothGatt;

.field public static lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;

.field private dbReady:Z

.field private desiredBtMode:Z

.field private final doneRunnable:Ljava/lang/Runnable;

.field private final enableRunnable:Ljava/lang/Runnable;

.field private gattReady:Z

.field private final handler:Landroid/os/Handler;

.field private hasDesiredMode:Z

.field private inFlight:Z

.field private inFlightMode:I

.field private kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;

.field private lastIrState:I

.field private lastModel:I

.field private retryCount:I

.field private rawDebug:Z

.field private final saveRunnable:Ljava/lang/Runnable;

.field private final timeoutRunnable:Ljava/lang/Runnable;

.method public constructor <init>(Landroid/content/Context;Landroid/os/Handler;)V
    .registers 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController;->context:Landroid/content/Context;
    iput-object p2, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlightMode:I
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastIrState:I
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastModel:I
    new-instance v0, Lcom/jiofix/btaudio/JioRemoteController$ApplyRunnable;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/JioRemoteController$ApplyRunnable;-><init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;-><init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/JioRemoteController$SaveRunnable;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/JioRemoteController$SaveRunnable;-><init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->saveRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/JioRemoteController$EnableRunnable;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/JioRemoteController$EnableRunnable;-><init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->enableRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/JioRemoteController$DoneRunnable;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/JioRemoteController$DoneRunnable;-><init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->doneRunnable:Ljava/lang/Runnable;
    return-void
.end method

.method public debugCmd(Ljava/lang/String;)V
    .registers 5
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-nez v0, :cond_5
    return-void

    :cond_5
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "debugCmd="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const-string v2, "JioRemoteController"
    invoke-static {v2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v2, 0x1
    iput-boolean v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->rawDebug:Z

    const-string v1, "state"
    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_28
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceMode()V
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceIRState()V
    return-void

    :cond_28
    const-string v1, "raw:"
    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :cond_5b
    const/4 v1, 0x4
    invoke-virtual {p1, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Lcom/jiofix/btaudio/JioRemoteController;->sendRawHex(Ljava/lang/String;)Z

    :cond_5b
    return-void
.end method

.method public static sendModeByte(I)Z
    .registers 4
    const/4 v0, 0x1
    new-array v0, v0, [Ljava/lang/Object;
    const/4 v1, 0x0
    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v2
    aput-object v2, v0, v1
    const-string v1, "08F5%02X"
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/jiofix/btaudio/JioRemoteController;->sendRawHex(Ljava/lang/String;)Z
    move-result v0
    return v0
.end method

.method public static dumpGattServices(Landroid/bluetooth/BluetoothGatt;)V
    .registers 8
    if-nez p0, :cond_3
    return-void
    :cond_3
    invoke-virtual {p0}, Landroid/bluetooth/BluetoothGatt;->getServices()Ljava/util/List;
    move-result-object v0
    if-nez v0, :cond_a
    return-void
    :cond_a
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;
    move-result-object v0
    :goto_e
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z
    move-result v1
    if-eqz v1, :cond_60
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/bluetooth/BluetoothGattService;
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "SVC "
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGattService;->getUuid()Ljava/util/UUID;
    move-result-object v3
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    const-string v3, "KW_GATT"
    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGattService;->getCharacteristics()Ljava/util/List;
    move-result-object v1
    if-eqz v1, :goto_e
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;
    move-result-object v1
    :goto_37
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :goto_e
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothGattCharacteristic;
    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    const-string v5, "  CHAR "
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getUuid()Ljava/util/UUID;
    move-result-object v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;
    const-string v5, " props="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getProperties()I
    move-result v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    invoke-static {v3, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    goto :goto_37

    :cond_60
    return-void
.end method

.method public static sendRawHex(Ljava/lang/String;)Z
    .registers 8
    sget-object v0, Lcom/jiofix/btaudio/JioRemoteController;->lastGatt:Landroid/bluetooth/BluetoothGatt;
    sget-object v1, Lcom/jiofix/btaudio/JioRemoteController;->lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    const-string v2, "JioRemoteController"
    if-eqz v0, :cond_4c
    if-nez v1, :cond_b
    goto :cond_4c

    :cond_b
    const-string v3, " "
    const-string v4, ""
    invoke-virtual {p0, v3, v4}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;
    move-result-object p0
    const/16 v3, 0x14
    new-array v3, v3, [B
    const/4 v4, 0x0
    :goto_18
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v5
    add-int/lit8 v5, v5, -0x1
    if-ge v4, v5, :cond_35
    div-int/lit8 v5, v4, 0x2
    const/16 v6, 0x14
    if-ge v5, v6, :cond_35
    add-int/lit8 v6, v4, 0x2
    invoke-virtual {p0, v4, v6}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v6
    const/16 v5, 0x10
    invoke-static {v6, v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I
    move-result v6
    div-int/lit8 v5, v4, 0x2
    int-to-byte v6, v6
    aput-byte v6, v3, v5
    add-int/lit8 v4, v4, 0x2
    goto :goto_18

    :cond_35
    invoke-virtual {v1, v3}, Landroid/bluetooth/BluetoothGattCharacteristic;->setValue([B)Z
    const/4 v4, 0x2
    invoke-virtual {v1, v4}, Landroid/bluetooth/BluetoothGattCharacteristic;->setWriteType(I)V
    invoke-virtual {v0, v1}, Landroid/bluetooth/BluetoothGatt;->writeCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z
    move-result v4
    new-instance v5, Ljava/lang/StringBuilder;
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V
    const-string v6, "sendRawHex result="
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v5
    invoke-static {v2, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return v4

    :cond_4c
    const-string v0, "sendRawHex: gatt/char null"
    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    const/4 v0, 0x0
    return v0
.end method

.method public destroy()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-eqz v0, :cond_1e

    invoke-virtual {v0, p0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->unregisterOnDeviceEventListener(Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceEventListener;)V
    invoke-virtual {v0, p0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->unregisterRemoteDeviceConnectStatusListener(Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceGattConnectStatusListener;)V
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->destroy()V
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;

    :cond_1e
    return-void
.end method

.method public handleBigDataComplete()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-eqz v0, :cond_d
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceMode()V
    iget v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastIrState:I
    if-gez v1, :cond_d
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceIRState()V
    :cond_d
    return-void
.end method

.method public handleEnableKeySuccess()V
    .registers 3
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_14
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    if-nez v0, :cond_14
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z
    if-eqz v0, :cond_14
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-eqz v0, :cond_14
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceMode()V

    :cond_14
    return-void
.end method

.method public handleSaveIrSuccess()V
    .registers 1
    return-void
.end method

.method public init()V
    .registers 4
    :try_start_0
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->context:Landroid/content/Context;
    invoke-static {v0}, Lcom/kehwin/irsetupsdk/utils/SystemPreference;->init(Landroid/content/Context;)V
    const/4 v0, 0x1
    invoke-static {v0}, Lcom/kehwin/irsetupsdk/utils/SystemPreference;->setDbPathDeleteInfo414(Z)V

    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->context:Landroid/content/Context;
    invoke-static {v1, p0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getInstance(Landroid/content/Context;Lcom/kehwin/irsetupsdk/gatt/listener/OnDbInitSuccessListener;)Lcom/kehwin/irsetupsdk/manager/KwManager;
    move-result-object v1
    iput-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;

    if-eqz v1, :cond_31

    invoke-virtual {v1, p0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->registerRemoteDeviceConnectStatusListener(Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceGattConnectStatusListener;)V
    invoke-virtual {v1, p0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->registerOnDeviceEventListener(Lcom/kehwin/irsetupsdk/gatt/listener/OnDeviceEventListener;)V

    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->isInit()Z
    move-result v2
    if-eqz v2, :cond_23
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->dbReady:Z

    :cond_23
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->isDeviceConnected()Z
    move-result v1
    if-eqz v1, :cond_2b
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z

    :cond_2b
    const-string v0, "JioRemoteController"
    const-string v1, "KwManager initialized"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_31
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_31} :catch_32

    :cond_31
    goto :goto_3a

    :catch_32
    move-exception v0
    const-string v1, "JioRemoteController"
    const-string v2, "KwManager init failed"
    invoke-static {v1, v2, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_3a
    return-void
.end method

.method public maybeApply()V
    .registers 7
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_99
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    if-nez v0, :cond_99

    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->desiredBtMode:Z
    iget v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    if-eq v0, v1, :cond_99

    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-nez v1, :cond_12
    return-void

    :cond_12
    const-string v3, "JioRemoteController"
    iget-boolean v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z
    if-nez v2, :cond_23

    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->isDeviceConnected()Z
    move-result v2
    if-eqz v2, :cond_31
    const/4 v2, 0x1
    iput-boolean v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z

    :cond_23
    sget-object v2, Lcom/jiofix/btaudio/JioRemoteController;->lastGatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v2, :cond_31
    sget-object v2, Lcom/jiofix/btaudio/JioRemoteController;->lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    if-nez v2, :cond_47

    :cond_31
    const-string v2, "Waiting for Jio BLE Remote GATT connect..."
    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    iget v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    const/4 v4, 0x6
    if-ge v2, v4, :cond_46
    add-int/lit8 v2, v2, 0x1
    iput v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v3, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    const-wide/16 v4, 0x5dc
    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_46
    return-void

    :cond_47
    if-nez v0, :cond_66
    iget v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastIrState:I
    if-gez v2, :cond_54
    const-string v2, "Querying remote IR state before restoring TV IR mode..."
    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getDeviceIRState()V
    return-void

    :cond_54
    if-nez v2, :cond_66
    const-string v2, "Remote IR state is 0 (no TV paired), keeping BT mode"
    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    const/4 v2, 0x0
    iput v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    return-void

    :cond_66
    if-eqz v0, :cond_6c
    const/4 v2, 0x0    # 08 F5 00 -> BT Mode (07 F6 00)
    goto :goto_6d
    :cond_6c
    const/4 v2, 0x1    # 08 F5 01 -> Universal TV IR Mode (07 F6 01)
    :goto_6d
    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    const-string v5, "Switching remote mode via 08 F5 "
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    invoke-static {v3, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v4, 0x1
    iput-boolean v4, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlightMode:I

    iget-object v4, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v5, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    invoke-virtual {v4, v5}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v5, p0, Lcom/jiofix/btaudio/JioRemoteController;->saveRunnable:Ljava/lang/Runnable;
    invoke-virtual {v4, v5}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    invoke-static {v2}, Lcom/jiofix/btaudio/JioRemoteController;->sendModeByte(I)Z
    move-result v4
    if-nez v4, :cond_8d

    const/4 v2, 0x0
    iput-boolean v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    iget v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    const/4 v4, 0x5
    if-ge v2, v4, :cond_99
    add-int/lit8 v2, v2, 0x1
    iput v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v3, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    const-wide/16 v4, 0x258
    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void

    :cond_8d
    iget-object v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v3, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    const-wide/16 v4, 0x1388
    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    iget-object v3, p0, Lcom/jiofix/btaudio/JioRemoteController;->saveRunnable:Ljava/lang/Runnable;
    const-wide/16 v4, 0x15e
    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_99
    return-void
.end method

.method public muteKeyPressedCallback(I)V
    .registers 2
    return-void
.end method

.method public muteKeyReleasedCallback(I)V
    .registers 2
    return-void
.end method

.method public onBattery(IILjava/lang/String;Ljava/lang/String;)V
    .registers 5
    return-void
.end method

.method public onBigDataSendComplete()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->saveRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onCleanIrNormalMapSuccess()V
    .registers 3
    const-string v0, "JioRemoteController"
    iget-boolean v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->rawDebug:Z
    if-eqz v1, :cond_c
    const-string v1, "onCleanIrNormalMapSuccess (rawDebug)"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void
    :cond_c
    const-string v1, "onCleanIrNormalMapSuccess -> enableKeyCode"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->enableRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onDbInitSuccess()V
    .registers 3
    const-string v0, "JioRemoteController"
    const-string v1, "onDbInitSuccess"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->dbReady:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onDeviceGattConnectStatus(ILcom/kehwin/irsetupsdk/gatt/KwBluetoothDevice;)V
    .registers 5
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "onDeviceGattConnectStatus status="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "JioRemoteController"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v0, 0x5
    if-ne p1, v0, :cond_21
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    goto :goto_2c

    :cond_21
    if-nez p1, :cond_2c
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-eqz v0, :cond_29
    invoke-virtual {v0}, Lcom/kehwin/irsetupsdk/manager/KwManager;->isDeviceConnected()Z
    move-result v0
    if-nez v0, :cond_2c
    :cond_29
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->gattReady:Z

    :cond_2c
    :goto_2c
    return-void
.end method

.method public onDeviceIRState(I)V
    .registers 5
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "onDeviceIRState="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "JioRemoteController"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iput p1, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastIrState:I
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->rawDebug:Z
    if-nez v0, :cond_25
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_25
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    if-nez v0, :cond_25
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->desiredBtMode:Z
    iget v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    if-eq v0, v1, :cond_25
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    :cond_25
    return-void
.end method

.method public onDeviceModel(I)V
    .registers 6
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "onDeviceModel="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "JioRemoteController"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iput p1, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastModel:I
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->rawDebug:Z
    if-eqz v0, :cond_18
    return-void

    :cond_18
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    if-nez v0, :cond_1d
    return-void

    :cond_1d
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->desiredBtMode:Z
    if-eqz v0, :cond_23
    const/4 v2, 0x0    # expected rcu model 0 (BT)
    goto :goto_24
    :cond_23
    const/4 v2, 0x1    # expected rcu model 1 (IR)
    :goto_24
    if-ne p1, v2, :cond_43

    iget-object v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v3, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    invoke-virtual {v2, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const/4 v2, 0x0
    iput-boolean v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    iput v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I

    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "Remote mode verified: btAudio="
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    const-string v3, " (rcuModel="
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v3, ")"
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void

    :cond_43
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    if-eqz v0, :cond_60
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v2, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    iget v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    const/4 v2, 0x4
    if-ge v0, v2, :cond_5f
    add-int/lit8 v0, v0, 0x1
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    const-wide/16 v2, 0x320
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_5f
    return-void

    :cond_60
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onDeviceVersion([BLjava/lang/String;Ljava/lang/String;)V
    .registers 4
    return-void
.end method

.method public onDisableBleKeySuccess()V
    .registers 1
    return-void
.end method

.method public onEnableBleKeySuccess()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->doneRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onRemoteHint()V
    .registers 4
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_25
    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    if-nez v0, :cond_25

    iget-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->desiredBtMode:Z
    iget v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->appliedMode:I
    if-eq v0, v1, :cond_18
    const/4 v0, 0x0
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    const-wide/16 v2, 0x3e8
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void

    :cond_18
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->doneRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const-wide/16 v2, 0x258
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_25
    return-void
.end method

.method public onSaveIrNormalMapSuccess()V
    .registers 1
    return-void
.end method

.method public onStartSearchIrSuccess()V
    .registers 1
    return-void
.end method

.method public onTransferTimeout()V
    .registers 5
    const-string v0, "JioRemoteController"
    const-string v1, "Mode switch timeout, retrying if needed"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z

    iget v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    const/4 v1, 0x4
    if-ge v0, v1, :cond_1d

    add-int/lit8 v0, v0, 0x1
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    const-wide/16 v2, 0x320
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_1d
    return-void
.end method

.method public setBtAudioActive(Z)V
    .registers 5
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->rawDebug:Z
    iput-boolean p1, p0, Lcom/jiofix/btaudio/JioRemoteController;->desiredBtMode:Z
    const/4 v1, 0x1
    iput-boolean v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->hasDesiredMode:Z
    const/4 v1, -0x1
    if-nez p1, :cond_c
    iput v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->lastIrState:I
    :cond_c
    iput-boolean v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->inFlight:Z
    iput v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->retryCount:I
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->timeoutRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->saveRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v1, p0, Lcom/jiofix/btaudio/JioRemoteController;->applyRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService$1.smali"] = r""".class Lcom/jiofix/btaudio/BtAudioService$1;
.super Landroid/content/BroadcastReceiver;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;)V
    .registers 2
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$1;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$1;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0, p2}, Lcom/jiofix/btaudio/BtAudioService;->handleBroadcast(Landroid/content/Intent;)V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService$2.smali"] = r""".class Lcom/jiofix/btaudio/BtAudioService$2;
.super Ljava/lang/Object;
.implements Landroid/bluetooth/BluetoothProfile$ServiceListener;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    return-void
.end method

.method public onServiceConnected(ILandroid/bluetooth/BluetoothProfile;)V
    .registers 4
    const/4 v0, 0x2
    if-ne p1, v0, :cond_9
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0, p2}, Lcom/jiofix/btaudio/BtAudioService;->onA2dpProxyConnected(Landroid/bluetooth/BluetoothProfile;)V
    :cond_9
    return-void
.end method

.method public onServiceDisconnected(I)V
    .registers 4
    const/4 v0, 0x2
    if-ne p1, v0, :cond_a
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    const/4 v1, 0x0
    iput-object v1, v0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    :cond_a
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable.smali"] = r""".class Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;
.field final synthetic val$device:Landroid/bluetooth/BluetoothDevice;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;Landroid/bluetooth/BluetoothDevice;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    iput-object p2, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->val$device:Landroid/bluetooth/BluetoothDevice;
    return-void
.end method

.method public run()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->val$device:Landroid/bluetooth/BluetoothDevice;
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/BtAudioService;->showConnectedBannerForDevice(Landroid/bluetooth/BluetoothDevice;)V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService.smali"] = r""".class public Lcom/jiofix/btaudio/BtAudioService;
.super Landroid/app/Service;

.field private static final ACTION_BATTERY_LEVEL_CHANGED:Ljava/lang/String; = "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED"

.field public static final ACTION_TEST_BANNER:Ljava/lang/String; = "com.jiofix.btaudio.ACTION_TEST_BANNER"

.field private static final CHANNEL_ID:Ljava/lang/String; = "bt_audio_helper"

.field private static final EXTRA_BATTERY_LEVEL:Ljava/lang/String; = "android.bluetooth.extra.BATTERY_LEVEL"

.field private static final TAG:Ljava/lang/String; = "BtAudioService"

.field a2dpProxy:Landroid/bluetooth/BluetoothProfile;

.field private final batteryLevels:Ljava/util/HashMap;

.field private btAdapter:Landroid/bluetooth/BluetoothAdapter;

.field private final connectedA2dpMacs:Ljava/util/HashSet;

.field private handler:Landroid/os/Handler;

.field private overlay:Lcom/jiofix/btaudio/BtBannerOverlay;

.field private pendingBannerRunnable:Ljava/lang/Runnable;

.field private profileListener:Landroid/bluetooth/BluetoothProfile$ServiceListener;

.field private receiver:Landroid/content/BroadcastReceiver;

.field private receiverRegistered:Z

.field private remoteController:Lcom/jiofix/btaudio/JioRemoteController;

.method public constructor <init>()V
    .registers 2
    invoke-direct {p0}, Landroid/app/Service;-><init>()V
    new-instance v0, Ljava/util/HashMap;
    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->batteryLevels:Ljava/util/HashMap;
    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    return-void
.end method

.method private getBatteryLevelSafe(Landroid/bluetooth/BluetoothDevice;)I
    .registers 5
    const/4 v0, -0x1
    if-nez p1, :cond_4
    return v0

    :cond_4
    :try_start_4
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v1
    const-string v2, "getBatteryLevel"
    const/4 v0, 0x0
    invoke-virtual {v1, v2, v0}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v1
    invoke-virtual {v1, p1, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/Integer;
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I
    move-result v0
    if-ltz v0, :cond_1c
    return v0
    :try_end_1b
    .catch Ljava/lang/Throwable; {:try_start_4 .. :try_end_1b} :catch_1b

    :catch_1b
    :cond_1c
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->batteryLevels:Ljava/util/HashMap;
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/Integer;
    if-eqz v0, :cond_2f
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I
    move-result v0
    return v0

    :cond_2f
    const/4 v0, -0x1
    return v0
.end method

.method private isA2dpStillConnected()Z
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    if-eqz v0, :cond_12

    invoke-interface {v0}, Landroid/bluetooth/BluetoothProfile;->getConnectedDevices()Ljava/util/List;
    move-result-object v0
    if-eqz v0, :cond_10
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z
    move-result v0
    xor-int/lit8 v0, v0, 0x1
    return v0

    :cond_10
    const/4 v0, 0x0
    return v0

    :cond_12
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v0}, Ljava/util/HashSet;->isEmpty()Z
    move-result v0
    xor-int/lit8 v0, v0, 0x1
    return v0
.end method

.method public static start(Landroid/content/Context;)V
    .registers 4
    if-nez p0, :cond_3
    return-void

    :cond_3
    :try_start_3
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/jiofix/btaudio/BtAudioService;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    invoke-virtual {p0, v0}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_end_d
    .catch Ljava/lang/Throwable; {:try_start_3 .. :try_end_d} :catch_e

    goto :goto_16

    :catch_e
    move-exception v0
    const-string v1, "BtAudioService"
    const-string v2, "startForegroundService failed"
    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_16
    return-void
.end method

.method private startForegroundNotification()V
    .registers 5
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/BtAudioService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;

    const-string v1, "bt_audio_helper"
    if-eqz v0, :cond_19

    new-instance v2, Landroid/app/NotificationChannel;
    const-string v3, "Bluetooth Audio Helper"
    const/4 p0, 0x2    # oops don't clobber p0! Let's fix this!
    return-void
.end method
"""

# Fix startForegroundNotification register clobber right here!
fixed_fg = r""".method private startForegroundNotification()V
    .registers 6
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/BtAudioService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;

    const-string v1, "bt_audio_helper"
    if-eqz v0, :cond_18

    new-instance v2, Landroid/app/NotificationChannel;
    const-string v3, "Bluetooth Audio Helper"
    const/4 v4, 0x2
    invoke-direct {v2, v1, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    invoke-virtual {v0, v2}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    :cond_18
    new-instance v2, Landroid/app/Notification$Builder;
    invoke-direct {v2, p0, v1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    const-string v1, "Jio BT Audio Helper"
    invoke-virtual {v2, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    move-result-object v2
    const-string v1, "Managing BT headphone volume & notifications"
    invoke-virtual {v2, v1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    move-result-object v2
    const v1, 0x1080080    # android.R.drawable.stat_sys_data_bluetooth
    invoke-virtual {v2, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    move-result-object v2
    invoke-virtual {v2}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v0

    const/16 v1, 0x65
    invoke-virtual {p0, v1, v0}, Lcom/jiofix/btaudio/BtAudioService;->startForeground(ILandroid/app/Notification;)V
    return-void
.end method
"""

bt_service_rest = r"""
.method public handleBroadcast(Landroid/content/Intent;)V
    .registers 8
    if-nez p1, :cond_3
    return-void

    :cond_3
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    if-nez v0, :cond_a
    return-void

    :cond_a
    const-string v1, "com.jiofix.btaudio.ACTION_IR_CMD"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_a2
    const-string v1, "cmd"
    invoke-virtual {p1, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v2, :cond_a1
    if-eqz v1, :cond_a1
    invoke-virtual {v2, v1}, Lcom/jiofix/btaudio/JioRemoteController;->debugCmd(Ljava/lang/String;)V

    :cond_a1
    return-void

    :cond_a2
    const-string v1, "com.jiofix.btaudio.ACTION_TEST_BANNER"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_2f

    const-string v1, "name"
    invoke-virtual {p1, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    if-nez v1, :cond_1e
    const-string v1, "realme Buds Wireless 3"

    :cond_1e
    const-string v2, "connected"
    const/4 v3, 0x1
    invoke-virtual {p1, v2, v3}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z
    move-result v2
    const-string v3, "battery"
    const/16 v4, 0x3e
    invoke-virtual {p1, v3, v4}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v3
    iget-object v4, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    invoke-virtual {v4, v1, v2, v3}, Lcom/jiofix/btaudio/BtBannerOverlay;->show(Ljava/lang/String;ZI)V
    return-void

    :cond_2f
    const-string v1, "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    const-string v2, "android.bluetooth.device.extra.DEVICE"
    if-eqz v1, :cond_51

    invoke-virtual {p1, v2}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v1
    check-cast v1, Landroid/bluetooth/BluetoothDevice;
    const-string v2, "android.bluetooth.extra.BATTERY_LEVEL"
    const/4 v3, -0x1
    invoke-virtual {p1, v2, v3}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v2
    if-eqz v1, :cond_50
    if-ltz v2, :cond_50
    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->batteryLevels:Ljava/util/HashMap;
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v1
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v2
    invoke-virtual {v3, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_50
    return-void

    :cond_51
    const-string v1, "android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    const/4 v3, 0x2
    const/4 v4, -0x1
    const-string v5, "android.bluetooth.profile.extra.STATE"
    if-eqz v1, :cond_6b

    invoke-virtual {p1, v5, v4}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v1
    if-ne v1, v3, :cond_6a
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v1, :cond_6a
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->onRemoteHint()V

    :cond_6a
    return-void

    :cond_6b
    const-string v1, "android.bluetooth.a2dp.profile.action.CONNECTION_STATE_CHANGED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_f2

    invoke-virtual {p1, v5, v4}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v0
    const-string v1, "android.bluetooth.profile.extra.PREVIOUS_STATE"
    invoke-virtual {p1, v1, v4}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v1
    invoke-virtual {p1, v2}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothDevice;

    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    const-string v5, "A2DP state="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v5, " prev="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    const-string v5, "BtAudioService"
    invoke-static {v5, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-ne v0, v1, :cond_9a
    return-void

    :cond_9a
    if-ne v0, v3, :cond_ca

    if-eqz v2, :cond_a7
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    :cond_a7
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Lcom/jiofix/btaudio/JioRemoteController;->setBtAudioActive(Z)V

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->pendingBannerRunnable:Ljava/lang/Runnable;
    if-eqz v1, :cond_b6
    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->handler:Landroid/os/Handler;
    invoke-virtual {v3, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    :cond_b6
    new-instance v1, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;
    invoke-direct {v1, p0, v2}, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;-><init>(Lcom/jiofix/btaudio/BtAudioService;Landroid/bluetooth/BluetoothDevice;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->pendingBannerRunnable:Ljava/lang/Runnable;
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->handler:Landroid/os/Handler;
    const-wide/16 v3, 0x1c2
    invoke-virtual {v2, v1, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    goto :goto_f2

    :cond_ca
    if-nez v0, :cond_f2

    if-eqz v2, :cond_df
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/util/HashSet;->remove(Ljava/lang/Object;)Z
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v1
    goto :goto_e0

    :cond_df
    const/4 v1, 0x0

    :goto_e0
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    const/4 v3, 0x0
    const/4 v4, -0x1
    invoke-virtual {v2, v1, v3, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->show(Ljava/lang/String;ZI)V

    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->isA2dpStillConnected()Z
    move-result v1
    if-nez v1, :cond_f2

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v1, v3}, Lcom/jiofix/btaudio/JioRemoteController;->setBtAudioActive(Z)V

    :cond_f2
    :goto_f2
    return-void
.end method

.method public onA2dpProxyConnected(Landroid/bluetooth/BluetoothProfile;)V
    .registers 6
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    invoke-interface {p1}, Landroid/bluetooth/BluetoothProfile;->getConnectedDevices()Ljava/util/List;
    move-result-object v0

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v1}, Ljava/util/HashSet;->clear()V

    if-eqz v0, :cond_28

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;
    move-result-object v1

    :goto_11
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :cond_28

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothDevice;
    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v3, v2}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    goto :goto_11

    :cond_28
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v1}, Ljava/util/HashSet;->isEmpty()Z
    move-result v1
    xor-int/lit8 v1, v1, 0x1

    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "A2DP proxy bound, connected="
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    const-string v3, "BtAudioService"
    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v2, v1}, Lcom/jiofix/btaudio/JioRemoteController;->setBtAudioActive(Z)V
    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .registers 3
    const/4 v0, 0x0
    return-object v0
.end method

.method public onCreate()V
    .registers 4
    invoke-super {p0}, Landroid/app/Service;->onCreate()V

    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->startForegroundNotification()V

    new-instance v0, Landroid/os/Handler;
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v1
    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->handler:Landroid/os/Handler;

    new-instance v1, Lcom/jiofix/btaudio/BtBannerOverlay;
    invoke-direct {v1, p0, v0}, Lcom/jiofix/btaudio/BtBannerOverlay;-><init>(Landroid/content/Context;Landroid/os/Handler;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;

    new-instance v1, Lcom/jiofix/btaudio/JioRemoteController;
    invoke-direct {v1, p0, v0}, Lcom/jiofix/btaudio/JioRemoteController;-><init>(Landroid/content/Context;Landroid/os/Handler;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->init()V

    new-instance v0, Lcom/jiofix/btaudio/BtAudioService$1;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/BtAudioService$1;-><init>(Lcom/jiofix/btaudio/BtAudioService;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiver:Landroid/content/BroadcastReceiver;

    new-instance v1, Landroid/content/IntentFilter;
    invoke-direct {v1}, Landroid/content/IntentFilter;-><init>()V
    const-string v2, "android.bluetooth.a2dp.profile.action.CONNECTION_STATE_CHANGED"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    const-string v2, "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    const-string v2, "android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    const-string v2, "com.jiofix.btaudio.ACTION_TEST_BANNER"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    const-string v2, "com.jiofix.btaudio.ACTION_IR_CMD"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    invoke-virtual {p0, v0, v1}, Lcom/jiofix/btaudio/BtAudioService;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiverRegistered:Z

    invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v0, :cond_5e

    new-instance v1, Lcom/jiofix/btaudio/BtAudioService$2;
    invoke-direct {v1, p0}, Lcom/jiofix/btaudio/BtAudioService$2;-><init>(Lcom/jiofix/btaudio/BtAudioService;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->profileListener:Landroid/bluetooth/BluetoothProfile$ServiceListener;
    const/4 v2, 0x2
    invoke-virtual {v0, p0, v1, v2}, Landroid/bluetooth/BluetoothAdapter;->getProfileProxy(Landroid/content/Context;Landroid/bluetooth/BluetoothProfile$ServiceListener;I)Z

    :cond_5e
    const-string v0, "BtAudioService"
    const-string v1, "BtAudioService created"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void
.end method

.method public onDestroy()V
    .registers 4
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V

    iget-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiverRegistered:Z
    if-eqz v0, :cond_11
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiver:Landroid/content/BroadcastReceiver;
    if-eqz v0, :cond_11
    :try_start_9
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/BtAudioService;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V
    :try_end_c
    .catch Ljava/lang/Throwable; {:try_start_9 .. :try_end_c} :catch_d

    :catch_d
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiverRegistered:Z

    :cond_11
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v0, :cond_1e
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    if-eqz v1, :cond_1e
    const/4 v2, 0x2
    invoke-virtual {v0, v2, v1}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V

    :cond_1e
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    if-eqz v0, :cond_25
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtBannerOverlay;->dismissImmediate()V

    :cond_25
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v0, :cond_2c
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->destroy()V

    :cond_2c
    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .registers 5
    if-eqz p1, :cond_1c

    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object p2
    const-string p3, "com.jiofix.btaudio.ACTION_TEST_BANNER"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p3
    if-nez p3, :cond_18
    const-string p3, "com.jiofix.btaudio.ACTION_IR_CMD"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p2
    if-eqz p2, :cond_1c

    :cond_18
    invoke-virtual {p0, p1}, Lcom/jiofix/btaudio/BtAudioService;->handleBroadcast(Landroid/content/Intent;)V

    :cond_1c
    const/4 p1, 0x1
    return p1
.end method

.method public showConnectedBannerForDevice(Landroid/bluetooth/BluetoothDevice;)V
    .registers 5
    const/4 v0, 0x0
    if-eqz p1, :cond_10

    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v0
    invoke-direct {p0, p1}, Lcom/jiofix/btaudio/BtAudioService;->getBatteryLevelSafe(Landroid/bluetooth/BluetoothDevice;)I
    move-result v1
    goto :goto_11

    :cond_10
    const/4 v1, -0x1

    :goto_11
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    const/4 p1, 0x1
    invoke-virtual {v2, v0, p1, v1}, Lcom/jiofix/btaudio/BtBannerOverlay;->show(Ljava/lang/String;ZI)V
    return-void
.end method
"""

SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService.smali"] = (
    SMALI_FILES["smali_classes2/com/jiofix/btaudio/BtAudioService.smali"]
    .split(".method private startForegroundNotification()V")[0]
    + fixed_fg
    + bt_service_rest
)


def main():
    if os.path.exists(PROJ):
        shutil.rmtree(PROJ)
    os.makedirs(PROJ, exist_ok=True)

    with open(os.path.join(PROJ, "AndroidManifest.xml"), "w", encoding="utf-8", newline="\n") as f:
        f.write(ANDROID_MANIFEST)
    with open(os.path.join(PROJ, "apktool.yml"), "w", encoding="utf-8", newline="\n") as f:
        f.write(APKTOOL_YML)

    # Copy ir_db and libirlearn.so
    os.makedirs(os.path.join(PROJ, "assets"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "ir_db"), os.path.join(PROJ, "assets", "ir_db"))
    os.makedirs(os.path.join(PROJ, "lib", "armeabi-v7a"), exist_ok=True)
    shutil.copy2(os.path.join(TMP_UNI, "libirlearn.so"), os.path.join(PROJ, "lib", "armeabi-v7a", "libirlearn.so"))

    # Copy Kehwin SDK + Gson + IBluetoothInputDevice smali
    for sub in [r"com\kehwin\irsetupsdk", r"com\google\gson", r"android\bluetooth"]:
        shutil.copytree(os.path.join(KW_SMALI, sub), os.path.join(PROJ, "smali", sub))

    # Patch KwGattManager.requestCoarseLocWpermission() so Service Context never ClassCastExceptions
    kw_gm_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwGattManager.smali")
    with open(kw_gm_path, "r", encoding="utf-8") as f:
        kw_gm = f.read()
    old_req = "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    check-cast v2, Landroid/app/Activity;"
    new_req = "    iget-object v2, p0, Lcom/kehwin/irsetupsdk/gatt/KwGattManager;->context:Landroid/content/Context;\n\n    instance-of v3, v2, Landroid/app/Activity;\n\n    if-eqz v3, :cond_17\n\n    check-cast v2, Landroid/app/Activity;"
    # Normalize CRLF
    kw_gm_lf = kw_gm.replace("\r\n", "\n")
    assert old_req in kw_gm_lf, "requestCoarseLocWpermission pattern not found!"
    kw_gm_lf = kw_gm_lf.replace(old_req, new_req, 1)
    with open(kw_gm_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_gm_lf)

    # Capture writeCharacteristic + BluetoothGatt in KwBluetoothGattCallback for fast 08 F5 mode switching
    kw_cb_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "KwBluetoothGattCallback.smali")
    with open(kw_cb_path, "r", encoding="utf-8") as f:
        kw_cb = f.read().replace("\r\n", "\n")

    old_wr = "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;"
    new_wr = "    iput-object v4, p0, Lcom/kehwin/irsetupsdk/gatt/KwBluetoothGattCallback;->characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;\n\n    sput-object p4, Lcom/jiofix/btaudio/JioRemoteController;->lastGatt:Landroid/bluetooth/BluetoothGatt;\n\n    sput-object v4, Lcom/jiofix/btaudio/JioRemoteController;->lastWriteChar:Landroid/bluetooth/BluetoothGattCharacteristic;"
    assert old_wr in kw_cb, "write characteristic pattern not found"
    kw_cb = kw_cb.replace(old_wr, new_wr, 1)

    with open(kw_cb_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_cb)

    # Enforce Kehwin SDK BLE device name whitelist so non-Jio remotes (e.g. Fire TV AR) do not get extra GATT connections
    kw_util_path = os.path.join(PROJ, "smali", "com", "kehwin", "irsetupsdk", "gatt", "utils", "KwBleUtil.smali")
    with open(kw_util_path, "r", encoding="utf-8") as f:
        kw_util = f.read().replace("\r\n", "\n")
    old_lim = "    const/4 v0, 0x0\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z"
    new_lim = "    const/4 v0, 0x1\n\n    iput-boolean v0, p0, Lcom/kehwin/irsetupsdk/gatt/utils/KwBleUtil;->isLimitDeviceName:Z"
    assert old_lim in kw_util, "isLimitDeviceName pattern not found"
    kw_util = kw_util.replace(old_lim, new_lim, 1)
    with open(kw_util_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(kw_util)

    # Write custom smali classes
    for rel, content in SMALI_FILES.items():
        fp = os.path.join(PROJ, rel.replace("/", os.sep))
        os.makedirs(os.path.dirname(fp), exist_ok=True)
        with open(fp, "w", encoding="utf-8", newline="\n") as f:
            f.write(content)

    # Build unsigned APK with apktool
    unsigned_apk = os.path.join(SCRATCH, "JioBtAudioHelper_unsigned.apk")
    signed_dir = os.path.join(SCRATCH, "JioBtAudioHelper_signed")
    if os.path.exists(signed_dir):
        shutil.rmtree(signed_dir)
    cmd_build = [JAVA, "-jar", APKTOOL, "b", PROJ, "-p", FW_DIR, "-o", unsigned_apk]
    print("Running:", " ".join(cmd_build))
    subprocess.run(cmd_build, check=True)

    # Sign APK with uber-apk-signer
    cmd_sign = [JAVA, "-jar", SIGNER, "--apks", unsigned_apk, "-o", signed_dir]
    print("Running:", " ".join(cmd_sign))
    subprocess.run(cmd_sign, check=True)
    for fn in os.listdir(signed_dir):
        if fn.endswith(".apk"):
            print("BUILT APK:", os.path.join(signed_dir, fn))


if __name__ == "__main__":
    main()
