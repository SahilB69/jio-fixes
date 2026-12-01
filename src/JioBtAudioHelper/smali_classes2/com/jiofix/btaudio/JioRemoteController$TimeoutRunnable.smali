.class Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/JioRemoteController;

.method constructor <init>(Lcom/jiofix/btaudio/JioRemoteController;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/JioRemoteController$TimeoutRunnable;->this$0:Lcom/jiofix/btaudio/JioRemoteController;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/JioRemoteController;->onTransferTimeout()V
    return-void
.end method
