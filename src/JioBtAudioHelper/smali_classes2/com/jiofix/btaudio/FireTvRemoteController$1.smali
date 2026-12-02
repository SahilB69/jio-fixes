.class Lcom/jiofix/btaudio/FireTvRemoteController$1;
.super Landroid/bluetooth/BluetoothGattCallback;

.field final synthetic this$0:Lcom/jiofix/btaudio/FireTvRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/FireTvRemoteController;)V
    .locals 0
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    invoke-direct {p0}, Landroid/bluetooth/BluetoothGattCallback;-><init>()V
    return-void
.end method

.method public onCharacteristicRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    invoke-static {v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$000(Lcom/jiofix/btaudio/FireTvRemoteController;)Landroid/os/Handler;
    move-result-object v1
    new-instance v2, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;
    invoke-direct {v2, p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;-><init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onCharacteristicWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    invoke-static {v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$000(Lcom/jiofix/btaudio/FireTvRemoteController;)Landroid/os/Handler;
    move-result-object v1
    new-instance v2, Lcom/jiofix/btaudio/FireTvRemoteController$1$4;
    invoke-direct {v2, p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController$1$4;-><init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onConnectionStateChange(Landroid/bluetooth/BluetoothGatt;II)V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    invoke-static {v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$000(Lcom/jiofix/btaudio/FireTvRemoteController;)Landroid/os/Handler;
    move-result-object v1
    new-instance v2, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;
    invoke-direct {v2, p0, p1, p2, p3}, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;-><init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;II)V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    .locals 3
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    invoke-static {v0}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$000(Lcom/jiofix/btaudio/FireTvRemoteController;)Landroid/os/Handler;
    move-result-object v1
    new-instance v2, Lcom/jiofix/btaudio/FireTvRemoteController$1$2;
    invoke-direct {v2, p0, p1, p2}, Lcom/jiofix/btaudio/FireTvRemoteController$1$2;-><init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;I)V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method
