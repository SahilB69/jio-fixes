.class public Lcom/jiofix/btaudio/FireTvRemoteController;
.super Ljava/lang/Object;

.field private static final TAG:Ljava/lang/String; = "FireTvRemoteCtrl"

.field private static final PREFS_NAME:Ljava/lang/String; = "firetv_remote_prefs"

.field private static final KEY_IR_TABLE_HEX:Ljava/lang/String; = "ir_table_hex"

.field private static final KEY_LAST_MAC:Ljava/lang/String; = "last_ftv_mac"

.field private static final SVC_KEYMAP:Ljava/util/UUID;

.field private static final CHAR_CONTROL:Ljava/util/UUID;

.field private appliedMode:I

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

.field private savedIrTable:[B

.method static constructor <clinit>()V
    .locals 1
    const-string v0, "fe151500-5e8d-11e6-8b77-86f30ca893d3"
    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
    move-result-object v0
    sput-object v0, Lcom/jiofix/btaudio/FireTvRemoteController;->SVC_KEYMAP:Ljava/util/UUID;

    const-string v0, "fe151502-5e8d-11e6-8b77-86f30ca893d3"
    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
    move-result-object v0
    sput-object v0, Lcom/jiofix/btaudio/FireTvRemoteController;->CHAR_CONTROL:Ljava/util/UUID;
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/os/Handler;)V
    .locals 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    iput-object p2, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->handler:Landroid/os/Handler;
    const/4 v0, -0x1
    iput v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->appliedMode:I
    iput v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlightMode:I
    new-instance v0, Lcom/jiofix/btaudio/FireTvRemoteController$1;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/FireTvRemoteController$1;-><init>(Lcom/jiofix/btaudio/FireTvRemoteController;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattCallback:Landroid/bluetooth/BluetoothGattCallback;
    return-void
.end method

.method static synthetic access$000(Lcom/jiofix/btaudio/FireTvRemoteController;)Landroid/os/Handler;
    .locals 1
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->handler:Landroid/os/Handler;
    return-object v0
.end method

.method static synthetic access$100(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;II)V
    .locals 0
    invoke-direct {p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController;->onGattConnectionState(Landroid/bluetooth/BluetoothGatt;II)V
    return-void
.end method

.method static synthetic access$200(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;I)V
    .locals 0
    invoke-direct {p0, p1, p2}, Lcom/jiofix/btaudio/FireTvRemoteController;->onGattServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    return-void
.end method

.method static synthetic access$300(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 0
    invoke-direct {p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController;->onGattCharRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    return-void
.end method

.method static synthetic access$400(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 0
    invoke-direct {p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController;->onGattCharWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    return-void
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
    :goto_e
    if-ge v1, v2, :cond_2c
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
    goto :goto_e

    :cond_2c
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private static hexToBytes(Ljava/lang/String;)[B
    .locals 5
    if-eqz p0, :cond_25
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    const/16 v1, 0x20
    if-eq v0, v1, :cond_b

    :cond_25
    const/4 v0, 0x0
    return-object v0

    :cond_b
    const/16 v0, 0x10
    new-array v1, v0, [B
    const/4 v2, 0x0
    :goto_10
    if-ge v2, v0, :cond_24
    mul-int/lit8 v3, v2, 0x2
    add-int/lit8 v4, v3, 0x2
    invoke-virtual {p0, v3, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v3
    const/16 v4, 0x10
    invoke-static {v3, v4}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I
    move-result v3
    int-to-byte v3, v3
    aput-byte v3, v1, v2
    add-int/lit8 v2, v2, 0x1
    goto :goto_10

    :cond_24
    return-object v1
.end method

.method private static isSpecialTable([B)Z
    .locals 6
    const/4 v0, 0x1
    if-eqz p0, :cond_21
    array-length v1, p0
    const/16 v2, 0x10
    if-eq v1, v2, :cond_8

    :cond_21
    return v0

    :cond_8
    const/4 v1, 0x1
    const/4 v2, 0x1
    const/4 v3, 0x0
    :goto_b
    const/16 v4, 0x10
    if-ge v3, v4, :cond_1e
    aget-byte v4, p0, v3
    if-eqz v4, :cond_15
    const/4 v1, 0x0

    :cond_15
    and-int/lit16 v4, v4, 0xff
    const/16 v5, 0xff
    if-eq v4, v5, :cond_1c
    const/4 v2, 0x0

    :cond_1c
    add-int/lit8 v3, v3, 0x1
    goto :goto_b

    :cond_1e
    if-nez v1, :cond_23
    if-eqz v2, :cond_25

    :cond_23
    return v0

    :cond_25
    const/4 v0, 0x0
    return v0
.end method

.method private closeGatt()V
    .locals 2
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattReady:Z
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlight:Z
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v1, :cond_14
    :try_start_d
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGatt;->disconnect()V
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGatt;->close()V
    :try_end_13
    .catch Ljava/lang/Throwable; {:try_start_d .. :try_end_13} :catch_13

    :catch_13
    iput-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;

    :cond_14
    return-void
.end method

.method public isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    .locals 4

    const/4 v0, 0x0
    if-nez p1, :cond_4
    return v0

    :cond_4
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getType()I
    move-result v1
    const/4 v2, 0x1
    if-ne v1, v2, :cond_c
    return v0

    :cond_c
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getBluetoothClass()Landroid/bluetooth/BluetoothClass;
    move-result-object v1
    if-eqz v1, :cond_1c
    invoke-virtual {v1}, Landroid/bluetooth/BluetoothClass;->getMajorDeviceClass()I
    move-result v1
    const/16 v3, 0x400
    if-ne v1, v3, :cond_1c
    return v0

    :cond_1c
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->knownMac:Ljava/lang/String;
    if-eqz v1, :cond_2c
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :cond_2c
    return v2

    :cond_2c
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
    move-result-object v1
    if-nez v1, :cond_33
    return v0

    :cond_33
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;
    invoke-virtual {v1, v3}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;
    move-result-object v1

    const-string v3, "AR"
    invoke-virtual {v1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-nez v3, :cond_5a

    const-string v3, "AMAZON"
    invoke-virtual {v1, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v3
    if-nez v3, :cond_5a

    const-string v3, "FIRE TV"
    invoke-virtual {v1, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v3
    if-nez v3, :cond_5a

    const-string v3, "ALEXA"
    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-eqz v3, :cond_59

    goto :cond_5a

    :cond_59
    return v0

    :cond_5a
    return v2
.end method

.method private findCandidateDevice()Landroid/bluetooth/BluetoothDevice;
    .locals 6
    invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
    move-result-object v0
    const/4 v1, 0x0
    if-nez v0, :cond_8
    return-object v1

    :cond_8
    iget-object v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->knownMac:Ljava/lang/String;
    if-eqz v2, :cond_1a
    :try_start_c
    invoke-virtual {v0, v2}, Landroid/bluetooth/BluetoothAdapter;->getRemoteDevice(Ljava/lang/String;)Landroid/bluetooth/BluetoothDevice;
    move-result-object v2
    if-eqz v2, :cond_1a
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getBondState()I
    move-result v3
    const/16 v4, 0xc
    if-ne v3, v4, :cond_1a
    invoke-virtual {p0, v2}, Lcom/jiofix/btaudio/FireTvRemoteController;->isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    move-result v3
    if-eqz v3, :cond_1a
    return-object v2
    :try_end_19
    .catch Ljava/lang/Throwable; {:try_start_c .. :try_end_19} :catch_1a

    :catch_1a
    :cond_1a
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->getBondedDevices()Ljava/util/Set;
    move-result-object v0
    if-nez v0, :cond_21
    return-object v1

    :cond_21
    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;
    move-result-object v0
    :cond_25
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :cond_66
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/bluetooth/BluetoothDevice;
    invoke-virtual {p0, v2}, Lcom/jiofix/btaudio/FireTvRemoteController;->isCandidateDevice(Landroid/bluetooth/BluetoothDevice;)Z
    move-result v3
    if-eqz v3, :cond_25
    return-object v2

    :cond_66
    return-object v1
.end method

.method private ensureGatt()Z
    .locals 5
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattReady:Z
    const/4 v1, 0x1
    if-eqz v0, :cond_e
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v0, :cond_e
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    if-eqz v0, :cond_e
    return v1

    :cond_e
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
    const/4 v2, 0x0
    if-eqz v0, :cond_14
    return v2

    :cond_14
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->findCandidateDevice()Landroid/bluetooth/BluetoothDevice;
    move-result-object v0
    if-nez v0, :cond_1b
    return v2

    :cond_1b
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    iput-boolean v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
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
    const-string v3, "FireTvRemoteCtrl"
    invoke-static {v3, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :try_start_47
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    iget-object v4, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattCallback:Landroid/bluetooth/BluetoothGattCallback;
    const/4 v3, 0x2
    invoke-virtual {v0, v1, v2, v4, v3}, Landroid/bluetooth/BluetoothDevice;->connectGatt(Landroid/content/Context;ZLandroid/bluetooth/BluetoothGattCallback;I)Landroid/bluetooth/BluetoothGatt;
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-nez v0, :cond_58
    iput-boolean v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
    :try_end_58
    .catch Ljava/lang/Throwable; {:try_start_47 .. :try_end_58} :catch_59

    :cond_58
    goto :goto_62

    :catch_59
    move-exception v0
    iput-boolean v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
    const-string v1, "FireTvRemoteCtrl"
    const-string v3, "connectGatt failed"
    invoke-static {v1, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_62
    return v2
.end method

.method private onGattConnectionState(Landroid/bluetooth/BluetoothGatt;II)V
    .locals 3
    const-string v0, "FireTvRemoteCtrl"
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "onConnectionStateChange status="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v2, " newState="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-nez p2, :cond_2a
    const/4 v1, 0x2
    if-ne p3, v1, :cond_2a
    if-eqz p1, :cond_2a
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothGatt;->discoverServices()Z
    return-void

    :cond_2a
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    return-void
.end method

.method private onGattServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    .locals 3
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->connecting:Z
    const-string v0, "FireTvRemoteCtrl"
    if-nez p2, :cond_4c
    if-nez p1, :cond_a

    :cond_4c
    const-string v1, "Service discovery failed"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    return-void

    :cond_a
    sget-object v1, Lcom/jiofix/btaudio/FireTvRemoteController;->SVC_KEYMAP:Ljava/util/UUID;
    invoke-virtual {p1, v1}, Landroid/bluetooth/BluetoothGatt;->getService(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattService;
    move-result-object v1
    if-nez v1, :cond_1a
    const-string v1, "KeyMap service fe151500 not found on device"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    return-void

    :cond_1a
    sget-object v2, Lcom/jiofix/btaudio/FireTvRemoteController;->CHAR_CONTROL:Ljava/util/UUID;
    invoke-virtual {v1, v2}, Landroid/bluetooth/BluetoothGattService;->getCharacteristic(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattCharacteristic;
    move-result-object v1
    if-nez v1, :cond_2a
    const-string v1, "Control char fe151502 not found"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    return-void

    :cond_2a
    iput-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothGatt;->getDevice()Landroid/bluetooth/BluetoothDevice;
    move-result-object v2
    if-eqz v2, :cond_3a
    invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
    move-result-object v2
    invoke-direct {p0, v2}, Lcom/jiofix/btaudio/FireTvRemoteController;->saveKnownMac(Ljava/lang/String;)V

    :cond_3a
    const-string v2, "Found KeyMap fe151502; reading stored table IDs..."
    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-virtual {p1, v1}, Landroid/bluetooth/BluetoothGatt;->readCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z
    move-result v1
    if-nez v1, :cond_4b
    const/4 v1, 0x1
    iput-boolean v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattReady:Z
    invoke-virtual {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->maybeApply()V

    :cond_4b
    return-void
.end method

.method private onGattCharRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 7
    const-string v0, "FireTvRemoteCtrl"
    const/4 v1, 0x1
    if-nez p3, :cond_6c
    if-eqz p2, :cond_6c

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getValue()[B
    move-result-object v2
    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "readControl status=0 raw="
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {v2}, Lcom/jiofix/btaudio/FireTvRemoteController;->bytesToHex([B)Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    invoke-static {v0, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-eqz v2, :cond_6c
    array-length v3, v2
    if-lt v3, v1, :cond_6c
    const/4 v3, 0x0
    aget-byte v4, v2, v3
    and-int/lit8 v4, v4, 0x7f
    mul-int/lit8 v5, v4, 0x10
    add-int/lit8 v5, v5, 0x1
    array-length v6, v2
    if-lt v6, v5, :cond_6c

    const/4 v5, 0x0
    :goto_35
    if-ge v5, v4, :cond_6c
    mul-int/lit8 v6, v5, 0x10
    add-int/lit8 v6, v6, 0x1
    add-int/lit8 v3, v6, 0x10
    invoke-static {v2, v6, v3}, Ljava/util/Arrays;->copyOfRange([BII)[B
    move-result-object v3
    invoke-static {v3}, Lcom/jiofix/btaudio/FireTvRemoteController;->isSpecialTable([B)Z
    move-result v6
    if-nez v6, :cond_69
    invoke-direct {p0, v3}, Lcom/jiofix/btaudio/FireTvRemoteController;->saveIrTable([B)V
    const/4 v4, 0x0
    aget-byte v4, v2, v4
    and-int/lit16 v4, v4, 0x80
    if-eqz v4, :cond_read_bt
    const/4 v4, 0x0
    goto :goto_read_mode

    :cond_read_bt
    const/4 v4, 0x1

    :goto_read_mode
    iput v4, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->appliedMode:I
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "Saved Fire TV IR table UUID: "
    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {v3}, Lcom/jiofix/btaudio/FireTvRemoteController;->bytesToHex([B)Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    goto :goto_6c

    :cond_69
    add-int/lit8 v5, v5, 0x1
    goto :goto_35

    :cond_6c
    :goto_6c
    iput-boolean v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gattReady:Z
    invoke-virtual {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->maybeApply()V
    return-void
.end method

.method private onGattCharWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 3
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlight:Z
    const-string v0, "FireTvRemoteCtrl"
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "writeControl status="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v2, " mode="
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlightMode:I
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    if-nez p3, :cond_28
    iget v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlightMode:I
    iput v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->appliedMode:I
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->syncIrActiveSetting()V

    :cond_28
    invoke-virtual {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->maybeApply()V
    return-void
.end method

.method private syncIrActiveSetting()V
    .locals 4
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->desiredBtMode:Z
    if-nez v0, :cond_false
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->savedIrTable:[B
    if-eqz v0, :cond_false
    const/4 v0, 0x1
    goto :goto_put

    :cond_false
    const/4 v0, 0x0

    :goto_put
    :try_start_0
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    invoke-virtual {v1}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    const-string v2, "jiofix_ftv_ir_active"
    invoke-static {v1, v2, v0}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0
    goto :goto_done

    :catch_0
    move-exception v1
    const-string v2, "FireTvRemoteCtrl"
    const-string v3, "syncIrActiveSetting failed"
    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_done
    return-void
.end method

.method private saveIrTable([B)V
    .locals 3
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->savedIrTable:[B
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    const-string v1, "firetv_remote_prefs"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "ir_table_hex"
    invoke-static {p1}, Lcom/jiofix/btaudio/FireTvRemoteController;->bytesToHex([B)Ljava/lang/String;
    move-result-object v2
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->syncIrActiveSetting()V
    return-void
.end method

.method private saveKnownMac(Ljava/lang/String;)V
    .locals 3
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->knownMac:Ljava/lang/String;
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    const-string v1, "firetv_remote_prefs"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "last_ftv_mac"
    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    return-void
.end method

.method public debugCmd(Ljava/lang/String;)V
    .locals 3
    const-string v0, "FireTvRemoteCtrl"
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
    if-eqz v0, :cond_22
    const/4 v0, 0x1
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->setBtAudioActive(Z)V
    return-void

    :cond_22
    const-string v0, "ir"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_30
    const/4 v0, 0x0
    invoke-virtual {p0, v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->setBtAudioActive(Z)V
    return-void

    :cond_30
    const-string v0, "read"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_46
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->ensureGatt()Z
    move-result v0
    if-eqz v0, :cond_46
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-virtual {v0, v1}, Landroid/bluetooth/BluetoothGatt;->readCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z

    :cond_46
    return-void
.end method

.method public destroy()V
    .locals 1
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->desiredBtMode:Z
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->syncIrActiveSetting()V
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V
    return-void
.end method

.method public init()V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->context:Landroid/content/Context;
    const-string v1, "firetv_remote_prefs"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "last_ftv_mac"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    iput-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->knownMac:Ljava/lang/String;
    const-string v1, "ir_table_hex"
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->hexToBytes(Ljava/lang/String;)[B
    move-result-object v0
    iput-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->savedIrTable:[B
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->syncIrActiveSetting()V
    return-void
.end method

.method public maybeApply()V
    .locals 7
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_66
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlight:Z
    if-nez v0, :cond_66

    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->desiredBtMode:Z
    iget v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->appliedMode:I
    if-ne v0, v1, :cond_need_apply
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    if-eqz v1, :cond_66
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->closeGatt()V

    :cond_66_early
    return-void

    :cond_need_apply

    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->ensureGatt()Z
    move-result v1
    if-nez v1, :cond_15
    return-void

    :cond_15
    const-string v1, "FireTvRemoteCtrl"
    const/16 v2, 0x12
    new-array v2, v2, [B
    const/4 v3, 0x0
    const/4 v4, 0x1
    aput-byte v4, v2, v3

    if-eqz v0, :cond_28
    const-string v3, "Switching Fire TV remote to BLE HID volume mode (NULL_ID_0)"
    invoke-static {v1, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    goto :goto_47

    :cond_28
    iget-object v5, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->savedIrTable:[B
    if-nez v5, :cond_35
    const-string v4, "No saved Fire TV IR table; keeping BLE mode"
    invoke-static {v1, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    iput v3, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->appliedMode:I
    return-void

    :cond_35
    const-string v6, "Restoring Fire TV remote IR table mode"
    invoke-static {v1, v6}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    const/16 v6, 0x10
    invoke-static {v5, v3, v2, v4, v6}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    :goto_47
    iput-boolean v4, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlight:Z
    iput v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlightMode:I
    iget-object v3, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->controlChar:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-virtual {v3, v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->setValue([B)Z
    const/4 v4, 0x2
    invoke-virtual {v3, v4}, Landroid/bluetooth/BluetoothGattCharacteristic;->setWriteType(I)V
    iget-object v4, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-virtual {v4, v3}, Landroid/bluetooth/BluetoothGatt;->writeCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z
    move-result v3
    if-nez v3, :cond_66
    const/4 v3, 0x0
    iput-boolean v3, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->inFlight:Z
    const-string v3, "writeCharacteristic returned false"
    invoke-static {v1, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_66
    return-void
.end method

.method public onRemoteHint()V
    .locals 1
    iget-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->hasDesiredMode:Z
    if-eqz v0, :cond_7
    invoke-virtual {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->maybeApply()V

    :cond_7
    return-void
.end method

.method public setBtAudioActive(Z)V
    .locals 1
    iput-boolean p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->desiredBtMode:Z
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController;->hasDesiredMode:Z
    invoke-direct {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->syncIrActiveSetting()V
    invoke-virtual {p0}, Lcom/jiofix/btaudio/FireTvRemoteController;->maybeApply()V
    return-void
.end method
