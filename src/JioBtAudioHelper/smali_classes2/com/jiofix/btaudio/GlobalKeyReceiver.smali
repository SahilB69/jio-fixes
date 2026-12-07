.class public Lcom/jiofix/btaudio/GlobalKeyReceiver;
.super Landroid/content/BroadcastReceiver;

.field private static final TAG:Ljava/lang/String; = "JioGlobalKey"

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method private static launchNetflix(Landroid/content/Context;)V
    .registers 5
    if-nez p0, :cond_3
    return-void

    :cond_3
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v0
    if-eqz v0, :cond_25

    new-instance v1, Landroid/content/Intent;
    const-string v2, "com.netflix.action.NETFLIX_KEY_START"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "com.netflix.ninja"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;
    const v3, 0x10000020
    invoke-virtual {v1, v3}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {v1, v0}, Landroid/content/Intent;->resolveActivity(Landroid/content/pm/PackageManager;)Landroid/content/ComponentName;
    move-result-object v3
    if-eqz v3, :cond_25

    :try_start_18
    invoke-virtual {p0, v1}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end_1b
    .catch Ljava/lang/Throwable; {:try_start_18 .. :try_end_1b} :catch_1c

    return-void

    :catch_1c
    move-exception v3
    const-string v1, "JioGlobalKey"
    const-string v2, "NETFLIX_KEY_START failed, falling back"
    invoke-static {v1, v2, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :cond_25
    const-string v0, "com.netflix.ninja"
    invoke-static {p0, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void
.end method

.method private static launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    .registers 6
    const/4 v0, 0x0
    if-eqz p0, :cond_2d
    if-nez p1, :cond_6
    goto :cond_2d

    :cond_6
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v1
    if-nez v1, :cond_d
    return v0

    :cond_d
    invoke-virtual {v1, p1}, Landroid/content/pm/PackageManager;->getLeanbackLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v2
    if-nez v2, :cond_17
    invoke-virtual {v1, p1}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v2

    :cond_17
    if-nez v2, :cond_1a
    return v0

    :cond_1a
    const v3, 0x10200000
    invoke-virtual {v2, v3}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    :try_start_1f
    invoke-virtual {p0, v2}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end_22
    .catch Ljava/lang/Throwable; {:try_start_1f .. :try_end_22} :catch_24

    const/4 v0, 0x1
    return v0

    :catch_24
    move-exception v2
    const-string v3, "JioGlobalKey"
    invoke-static {v3, p1, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    return v0

    :cond_2d
    :goto_2d
    return v0
.end method

.method private static launchYouTube(Landroid/content/Context;)V
    .registers 2
    const-string v0, "com.google.android.youtube.tv"
    invoke-static {p0, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :cond_9
    return-void

    :cond_9
    const-string v0, "org.smarttube.stable"
    invoke-static {p0, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :cond_12
    return-void

    :cond_12
    const-string v0, "com.jio.yt"
    invoke-static {p0, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void
.end method

.method private static launchAllApps(Landroid/content/Context;)V
    .registers 4
    if-nez p0, :cond_3
    return-void

    :cond_3
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v0
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.intent.action.ALL_APPS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const v2, 0x10200000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    if-eqz v0, :cond_18
    invoke-virtual {v1, v0}, Landroid/content/Intent;->resolveActivity(Landroid/content/pm/PackageManager;)Landroid/content/ComponentName;
    move-result-object v2
    if-nez v2, :cond_25

    :cond_18
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.intent.action.MAIN"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.intent.category.HOME"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const v2, 0x10200000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    :cond_25
    :try_start_25
    invoke-virtual {p0, v1}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end_28
    .catch Ljava/lang/Throwable; {:try_start_25 .. :try_end_28} :catch_29

    return-void

    :catch_29
    move-exception v0
    const-string v1, "JioGlobalKey"
    const-string v2, "launchAllApps failed"
    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 6
    if-eqz p1, :cond_47
    if-nez p2, :cond_5
    goto :cond_47

    :cond_5
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    const-string v1, "android.intent.action.GLOBAL_BUTTON"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-nez v0, :cond_12
    return-void

    :cond_12
    const-string v0, "android.intent.extra.KEY_EVENT"
    invoke-virtual {p2, v0}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v0
    instance-of v1, v0, Landroid/view/KeyEvent;
    if-nez v1, :cond_1d
    return-void

    :cond_1d
    check-cast v0, Landroid/view/KeyEvent;
    invoke-virtual {v0}, Landroid/view/KeyEvent;->getAction()I
    move-result v1
    if-nez v1, :cond_47
    invoke-virtual {v0}, Landroid/view/KeyEvent;->getRepeatCount()I
    move-result v1
    if-eqz v1, :cond_2c
    goto :cond_47

    :cond_2c
    invoke-virtual {v0}, Landroid/view/KeyEvent;->getKeyCode()I
    move-result v0
    const/16 v1, 0xaa
    if-ne v0, v1, :cond_settings

    const-string v0, "com.fenyx.jtv"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :cond_settings
    const/16 v1, 0xb0
    if-ne v0, v1, :cond_switch

    const-string v0, "com.android.tv.settings"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :cond_switch
    packed-switch v0, :pswitch_data_48
    return-void

    :pswitch_f5
    const-string v0, "com.sahil.btshortcut"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :pswitch_38
    invoke-static {p1}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchNetflix(Landroid/content/Context;)V
    return-void

    :pswitch_3c
    const-string v0, "in.startv.hotstar"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :pswitch_40
    const-string v0, "com.jio.media.stb.ondemand"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :pswitch_44
    invoke-static {p1}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchYouTube(Landroid/content/Context;)V
    return-void

    :pswitch_f11
    const-string v0, "com.amazon.amazonvideo.livingroom"
    invoke-static {p1, v0}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchPackage(Landroid/content/Context;Ljava/lang/String;)Z
    return-void

    :pswitch_f12
    invoke-static {p1}, Lcom/jiofix/btaudio/GlobalKeyReceiver;->launchAllApps(Landroid/content/Context;)V

    :cond_47
    :goto_47
    return-void

    nop
    :pswitch_data_48
    .packed-switch 0x87
        :pswitch_f5
        :cond_47
        :pswitch_38
        :pswitch_3c
        :pswitch_40
        :pswitch_44
        :pswitch_f11
        :pswitch_f12
    .end packed-switch
.end method
