.class public Lcom/jiofix/btaudio/OmniRemoteController;
.super Ljava/lang/Object;

.field private static final CHAR_CONTROL:Ljava/util/UUID;

.field private static final DESC_CCCD:Ljava/util/UUID;

.field private static final KEY_LAST_MAC:Ljava/lang/String; = "last_omni_mac"

.field private static final PREFS_NAME:Ljava/lang/String; = "omni_remote_prefs"

.field private static final SVC_OMNI:Ljava/util/UUID;

.field private static final TAG:Ljava/lang/String; = "OmniRemoteCtrl"

.field private appliedMode:I

.field private final closeRunnable:Ljava/lang/Runnable;

.field private connecting:Z

.field private final context:Landroid/content/Context;

.field private controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;

.field private desiredBtMode:Z

.field private gatt:Landroid/bluetooth/BluetoothGatt;

.field private final gattCallback:Landroid/bluetooth/BluetoothGattCallback;

.field private gattReady:Z

.field private final handler:Landroid/os/Handler;

.field private hasDesiredMode:Z

.field private inFlight:Z

.field private inFlightMode:I

.field private knownMac:Ljava/lang/String;

.method static constructor <clinit>()V
    .locals 1
    const-string v0, "c88d51cb-efda-4708-8e72-cd9e79110171"
    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
    move-result-object v0
    sput-object v0, Lcom/jiofix/btaudio/OmniRemoteController;->SVC_OMNI:Ljava/util/UUID;

    const-string v0, "ea3dddca-cee7-4ada-becf-83e1a94d092a"
    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
    move-result-object v0
    sput-object v0, Lcom/jiofix/btaudio/OmniRemoteController;->CHAR_CONTROL:Ljava/util/UUID;

    const-string v0, "00002902-0000-1000-8000-00805f9b34fb"
    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
    move-result-object v0
    sput-object v0, Lcom/jiofix/btaudio/OmniRemoteController;->DESC_CCCD:Ljava/util/UUID;
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/os/Handler;)V
    .locals 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->context:Landroid/content/Context;
    iput-object p2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlightMode:I
    new-instance v0, Lcom/jiofix/btaudio/OmniRemoteController$1;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/OmniRemoteController$1;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattCallback:Landroid/bluetooth/BluetoothGattCallback;
    new-instance v0, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->closeRunnable:Ljava/lang/Runnable;
    return-void
.end method

.method static synthetic access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    .locals 1
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    return-object v0
.end method

