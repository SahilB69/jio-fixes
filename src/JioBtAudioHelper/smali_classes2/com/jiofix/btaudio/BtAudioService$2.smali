.class Lcom/jiofix/btaudio/BtAudioService$2;
.super Ljava/lang/Object;
.implements Landroid/bluetooth/BluetoothProfile$ServiceListener;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    return-void
.end method

.method public onServiceConnected(ILandroid/bluetooth/BluetoothProfile;)V
    .registers 4
    const/4 v0, 0x2
    if-ne p1, v0, :cond_9
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0, p2}, Lcom/jiofix/btaudio/BtAudioService;->onA2dpProxyConnected(Landroid/bluetooth/BluetoothProfile;)V
    :cond_9
    return-void
.end method

.method public onServiceDisconnected(I)V
    .registers 3
    const/4 v0, 0x2
    if-ne p1, v0, :cond_a
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$2;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtAudioService;->onA2dpProxyDisconnected()V
    :cond_a
    return-void
.end method
