.class public Lcom/jiofix/btaudio/JioRemoteController;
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
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-eqz v0, :cond_init_go
    return-void

    :cond_init_go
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
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController;->kwManager:Lcom/kehwin/irsetupsdk/manager/KwManager;
    if-nez v0, :cond_has_kw
    return-void

    :cond_has_kw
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
