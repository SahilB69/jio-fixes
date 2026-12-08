.class public Lcom/jiofix/btaudio/BtAudioService;
.super Landroid/app/Service;

.field private static final ACTION_BATTERY_LEVEL_CHANGED:Ljava/lang/String; = "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED"

.field public static final ACTION_TEST_BANNER:Ljava/lang/String; = "com.jiofix.btaudio.ACTION_TEST_BANNER"

.field private static final CHANNEL_ID:Ljava/lang/String; = "bt_audio_helper"

.field private static final EXTRA_BATTERY_LEVEL:Ljava/lang/String; = "android.bluetooth.device.extra.BATTERY_LEVEL"

.field private static final TAG:Ljava/lang/String; = "BtAudioService"

.field a2dpProxy:Landroid/bluetooth/BluetoothProfile;

.field private a2dpRequested:Z

.field private activeBannerMac:Ljava/lang/String;

.field private final batteryLevels:Ljava/util/HashMap;

.field private btAdapter:Landroid/bluetooth/BluetoothAdapter;

.field private final connectedA2dpMacs:Ljava/util/HashSet;

.field private handler:Landroid/os/Handler;

.field private volatile lastWarmMs:J

.field private overlay:Lcom/jiofix/btaudio/BtBannerOverlay;

.field private pendingBannerRunnable:Ljava/lang/Runnable;

.field private profileListener:Landroid/bluetooth/BluetoothProfile$ServiceListener;

.field private receiver:Landroid/content/BroadcastReceiver;

.field private receiverRegistered:Z

.field private omniController:Lcom/jiofix/btaudio/OmniRemoteController;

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