.method private static bytesToHex([B)Ljava/lang/String;
    .locals 6
    if-nez p0, :cond_5
    const-string v0, "null"
    return-object v0

    :cond_5
    new-instance v0, Ljava/lang/StringBuilder;
    array-length v1, p0
    mul-int/lit8 v1, v1, 0x2
    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V
    const/4 v1, 0x0
    array-length v2, p0
    :goto_0
    if-ge v1, v2, :cond_done
    aget-byte v3, p0, v1
    and-int/lit16 v3, v3, 0xff
    const/4 v4, 0x1
    new-array v4, v4, [Ljava/lang/Object;
    const/4 v5, 0x0
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v3
    aput-object v3, v4, v5
    const-string v3, "%02X"
    invoke-static {v3, v4}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    add-int/lit8 v1, v1, 0x1
    goto :goto_0

    :cond_done
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private closeGatt()V
    .locals 2
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    if-eqz v0, :cond_nh
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->closeRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    :cond_nh
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattReady:Z
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v1, :cond_ret
    :try_start_0
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGatt;->disconnect()V
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGatt;->close()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;

    :cond_ret
    return-void
.end method

.method private ensureGatt()Z
    .locals 5
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattReady:Z
    const/4 v1, 0x1
    if-eqz v0, :cond_conn
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v0, :cond_conn
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    if-eqz v0, :cond_conn
    return v1

    :cond_conn
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    const/4 v2, 0x0
    if-eqz v0, :cond_find
    return v2

    :cond_find
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->findCandidateDevice()Landroid/bluetooth/BluetoothDevice;
    move-result-object v0
    if-nez v0, :cond_go
    return v2

    :cond_go
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    iput-boolean v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "Connecting GATT to "
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " ("
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, ")"
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const-string v3, "OmniRemoteCtrl"
    invoke-static {v3, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :try_start_0
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->context:Landroid/content/Context;
    iget-object v4, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattCallback:Landroid/bluetooth/BluetoothGattCallback;
    const/4 v3, 0x2
    invoke-virtual {v0, v1, v2, v4, v3}, Landroid/bluetooth/BluetoothDevice;->connectGatt(Landroid/content/Context;ZLandroid/bluetooth/BluetoothGattCallback;I)Landroid/bluetooth/BluetoothGatt;
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-nez v0, :cond_timeout
    iput-boolean v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    goto :goto_ret

    :cond_timeout
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    if-eqz v0, :cond_ok
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->closeRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const-wide/16 v3, 0x1388
    invoke-virtual {v0, v1, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :cond_ok
    goto :goto_ret

    :catch_0
    move-exception v0
    iput-boolean v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    const-string v1, "OmniRemoteCtrl"
    const-string v3, "connectGatt failed"
    invoke-static {v1, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_ret
    return v2
.end method

.method private findCandidateDevice()Landroid/bluetooth/BluetoothDevice;
    .locals 5
    invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
    move-result-object v0
    const/4 v1, 0x0
    if-nez v0, :cond_mac
    return-object v1

    :cond_mac
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->knownMac:Ljava/lang/String;
    if-eqz v2, :cond_bonded
    :try_start_0
    invoke-virtual {v0, v2}, Landroid/bluetooth/BluetoothAdapter;->getRemoteDevice(Ljava/lang/String;)Landroid/bluetooth/BluetoothDevice;
    move-result-object v2
    if-eqz v2, :cond_bonded
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getBondState()I
    move-result v3
    const/16 v4, 0xc
    if-ne v3, v4, :cond_bonded
    invoke-virtual {p0, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    move-result v3
    if-eqz v3, :cond_bonded
    return-object v2
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_bonded
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->getBondedDevices()Ljava/util/Set;
    move-result-object v0
    if-nez v0, :cond_iter
    return-object v1

    :cond_iter
    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;
    move-result-object v0
    :goto_next
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :cond_done
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothDevice;
    invoke-virtual {p0, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    move-result v3
    if-eqz v3, :goto_next
    return-object v2

    :cond_done
    return-object v1
.end method

.method private saveKnownMac(Ljava/lang/String;)V
    .locals 3
    if-nez p1, :cond_go
    return-void

    :cond_go
    iput-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->knownMac:Ljava/lang/String;
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->context:Landroid/content/Context;
    const-string v1, "omni_remote_prefs"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "last_omni_mac"
    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    return-void
.end method

.method private writeBytes([B)Z
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    const/4 v2, 0x0
    if-eqz v0, :cond_ret
    if-nez v1, :cond_go

    :cond_ret
    return v2

    :cond_go
    invoke-virtual {v1, p1}, Landroid/bluetooth/BluetoothGattCharacteristic;->setValue([B)Z
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->setWriteType(I)V
    invoke-virtual {v0, v1}, Landroid/bluetooth/BluetoothGatt;->writeCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z
    move-result v0
    return v0
.end method


# virtual methods
.method public debugCmd(Ljava/lang/String;)V
    .locals 3
    const-string v0, "OmniRemoteCtrl"
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "debugCmd="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-string v0, "bt"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_ir
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    const/4 v0, 0x1
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V
    return-void

    :cond_ir
    const-string v0, "ir"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_query
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    const/4 v0, 0x0
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/OmniRemoteController;->setBtAudioActive(Z)V
    return-void

    :cond_query
    const-string v0, "query"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_ret
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->ensureGatt()Z
    move-result v0
    if-eqz v0, :cond_ret
    const/4 v0, 0x3
    new-array v0, v0, [B
    fill-array-data v0, :array_query
    invoke-direct {p0, v0}, Lcom/jiofix/btaudio/OmniRemoteController;->writeBytes([B)Z

    :cond_ret
    return-void

    :array_query
    .array-data 1
        -0x30t
        0x4at
        0x0t
    .end array-data
.end method

.method public destroy()V
    .locals 0
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void
.end method

.method public handleGattCloseTask()V
    .locals 0
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void
.end method

.method public init()V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->context:Landroid/content/Context;
    const-string v1, "omni_remote_prefs"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "last_omni_mac"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->knownMac:Ljava/lang/String;
    return-void
.end method

.method public isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    .locals 4
    const/4 v0, 0x0
    if-nez p1, :cond_type
    return v0

    :cond_type
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getType()I
    move-result v1
    const/4 v2, 0x1
    if-ne v1, v2, :cond_cls
    return v0

    :cond_cls
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getBluetoothClass()Landroid/bluetooth/BluetoothClass;
    move-result-object v1
    if-eqz v1, :cond_mac
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothClass;->getMajorDeviceClass()I
    move-result v1
    const/16 v3, 0x400
    if-ne v1, v3, :cond_mac
    return v0

    :cond_mac
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->knownMac:Ljava/lang/String;
    if-eqz v1, :cond_name
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :cond_name
    return v2

    :cond_name
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v1
    if-nez v1, :cond_chk
    return v0

    :cond_chk
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;
    invoke-virtual {v1, v3}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;
    move-result-object v1

    const-string v3, "AIRTEL"
    invoke-virtual {v1, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v3
    if-nez v3, :cond_yes

    const-string v3, "OMNI"
    invoke-virtual {v1, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v3
    if-eqz v3, :cond_no

    :cond_yes
    return v2

    :cond_no
    return v0
.end method

.method public maybeApply()V
    .locals 5
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_done
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    if-nez v0, :cond_done

    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->desiredBtMode:Z
    iget v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    if-ne v0, v1, :cond_apply
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v1, :cond_done
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void

    :cond_apply
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->ensureGatt()Z
    move-result v1
    if-nez v1, :cond_go
    return-void

    :cond_go
    const-string v1, "OmniRemoteCtrl"
    const/4 v2, 0x6
    if-eqz v0, :cond_ir
    const-string v3, "Switching Omni/Airtel remote to BT HID volume mode (D0 2F 00 02 01 FE)"
    invoke-static {v1, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    new-array v2, v2, [B
    fill-array-data v2, :array_bt
    goto :goto_send

    :cond_ir
    const-string v3, "Switching Omni/Airtel remote to TV IR volume mode (D0 2F 00 02 01 00)"
    invoke-static {v1, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    new-array v2, v2, [B
    fill-array-data v2, :array_ir

    :goto_send
    const/4 v3, 0x1
    iput-boolean v3, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlightMode:I
    invoke-direct {p0, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->writeBytes([B)Z
    move-result v2
    if-nez v2, :cond_done
    const/4 v2, 0x0
    iput-boolean v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    const-string v2, "writeCharacteristic returned false"
    invoke-static {v1, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_done
    return-void

    :array_bt
    .array-data 1
        -0x30t
        0x2ft
        0x0t
        0x2t
        0x1t
        -0x2t
    .end array-data

    nop

    :array_ir
    .array-data 1
        -0x30t
        0x2ft
        0x0t
        0x2t
        0x1t
        0x0t
    .end array-data
.end method

.method isCurrentGatt(Landroid/bluetooth/BluetoothGatt;)Z
    .locals 1
    if-eqz p1, :cond_false
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-ne p1, v0, :cond_false
    const/4 v0, 0x1
    return v0

    :cond_false
    const/4 v0, 0x0
    return v0
.end method

.method public onGattCharChanged([B)V
    .locals 5
    const-string v0, "OmniRemoteCtrl"
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "notify="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {p1}, Lcom/jiofix/btaudio/OmniRemoteController;->bytesToHex([B)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-eqz p1, :cond_done
    array-length v1, p1
    const/4 v2, 0x6
    if-lt v1, v2, :cond_done
    const/4 v1, 0x0
    aget-byte v2, p1, v1
    const/16 v3, -0x30
    if-ne v2, v3, :cond_done

    const/4 v2, 0x1
    aget-byte v3, p1, v2
    const/16 v4, 0x2f
    if-ne v3, v4, :cond_done

    const/4 v3, 0x5
    aget-byte p1, p1, v3
    if-nez p1, :cond_chk_bt
    iput v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    iput-boolean v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    const-string p1, "Confirmed Omni remote in IR mode"
    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V
    return-void

    :cond_chk_bt
    const/4 v3, -0x2
    if-ne p1, v3, :cond_done
    iput v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    iput-boolean v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    const-string p1, "Confirmed Omni remote in BT mode"
    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V

    :cond_done
    return-void
.end method

.method public onGattCharWrite(I)V
    .locals 3
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlight:Z
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "writeControl status="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, " mode="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlightMode:I
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "OmniRemoteCtrl"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-nez p1, :cond_close_fail
    iget p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->inFlightMode:I
    if-ltz p1, :cond_done
    iput p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->appliedMode:I
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_sched_close
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->desiredBtMode:Z
    if-eq v0, p1, :cond_sched_close
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V
    return-void

    :cond_sched_close
    iget-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    if-eqz p1, :cond_close_fail
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->closeRunnable:Ljava/lang/Runnable;
    invoke-virtual {p1, v0}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const-wide/16 v1, 0x1f4
    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void

    :cond_close_fail
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V

    :cond_done
    return-void
.end method

.method public onGattConnectionState(Landroid/bluetooth/BluetoothGatt;II)V
    .locals 3
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "onConnectionStateChange status="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, " newState="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "OmniRemoteCtrl"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-nez p2, :cond_close
    const/4 v0, 0x2
    if-ne p3, v0, :cond_close
    if-eqz p1, :cond_close
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothGatt;->discoverServices()Z
    return-void

    :cond_close
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void
.end method

.method public onGattDescriptorWrite(I)V
    .locals 3
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "onDescriptorWrite status="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "OmniRemoteCtrl"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-nez p1, :cond_close
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattReady:Z
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V
    return-void

    :cond_close
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void
.end method

.method public onGattServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    .locals 4
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->connecting:Z
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->handler:Landroid/os/Handler;
    if-eqz v0, :cond_nosched
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->closeRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    :cond_nosched
    const-string v0, "OmniRemoteCtrl"
    if-nez p2, :cond_fail
    if-nez p1, :cond_svc

    :cond_fail
    const-string v1, "Service discovery failed"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void

    :cond_svc
    sget-object v1, Lcom/jiofix/btaudio/OmniRemoteController;->SVC_OMNI:Ljava/util/UUID;
    invoke-virtual {p1, v1}, Landroid/bluetooth/BluetoothGatt;->getService(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattService;
    move-result-object v1
    if-nez v1, :cond_char
    const-string v1, "Omni SSU service c88d51cb not found on device"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void

    :cond_char
    sget-object v2, Lcom/jiofix/btaudio/OmniRemoteController;->CHAR_CONTROL:Ljava/util/UUID;
    invoke-virtual {v1, v2}, Landroid/bluetooth/BluetoothGattService;->getCharacteristic(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattCharacteristic;
    move-result-object v1
    if-nez v1, :cond_found
    const-string v1, "Omni SSU char ea3dddca not found"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->closeGatt()V
    return-void

    :cond_found
    iput-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothGatt;->getDevice()Landroid/bluetooth/BluetoothDevice;
    move-result-object v2
    if-eqz v2, :cond_cccd
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v2
    invoke-direct {p0, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->saveKnownMac(Ljava/lang/String;)V

    :cond_cccd
    const/4 v2, 0x1
    invoke-virtual {p1, v1, v2}, Landroid/bluetooth/BluetoothGatt;->setCharacteristicNotification(Landroid/bluetooth/BluetoothGattCharacteristic;Z)Z
    sget-object v3, Lcom/jiofix/btaudio/OmniRemoteController;->DESC_CCCD:Ljava/util/UUID;
    invoke-virtual {v1, v3}, Landroid/bluetooth/BluetoothGattCharacteristic;->getDescriptor(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattDescriptor;
    move-result-object v1
    if-eqz v1, :cond_ready
    sget-object v3, Landroid/bluetooth/BluetoothGattDescriptor;->ENABLE_NOTIFICATION_VALUE:[B
    invoke-virtual {v1, v3}, Landroid/bluetooth/BluetoothGattDescriptor;->setValue([B)Z
    invoke-virtual {p1, v1}, Landroid/bluetooth/BluetoothGatt;->writeDescriptor(Landroid/bluetooth/BluetoothGattDescriptor;)Z
    move-result v1
    if-eqz v1, :cond_ready
    const-string v1, "Found Omni SSU ea3dddca; enabling notifications..."
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void

    :cond_ready
    iput-boolean v2, p0, Lcom/jiofix/btaudio/OmniRemoteController;->gattReady:Z
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V
    return-void
.end method

.method public onRemoteHint()V
    .locals 1
    iget-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_done
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V

    :cond_done
    return-void
.end method

.method public setBtAudioActive(Z)V
    .locals 1
    iput-boolean p1, p0, Lcom/jiofix/btaudio/OmniRemoteController;->desiredBtMode:Z
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/OmniRemoteController;->hasDesiredMode:Z
    invoke-virtual {p0}, Lcom/jiofix/btaudio/OmniRemoteController;->maybeApply()V
    return-void
.end method
