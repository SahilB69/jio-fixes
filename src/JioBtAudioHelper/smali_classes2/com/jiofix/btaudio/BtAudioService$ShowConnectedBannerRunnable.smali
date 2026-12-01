.class Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;
.field final synthetic val$device:Landroid/bluetooth/BluetoothDevice;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;Landroid/bluetooth/BluetoothDevice;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    iput-object p2, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->val$device:Landroid/bluetooth/BluetoothDevice;
    return-void
.end method

.method public run()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtAudioService$ShowConnectedBannerRunnable;->val$device:Landroid/bluetooth/BluetoothDevice;
    invoke-virtual {v0, v1}, Lcom/jiofix/btaudio/BtAudioService;->showConnectedBannerForDevice(Landroid/bluetooth/BluetoothDevice;)V
    return-void
.end method