.method private static isJioRemoteName(Ljava/lang/String;)Z
    .registers 3
    const/4 v0, 0x0
    if-nez p0, :cond_nonnull
    return v0

    :cond_nonnull
    const-string v1, "KMSWand"
    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :cond_match

    const-string v1, "Smart_RCU"
    invoke-virtual {v1, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :cond_match

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;
    invoke-virtual {p0, v1}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;
    move-result-object v1
    const-string p0, "JIO"
    invoke-virtual {v1, p0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :cond_match
    return v0

    :cond_match
    const/4 v0, 0x1
    return v0
.end method

.method private hasBondedJioRemote()Z
    .registers 5
    const/4 v0, 0x0
    :try_start_bonded
    invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
    move-result-object v1
    if-eqz v1, :cond_done
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothAdapter;->getBondedDevices()Ljava/util/Set;
    move-result-object v1
    if-eqz v1, :cond_done
    invoke-interface {v1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;
    move-result-object v1

    :goto_next
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :cond_done
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothDevice;
    if-eqz v2, :goto_next
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Lcom/jiofix/btaudio/BtAudioService;->isJioRemoteName(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :goto_next
    const/4 v0, 0x1
    return v0
    :try_end_bonded
    .catch Ljava/lang/Throwable; {:try_start_bonded .. :try_end_bonded} :catch_bonded

    :catch_bonded
    :cond_done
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
    const-string v1, "com.jiofix.btaudio.ACTION_WARM_A2DP"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_warm_next
    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->warmA2dp()V
    return-void

    :cond_warm_next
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
    const-string v1, "com.jiofix.btaudio.ACTION_OMNI_CMD"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_omni_next
    const-string v1, "cmd"
    invoke-virtual {p1, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v2, :cond_omni_done
    if-eqz v1, :cond_omni_done
    invoke-virtual {v2, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->debugCmd(Ljava/lang/String;)V

    :cond_omni_done
    return-void

    :cond_omni_next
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
    const/4 v4, 0x0
    iput-object v4, p0, Lcom/jiofix/btaudio/BtAudioService;->activeBannerMac:Ljava/lang/String;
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
    const-string v2, "android.bluetooth.device.extra.BATTERY_LEVEL"
    const/4 v3, -0x1
    invoke-virtual {p1, v2, v3}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
    move-result v2
    if-eqz v1, :cond_50
    if-gez v2, :cond_have_bat
    invoke-direct {p0, v1}, Lcom/jiofix/btaudio/BtAudioService;->getBatteryLevelSafe(Landroid/bluetooth/BluetoothDevice;)I
    move-result v2

    :cond_have_bat
    if-ltz v2, :cond_50
    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->batteryLevels:Ljava/util/HashMap;
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :cond_50
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v4
    invoke-virtual {v3, v1, v4}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    if-eqz v3, :cond_50
    invoke-virtual {v3}, Lcom/jiofix/btaudio/BtBannerOverlay;->isShowing()Z
    move-result v4
    if-eqz v4, :cond_50
    iget-object v4, p0, Lcom/jiofix/btaudio/BtAudioService;->activeBannerMac:Ljava/lang/String;
    invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_50
    invoke-virtual {v3, v2}, Lcom/jiofix/btaudio/BtBannerOverlay;->updateConnectedBattery(I)Z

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

    invoke-virtual {p1, v2}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v0
    check-cast v0, Landroid/bluetooth/BluetoothDevice;
    if-nez v0, :cond_check_hid_dev

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v1, :cond_omni_hint
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->onRemoteHint()V

    :cond_omni_hint
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v1, :cond_6a
    invoke-virtual {v1}, Lcom/jiofix/btaudio/OmniRemoteController;->onRemoteHint()V
    return-void

    :cond_check_hid_dev
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Lcom/jiofix/btaudio/BtAudioService;->isJioRemoteName(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :cond_check_omni_dev

    :cond_jio_hint
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v1, :cond_6a
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->init()V
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->onRemoteHint()V
    return-void

    :cond_check_omni_dev
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v1, :cond_6a
    invoke-virtual {v1, v0}, Lcom/jiofix/btaudio/OmniRemoteController;->isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    move-result v3
    if-eqz v3, :cond_6a
    invoke-virtual {v1}, Lcom/jiofix/btaudio/OmniRemoteController;->onRemoteHint()V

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

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v1, :cond_omni_a2dp_on
    invoke-virtual {v1, v3}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V

    :cond_omni_a2dp_on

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

    const/4 v4, 0x0
    if-eqz v2, :cond_disc_check_prev
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    if-eqz v3, :cond_disc_check_prev
    iget-object v4, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v4, v3}, Ljava/util/HashSet;->remove(Ljava/lang/Object;)Z
    move-result v4
    iget-object v5, p0, Lcom/jiofix/btaudio/BtAudioService;->batteryLevels:Ljava/util/HashMap;
    invoke-virtual {v5, v3}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    :cond_disc_check_prev
    if-nez v4, :cond_disc_confirmed
    const/4 v3, 0x2
    if-eq v1, v3, :cond_disc_confirmed
    const/4 v3, 0x3
    if-ne v1, v3, :cond_f2

    :cond_disc_confirmed
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->pendingBannerRunnable:Ljava/lang/Runnable;
    if-eqz v1, :cond_cancel_done
    iget-object v3, p0, Lcom/jiofix/btaudio/BtAudioService;->handler:Landroid/os/Handler;
    if-eqz v3, :cond_cancel_clear
    invoke-virtual {v3, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    :cond_cancel_clear
    const/4 v1, 0x0
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->pendingBannerRunnable:Ljava/lang/Runnable;

    :cond_cancel_done
    const/4 v1, 0x0
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->activeBannerMac:Ljava/lang/String;
    if-eqz v2, :cond_df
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

    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v1, :cond_f2
    invoke-virtual {v1, v3}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V

    :cond_f2
    :goto_f2
    return-void
.end method

.method private ensureA2dpProxy()V
    .registers 4

    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v0, :cond_reset
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z
    move-result v1
    if-nez v1, :cond_check

    :cond_reset
    const/4 v1, 0x0
    iput-boolean v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z
    return-void

    :cond_check
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    if-nez v1, :cond_done
    iget-boolean v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z
    if-nez v1, :cond_done
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->profileListener:Landroid/bluetooth/BluetoothProfile$ServiceListener;
    if-nez v1, :cond_bind
    new-instance v1, Lcom/jiofix/btaudio/BtAudioService$2;
    invoke-direct {v1, p0}, Lcom/jiofix/btaudio/BtAudioService$2;-><init>(Lcom/jiofix/btaudio/BtAudioService;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->profileListener:Landroid/bluetooth/BluetoothProfile$ServiceListener;

    :cond_bind
    const/4 v2, 0x2
    invoke-virtual {v0, p0, v1, v2}, Landroid/bluetooth/BluetoothAdapter;->getProfileProxy(Landroid/content/Context;Landroid/bluetooth/BluetoothProfile$ServiceListener;I)Z
    move-result v1
    iput-boolean v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z

    :cond_done
    return-void
.end method

.method public onA2dpProxyConnected(Landroid/bluetooth/BluetoothProfile;)V
    .registers 6
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    if-eqz v0, :cond_set_proxy
    if-eq v0, p1, :cond_set_proxy
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v1, :cond_set_proxy
    const/4 v2, 0x2
    invoke-virtual {v1, v2, v0}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V

    :cond_set_proxy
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
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v2, :cond_omni_proxy_done
    invoke-virtual {v2, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V

    :cond_omni_proxy_done
    return-void
.end method

.method public onA2dpProxyDisconnected()V
    .registers 5
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    const/4 v1, 0x0
    if-eqz v0, :cond_clr_macs
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v2, :cond_clr_proxy
    const/4 v3, 0x2
    invoke-virtual {v2, v3, v0}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V

    :cond_clr_proxy
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;

    :cond_clr_macs
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->connectedA2dpMacs:Ljava/util/HashSet;
    invoke-virtual {v0}, Ljava/util/HashSet;->clear()V
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v0, :cond_disc_omni
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/JioRemoteController;->setBtAudioActive(Z)V

    :cond_disc_omni
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v0, :cond_disc_done
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V

    :cond_disc_done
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
    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->hasBondedJioRemote()Z
    move-result v2
    if-eqz v2, :cond_skip_kehwin
    invoke-virtual {v1}, Lcom/jiofix/btaudio/JioRemoteController;->init()V
    goto :goto_after_kehwin

    :cond_skip_kehwin
    const-string v1, "BtAudioService"
    const-string v2, "No bonded Jio remote; skipping Kehwin init"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :goto_after_kehwin

    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-direct {v1, p0, v0}, Lcom/jiofix/btaudio/OmniRemoteController;-><init>(Landroid/content/Context;Landroid/os/Handler;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-virtual {v1}, Lcom/jiofix/btaudio/OmniRemoteController;->init()V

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
    const-string v2, "com.jiofix.btaudio.ACTION_OMNI_CMD"
    invoke-virtual {v1, v2}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
    invoke-virtual {p0, v0, v1}, Lcom/jiofix/btaudio/BtAudioService;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->receiverRegistered:Z

    invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->ensureA2dpProxy()V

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
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpRequested:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->btAdapter:Landroid/bluetooth/BluetoothAdapter;
    if-eqz v0, :cond_1e
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;
    if-eqz v1, :cond_1e
    const/4 v2, 0x2
    invoke-virtual {v0, v2, v1}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->a2dpProxy:Landroid/bluetooth/BluetoothProfile;

    :cond_1e
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->handler:Landroid/os/Handler;
    if-eqz v0, :cond_handler_cleared
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    :cond_handler_cleared
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    if-eqz v0, :cond_25
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtBannerOverlay;->dismissImmediate()V

    :cond_25
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->remoteController:Lcom/jiofix/btaudio/JioRemoteController;
    if-eqz v0, :cond_2c
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->destroy()V

    :cond_2c
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->omniController:Lcom/jiofix/btaudio/OmniRemoteController;
    if-eqz v0, :cond_omni_destroy
    invoke-virtual {v0}, Lcom/jiofix/btaudio/OmniRemoteController;->destroy()V

    :cond_omni_destroy
    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .registers 5
    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->ensureA2dpProxy()V
    if-eqz p1, :cond_1c

    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object p2
    const-string p3, "com.jiofix.btaudio.ACTION_TEST_BANNER"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p3
    if-nez p3, :cond_18
    const-string p3, "com.jiofix.btaudio.ACTION_IR_CMD"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p3
    if-nez p3, :cond_18
    const-string p3, "com.jiofix.btaudio.ACTION_OMNI_CMD"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p3
    if-nez p3, :cond_18
    const-string p3, "com.jiofix.btaudio.ACTION_WARM_A2DP"
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result p2
    if-eqz p2, :cond_1c

    :cond_18
    invoke-virtual {p0, p1}, Lcom/jiofix/btaudio/BtAudioService;->handleBroadcast(Landroid/content/Intent;)V

    :cond_1c
    const/4 p1, 0x1
    return p1
.end method

.method private warmA2dp()V
    .registers 8
    invoke-direct {p0}, Lcom/jiofix/btaudio/BtAudioService;->isA2dpStillConnected()Z
    move-result v0
    if-nez v0, :cond_bt_on
    return-void

    :cond_bt_on
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v0
    iget-wide v2, p0, Lcom/jiofix/btaudio/BtAudioService;->lastWarmMs:J
    sub-long v2, v0, v2
    const-wide/16 v4, 0xbb8
    cmp-long v6, v2, v4
    if-gez v6, :cond_check_music
    return-void

    :cond_check_music
    const-string v2, "audio"
    invoke-virtual {p0, v2}, Lcom/jiofix/btaudio/BtAudioService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/media/AudioManager;
    if-eqz v2, :cond_go
    invoke-virtual {v2}, Landroid/media/AudioManager;->isMusicActive()Z
    move-result v2
    if-eqz v2, :cond_go
    return-void

    :cond_go
    iput-wide v0, p0, Lcom/jiofix/btaudio/BtAudioService;->lastWarmMs:J
    new-instance v0, Ljava/lang/Thread;
    new-instance v1, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;
    invoke-direct {v1, p0}, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;-><init>(Lcom/jiofix/btaudio/BtAudioService;)V
    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V
    return-void
.end method

.method public showConnectedBannerForDevice(Landroid/bluetooth/BluetoothDevice;)V
    .registers 6
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->pendingBannerRunnable:Ljava/lang/Runnable;
    if-eqz p1, :cond_10

    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v2
    iput-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->activeBannerMac:Ljava/lang/String;
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v0
    invoke-direct {p0, p1}, Lcom/jiofix/btaudio/BtAudioService;->getBatteryLevelSafe(Landroid/bluetooth/BluetoothDevice;)I
    move-result v1
    goto :goto_11

    :cond_10
    iput-object v0, p0, Lcom/jiofix/btaudio/BtAudioService;->activeBannerMac:Ljava/lang/String;
    const/4 v1, -0x1

    :goto_11
    iget-object v2, p0, Lcom/jiofix/btaudio/BtAudioService;->overlay:Lcom/jiofix/btaudio/BtBannerOverlay;
    const/4 v3, 0x1
    invoke-virtual {v2, v0, v3, v1}, Lcom/jiofix/btaudio/BtBannerOverlay;->show(Ljava/lang/String;ZI)V
    return-void
.end method
