.class public Lcom/jiofix/btaudio/BootReceiver;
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
    if-eqz v1, :cond_check_boot

    const-string v1, "android.bluetooth.adapter.extra.STATE"
    const/4 v2, -0x1
    invoke-virtual {p2, v1, v2}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v1
    const/16 v2, 0xc
    if-eq v1, v2, :cond_22
    return-void

    :cond_check_boot
    const-string v1, "android.intent.action.BOOT_COMPLETED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :cond_22

    const-string v1, "android.intent.action.MY_PACKAGE_REPLACED"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_25

    :cond_22
    invoke-static {p1}, Lcom/jiofix/btaudio/BtAudioService;->start(Landroid/content/Context;)V

    :cond_25
    :goto_25
    return-void
.end method
