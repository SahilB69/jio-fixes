.class Lcom/jiofix/btaudio/FireTvRemoteController$1$1;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
.field final synthetic val$gatt:Landroid/bluetooth/BluetoothGatt;
.field final synthetic val$newState:I
.field final synthetic val$status:I

.method constructor <init>(Lcom/jiofix/btaudio/FireTvRemoteController$1;Landroid/bluetooth/BluetoothGatt;II)V
    .locals 0
    iput-object p1, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
    iput-object p2, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$gatt:Landroid/bluetooth/BluetoothGatt;
    iput p3, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$status:I
    iput p4, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$newState:I
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .locals 4
    iget-object v0, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->this$1:Lcom/jiofix/btaudio/FireTvRemoteController$1;
    iget-object v0, v0, Lcom/jiofix/btaudio/FireTvRemoteController$1;->this$0:Lcom/jiofix/btaudio/FireTvRemoteController;
    iget-object v1, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$gatt:Landroid/bluetooth/BluetoothGatt;
    iget v2, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$status:I
    iget v3, p0, Lcom/jiofix/btaudio/FireTvRemoteController$1$1;->val$newState:I
    invoke-static {v0, v1, v2, v3}, Lcom/jiofix/btaudio/FireTvRemoteController;->access$100(Lcom/jiofix/btaudio/FireTvRemoteController;Landroid/bluetooth/BluetoothGatt;II)V
    return-void
.end method
