.class Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/jiofix/btaudio/BtAudioService;

.method constructor <init>(Lcom/jiofix/btaudio/BtAudioService;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    return-void
.end method

.method public run()V
    .registers 10
    const/4 v0, 0x0
    :try_start_0
    const v1, 0xbb80
    const/16 v2, 0xc
    const/4 v3, 0x2
    invoke-static {v1, v2, v3}, Landroid/media/AudioTrack;->getMinBufferSize(III)I
    move-result v1

    const/16 v6, 0x6000
    if-le v1, v6, :cond_buf_ok
    move v6, v1

    :cond_buf_ok
    new-instance v1, Landroid/media/AudioTrack;
    const/4 v2, 0x3
    const v3, 0xbb80
    const/16 v4, 0xc
    const/4 v5, 0x2
    const/4 v7, 0x1
    invoke-direct/range {v1 .. v7}, Landroid/media/AudioTrack;-><init>(IIIIII)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_err
    .catchall {:try_start_0 .. :try_end_0} :catch_all

    move-object v0, v1

    :try_start_1
    invoke-virtual {v0}, Landroid/media/AudioTrack;->getState()I
    move-result v1
    const/4 v2, 0x1
    if-ne v1, v2, :cond_done

    invoke-virtual {v0}, Landroid/media/AudioTrack;->play()V
    const/16 v1, 0x6000
    new-array v2, v1, [B
    const/4 v3, 0x0
    invoke-virtual {v0, v2, v3, v1}, Landroid/media/AudioTrack;->write([BII)I
    invoke-virtual {v0}, Landroid/media/AudioTrack;->stop()V
    const-string v1, "BtAudioService"
    const-string v2, "Pre-warmed A2DP output"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_err
    .catchall {:try_start_1 .. :try_end_1} :catch_all

    :cond_done
    if-eqz v0, :cond_ret
    :try_start_rel1
    invoke-virtual {v0}, Landroid/media/AudioTrack;->release()V
    :try_end_rel1
    .catch Ljava/lang/Throwable; {:try_start_rel1 .. :try_end_rel1} :catch_rel1
    :catch_rel1
    :cond_ret
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtAudioService;->clearWarmingA2dp()V
    return-void

    :catch_err
    move-exception v1
    if-eqz v0, :cond_ret2
    :try_start_rel2
    invoke-virtual {v0}, Landroid/media/AudioTrack;->release()V
    :try_end_rel2
    .catch Ljava/lang/Throwable; {:try_start_rel2 .. :try_end_rel2} :catch_rel2
    :catch_rel2
    :cond_ret2
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtAudioService;->clearWarmingA2dp()V
    return-void

    :catch_all
    move-exception v1
    if-eqz v0, :cond_throw
    :try_start_rel3
    invoke-virtual {v0}, Landroid/media/AudioTrack;->release()V
    :try_end_rel3
    .catch Ljava/lang/Throwable; {:try_start_rel3 .. :try_end_rel3} :catch_rel3
    :catch_rel3
    :cond_throw
    iget-object v0, p0, Lcom/jiofix/btaudio/BtAudioService$WarmA2dpRunnable;->this$0:Lcom/jiofix/btaudio/BtAudioService;
    invoke-virtual {v0}, Lcom/jiofix/btaudio/BtAudioService;->clearWarmingA2dp()V
    throw v1
.end method
