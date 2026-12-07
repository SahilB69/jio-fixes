.class Lcom/jiofix/btaudio/OmniRemoteController$1;
.super Landroid/bluetooth/BluetoothGattCallback;

.field final synthetic this$0:Lcom/jiofix/btaudio/OmniRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/OmniRemoteController;)V
    .locals 0
    iput-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-direct {p0}, Landroid/bluetooth/BluetoothGattCallback;-><init>()V
    return-void
.end method

.method public onCharacteristicChanged(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;)V
    .locals 8
    const/4 v0, 0x0
    if-eqz p2, :cond_copy
    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getValue()[B
    move-result-object p2
    if-eqz p2, :cond_copy
    array-length v0, p2
    invoke-static {p2, v0}, Ljava/util/Arrays;->copyOf([BI)[B
    move-result-object v0

    :cond_copy
    move-object v7, v0
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-static {v2}, Lcom/jiofix/btaudio/OmniRemoteController;->access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    move-result-object p2
    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    const/4 v3, 0x5
    const/4 v5, 0x0
    const/4 v6, 0x0
    move-object v4, p1
    invoke-direct/range {v1 .. v7}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    invoke-virtual {p2, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onCharacteristicWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 8
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-static {v2}, Lcom/jiofix/btaudio/OmniRemoteController;->access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    move-result-object p2
    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    const/4 v3, 0x4
    const/4 v6, 0x0
    const/4 v7, 0x0
    move-object v4, p1
    move v5, p3
    invoke-direct/range {v1 .. v7}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    invoke-virtual {p2, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onConnectionStateChange(Landroid/bluetooth/BluetoothGatt;II)V
    .locals 8
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-static {v2}, Lcom/jiofix/btaudio/OmniRemoteController;->access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    move-result-object v0
    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    const/4 v3, 0x1
    const/4 v7, 0x0
    move-object v4, p1
    move v5, p2
    move v6, p3
    invoke-direct/range {v1 .. v7}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onDescriptorWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattDescriptor;I)V
    .locals 8
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-static {v2}, Lcom/jiofix/btaudio/OmniRemoteController;->access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    move-result-object p2
    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    const/4 v3, 0x3
    const/4 v6, 0x0
    const/4 v7, 0x0
    move-object v4, p1
    move v5, p3
    invoke-direct/range {v1 .. v7}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    invoke-virtual {p2, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    .locals 8
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$1;->this$0:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-static {v2}, Lcom/jiofix/btaudio/OmniRemoteController;->access$000(Lcom/jiofix/btaudio/OmniRemoteController;)Landroid/os/Handler;
    move-result-object v0
    new-instance v1, Lcom/jiofix/btaudio/OmniRemoteController$Task;
    const/4 v3, 0x2
    const/4 v6, 0x0
    const/4 v7, 0x0
    move-object v4, p1
    move v5, p2
    invoke-direct/range {v1 .. v7}, Lcom/jiofix/btaudio/OmniRemoteController$Task;-><init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method
