.class Lcom/jiofix/btaudio/FireTvRemoteController$1$3;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
.field final synthetic val$characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;
.field final synthetic val$gatt:Landroid/bluetooth/BluetoothGatt;
.field final synthetic val$status:I

.method constructor <init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .locals 0
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
    iput-object p2, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$gatt:Landroid/bluetooth/BluetoothGatt;
    iput-object p3, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;
    iput p4, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$status:I
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .locals 4
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
    iget-object v0, v0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$gatt:Landroid/bluetooth/BluetoothGatt;
    iget-object v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$characteristic:Landroid/bluetooth/BluetoothGattCharacteristic;
    iget v3, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$3;->val$status:I
    invoke-static {v0, v1, v2, v3}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$300(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    return-void
.end method
