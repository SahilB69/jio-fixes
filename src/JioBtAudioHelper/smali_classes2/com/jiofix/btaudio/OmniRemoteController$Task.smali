.class Lcom/jiofix/btaudio/OmniRemoteController$Task;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final arg1:I

.field private final arg2:I

.field private final bytes:[B

.field private final ctrl:Lcom/jiofix/btaudio/OmniRemoteController;

.field private final gatt:Landroid/bluetooth/BluetoothGatt;

.field private final kind:I

.method constructor <init>(Lcom/jiofix/btaudio/OmniRemoteController;)V
    .locals 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    const/4 v0, 0x0
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->kind:I
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->gatt:Landroid/bluetooth/BluetoothGatt;
    const/4 v0, 0x0
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    iput v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg2:I
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->bytes:[B
    return-void
.end method

.method constructor <init>(Lcom/jiofix/btaudio/OmniRemoteController;ILandroid/bluetooth/BluetoothGatt;II[B)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iput p2, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->kind:I
    iput-object p3, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->gatt:Landroid/bluetooth/BluetoothGatt;
    iput p4, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    iput p5, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg2:I
    iput-object p6, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->bytes:[B
    return-void
.end method

.method public run()V
    .locals 4
    iget v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->kind:I
    if-eqz v0, :cond_dispatch
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget-object v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-virtual {v1, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->isCurrentGatt(Landroid/bluetooth/BluetoothGatt;)Z
    move-result v1
    if-nez v1, :cond_dispatch
    return-void

    :cond_dispatch
    packed-switch v0, :pswitch_data_0
    return-void

    :pswitch_0
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/OmniRemoteController;->handleGattCloseTask()V
    return-void

    :pswitch_1
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->gatt:Landroid/bluetooth/BluetoothGatt;
    iget v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    iget v3, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg2:I
    invoke-virtual {v0, v1, v2, v3}, Lcom/jiofix/btaudio/OmniRemoteController;->onGattConnectionState(Landroid/bluetooth/BluetoothGatt;II)V
    return-void

    :pswitch_2
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->gatt:Landroid/bluetooth/BluetoothGatt;
    iget v2, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    invoke-virtual {v0, v1, v2}, Lcom/jiofix/btaudio/OmniRemoteController;->onGattServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    return-void

    :pswitch_3
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->onGattDescriptorWrite(I)V
    return-void

    :pswitch_4
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->arg1:I
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->onGattCharWrite(I)V
    return-void

    :pswitch_5
    iget-object v0, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->ctrl:Lcom/jiofix/btaudio/OmniRemoteController;
    iget-object v1, p0, Lcom/jiofix/btaudio/OmniRemoteController$Task;->bytes:[B
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/OmniRemoteController;->onGattCharChanged([B)V
    return-void

    nop
    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_0
        :pswitch_1
        :pswitch_2
        :pswitch_3
        :pswitch_4
        :pswitch_5
    .end packed-switch
.end method
