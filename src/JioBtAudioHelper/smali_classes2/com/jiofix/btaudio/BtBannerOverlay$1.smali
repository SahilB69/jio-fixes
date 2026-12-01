.class Lcom/jiofix/btaudio/BtBannerOverlay$1;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtBannerOverlay;

.method constructor <init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtBannerOverlay$1;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    return-void
.end method

.method public run()V
    .registers 2
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay$1;->this$0:Lcom/jiofix/btaudio/BtBannerOverlay;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtBannerOverlay;->hideAnimated()V
    return-void
.end method
