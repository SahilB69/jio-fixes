.class Lcom/jiofix/btaudio/BtAudioService$1;
.super Landroid/content/BroadcastReceiver;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;)V
    .registers 2
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$1;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$1;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0, p2}, Lcom/jiofix/btaudio/BtAudioService;->handleBroadcast(Landroid/content/Intent;)V
    return-void
.end method
