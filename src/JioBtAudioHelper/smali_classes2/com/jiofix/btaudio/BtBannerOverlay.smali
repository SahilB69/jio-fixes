.class public Lcom/jiofix/btaudio/BtBannerOverlay;
.super Ljava/lang/Object;

.field private static final TAG:Ljava/lang/String; = "BtBannerOverlay"

.field private final context:Landroid/content/Context;

.field private currentView:Landroid/view/View;

.field private final handler:Landroid/os/Handler;

.field private final hideRunnable:Ljava/lang/Runnable;

.field private final removeRunnable:Ljava/lang/Runnable;

.field private shownWithBattery:Z

.field private subtitleView:Landroid/widget/TextView;

.field private final wm:Landroid/view/WindowManager;

.method public constructor <init>(Landroid/content/Context;Landroid/os/Handler;)V
    .registers 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    iput-object p2, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    const-string v0, "window"
    invoke-virtual {p1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/view/WindowManager;
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    new-instance v0, Lcom/jiofix/btaudio/BtBannerOverlay$1;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/BtBannerOverlay$1;-><init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    new-instance v0, Lcom/jiofix/btaudio/BtBannerOverlay$2;
    invoke-direct {v0, p0}, Lcom/jiofix/btaudio/BtBannerOverlay$2;-><init>(Lcom/jiofix/btaudio/BtBannerOverlay;)V
    iput-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    return-void
.end method

.method private static createHeadphoneBitmap(IZ)Landroid/graphics/Bitmap;
    .registers 16
    sget-object v0, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;
    invoke-static {p0, p0, v0}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v0

    new-instance v1, Landroid/graphics/Canvas;
    invoke-direct {v1, v0}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    new-instance v2, Landroid/graphics/Paint;
    const/4 v3, 0x1
    invoke-direct {v2, v3}, Landroid/graphics/Paint;-><init>(I)V

    int-to-float v4, p0
    const/high16 v5, 0x40000000    # 2.0f
    div-float v6, v4, v5

    # Outer badge circle
    if-eqz p1, :cond_1c
    const v7, -0xe09015    # 0xFF1F6FEB (sapphire blue accent)
    goto :goto_1f
    :cond_1c
    const v7, -0xb8b0a7    # 0xFF474F59 (muted slate)
    :goto_1f
    sget-object v8, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v8}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3f733333    # 0.95f
    mul-float v7, v7, v6
    invoke-virtual {v1, v6, v6, v7, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    # Subtle status ring when connected
    if-eqz p1, :cond_41
    sget-object v7, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    const v7, -0x669f5a06    # 0x9960A5FA
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3d23d70a    # 0.04f
    mul-float v7, v7, v4
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeWidth(F)V
    const v7, 0x3f6e147b    # 0.93f
    mul-float v7, v7, v6
    invoke-virtual {v1, v6, v6, v7, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    :cond_41
    # Headphone headband arc
    const/4 v7, -0x1    # 0xFFFFFFFF white
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    sget-object v7, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    sget-object v7, Landroid/graphics/Paint$Cap;->ROUND:Landroid/graphics/Paint$Cap;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeCap(Landroid/graphics/Paint$Cap;)V
    const v7, 0x3da3d70a    # 0.08f
    mul-float v7, v7, v4
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    new-instance v8, Landroid/graphics/RectF;
    const v7, 0x3e8f5c29    # 0.28f
    mul-float v9, v4, v7
    const v7, 0x3e75c28f    # 0.24f
    mul-float v10, v4, v7
    const v7, 0x3f3851ec    # 0.72f
    mul-float v11, v4, v7
    const v7, 0x3f2e147b    # 0.68f
    mul-float v12, v4, v7
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    const/high16 v9, 0x43340000    # 180.0f
    const/high16 v10, 0x43340000    # 180.0f
    const/4 v11, 0x0
    move-object v7, v1
    move-object v12, v2
    invoke-virtual/range {v7 .. v12}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    # Left and right earcups (filled rounded rects)
    sget-object v7, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    const v7, 0x3d8f5c29    # 0.07f
    mul-float v7, v7, v4

    new-instance v8, Landroid/graphics/RectF;
    const v9, 0x3e6147ae    # 0.22f
    mul-float v9, v9, v4
    const v10, 0x3ee66666    # 0.45f
    mul-float v10, v10, v4
    const v11, 0x3eb851ec    # 0.36f
    mul-float v11, v11, v4
    const v12, 0x3f3d70a4    # 0.74f
    mul-float v12, v12, v4
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    invoke-virtual {v1, v8, v7, v7, v2}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    new-instance v8, Landroid/graphics/RectF;
    const v9, 0x3f23d70a    # 0.64f
    mul-float v9, v9, v4
    const v11, 0x3f47ae14    # 0.78f
    mul-float v11, v11, v4
    invoke-direct {v8, v9, v10, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V
    invoke-virtual {v1, v8, v7, v7, v2}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    # Connected green dot indicator bottom-right
    if-eqz p1, :cond_ce
    const v7, -0xcb2c67    # 0xFF34D399
    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V
    const v7, 0x3f4ccccd    # 0.80f
    mul-float v8, v4, v7
    const v7, 0x3de147ae    # 0.11f
    mul-float v9, v4, v7
    invoke-virtual {v1, v8, v8, v9, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    :cond_ce
    return-object v0
.end method

.method private dp(I)I
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;
    move-result-object v0
    iget v0, v0, Landroid/util/DisplayMetrics;->density:F
    int-to-float v1, p1
    mul-float v0, v0, v1
    invoke-static {v0}, Ljava/lang/Math;->round(F)I
    move-result v0
    return v0
.end method

.method private static formatSubtitle(ZI)Ljava/lang/String;
    .registers 4

    if-eqz p0, :cond_disc
    if-ltz p1, :cond_conn_nobat
    const/16 v0, 0x64
    if-gt p1, v0, :cond_conn_nobat
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "Headphones connected  \u2022  Battery "
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, "%"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :cond_conn_nobat
    const-string v0, "Headphones connected"
    return-object v0

    :cond_disc
    const-string v0, "Headphones disconnected"
    return-object v0
.end method

.method public isShowing()Z
    .registers 2

    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-eqz v0, :cond_false
    const/4 v0, 0x1
    return v0

    :cond_false
    const/4 v0, 0x0
    return v0
.end method

.method public updateConnectedBattery(I)Z
    .registers 7

    const/4 v0, 0x0
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-eqz v1, :cond_ret
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->subtitleView:Landroid/widget/TextView;
    if-eqz v1, :cond_ret
    if-ltz p1, :cond_ret
    const/16 v2, 0x64
    if-gt p1, v2, :cond_ret

    const/4 v0, 0x1
    invoke-static {v0, p1}, Lcom/jiofix/btaudio/BtBannerOverlay;->formatSubtitle(ZI)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-boolean v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->shownWithBattery:Z
    if-nez v1, :cond_ret
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->shownWithBattery:Z
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    if-eqz v1, :cond_ret
    iget-object v2, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    invoke-virtual {v1, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const-wide/16 v3, 0xdac
    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_ret
    return v0
.end method

.method public dismissImmediate()V
    .registers 3
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    const/4 v1, 0x0
    iput-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->subtitleView:Landroid/widget/TextView;
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->shownWithBattery:Z

    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-eqz v0, :cond_1a

    const/4 v1, 0x0
    iput-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    if-eqz v1, :cond_1a

    :try_start_14
    invoke-interface {v1, v0}, Landroid/view/WindowManager;->removeViewImmediate(Landroid/view/View;)V
    :try_end_17
    .catch Ljava/lang/Throwable; {:try_start_14 .. :try_end_17} :catch_18

    goto :goto_1a

    :catch_18
    move-exception v0

    :cond_1a
    :goto_1a
    return-void
.end method

.method public hideAnimated()V
    .registers 4
    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;
    if-nez v0, :cond_5
    return-void

    :cond_5
    invoke-virtual {v0}, Landroid/view/View;->animate()Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const/16 v1, 0x8
    invoke-direct {p0, v1}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v1
    neg-int v1, v1
    int-to-float v1, v1
    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    const-wide/16 v1, 0xfa
    invoke-virtual {v0, v1, v2}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;
    move-result-object v0
    invoke-virtual {v0}, Landroid/view/ViewPropertyAnimator;->start()V

    iget-object v0, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->removeRunnable:Ljava/lang/Runnable;
    const-wide/16 v2, 0x10e
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void
.end method

.method public show(Ljava/lang/String;ZI)V
    .registers 13
    invoke-virtual {p0}, Lcom/jiofix/btaudio/BtBannerOverlay;->dismissImmediate()V

    if-eqz p1, :cond_c
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_e
    :cond_c
    const-string p1, "Bluetooth Headphones"

    :cond_e
    invoke-static {p2, p3}, Lcom/jiofix/btaudio/BtBannerOverlay;->formatSubtitle(ZI)Ljava/lang/String;
    move-result-object v0
    const/4 v1, 0x0
    if-eqz p2, :cond_set_bat_flag
    if-ltz p3, :cond_set_bat_flag
    const/16 v2, 0x64
    if-gt p3, v2, :cond_set_bat_flag
    const/4 v1, 0x1

    :cond_set_bat_flag
    iput-boolean v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->shownWithBattery:Z
    # v0 = subtitle string
    new-instance v1, Landroid/widget/LinearLayout;
    iget-object v2, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v1, v2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V
    const/16 v3, 0x10
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setGravity(I)V
    const/16 v4, 0x10
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    const/16 v5, 0xc
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    const/16 v6, 0x14
    invoke-direct {p0, v6}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v6
    invoke-virtual {v1, v4, v5, v6, v5}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    # Rounded background card
    new-instance v4, Landroid/graphics/drawable/GradientDrawable;
    invoke-direct {v4}, Landroid/graphics/drawable/GradientDrawable;-><init>()V
    const/16 v5, 0xe
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    int-to-float v5, v5
    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
    const v5, -0x11ebe6dd    # 0xEE141923
    invoke-virtual {v4, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
    const/4 v5, 0x1
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v6
    const v7, 0x3dffffff
    invoke-virtual {v4, v6, v7}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V
    const/16 v4, 0xa
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    int-to-float v4, v4
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setElevation(F)V

    # Icon ImageView
    const/16 v4, 0x28
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    new-instance v6, Landroid/widget/ImageView;
    iget-object v7, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v6, v7}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V
    invoke-static {v4, p2}, Lcom/jiofix/btaudio/BtBannerOverlay;->createHeadphoneBitmap(IZ)Landroid/graphics/Bitmap;
    move-result-object v7
    invoke-virtual {v6, v7}, Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V
    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;
    invoke-direct {v7, v4, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V
    const/16 v4, 0xe
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    iput v4, v7, Landroid/widget/LinearLayout$LayoutParams;->rightMargin:I
    invoke-virtual {v1, v6, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    # Text column
    new-instance v4, Landroid/widget/LinearLayout;
    iget-object v6, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v4, v6}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->setOrientation(I)V
    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;
    const/4 v7, -0x2
    invoke-direct {v6, v7, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    # Title TextView
    new-instance v7, Landroid/widget/TextView;
    iget-object v8, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v7, v8}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    invoke-virtual {v7, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v8, 0x41700000    # 15.0f
    invoke-virtual {v7, v8}, Landroid/widget/TextView;->setTextSize(F)V
    const v8, -0x60505    # 0xFFF9FAFB
    invoke-virtual {v7, v8}, Landroid/widget/TextView;->setTextColor(I)V
    const/4 v8, 0x0
    invoke-virtual {v7, v8, v5}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;I)V
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setSingleLine(Z)V
    sget-object v5, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V
    const/16 v5, 0x122
    invoke-direct {p0, v5}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v5
    invoke-virtual {v7, v5}, Landroid/widget/TextView;->setMaxWidth(I)V
    invoke-virtual {v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    # Subtitle TextView
    new-instance v5, Landroid/widget/TextView;
    iget-object v7, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->context:Landroid/content/Context;
    invoke-direct {v5, v7}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    invoke-virtual {v5, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v7, 0x41500000    # 13.0f
    invoke-virtual {v5, v7}, Landroid/widget/TextView;->setTextSize(F)V
    if-eqz p2, :cond_e8
    const v7, -0x6c3a03    # 0xFF93C5FD
    goto :goto_eb
    :cond_e8
    const v7, -0x635c51    # 0xFF9CA3AF
    :goto_eb
    invoke-virtual {v5, v7}, Landroid/widget/TextView;->setTextColor(I)V
    const/4 v7, 0x2
    invoke-direct {p0, v7}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v7
    invoke-virtual {v5, v2, v7, v2, v2}, Landroid/widget/TextView;->setPadding(IIII)V
    iput-object v5, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->subtitleView:Landroid/widget/TextView;
    invoke-virtual {v4, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual {v1, v4, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    # WindowManager.LayoutParams(w, h, type, flags, format)
    new-instance v2, Landroid/view/WindowManager$LayoutParams;
    const/4 v3, -0x2
    const/4 v4, -0x2
    const/16 v5, 0x7f6    # TYPE_APPLICATION_OVERLAY (2038)
    const/16 v6, 0x118    # FLAG_NOT_FOCUSABLE | FLAG_NOT_TOUCHABLE | FLAG_LAYOUT_IN_SCREEN
    const/4 v7, -0x3       # PixelFormat.TRANSLUCENT
    invoke-direct/range {v2 .. v7}, Landroid/view/WindowManager$LayoutParams;-><init>(IIIII)V
    const/4 v4, -0x2
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->width:I
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->height:I
    iput v5, v2, Landroid/view/WindowManager$LayoutParams;->type:I
    iput v6, v2, Landroid/view/WindowManager$LayoutParams;->flags:I
    iput v7, v2, Landroid/view/WindowManager$LayoutParams;->format:I
    const/16 v4, 0x35
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->gravity:I
    const/16 v4, 0x18
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->x:I
    iput v4, v2, Landroid/view/WindowManager$LayoutParams;->y:I

    const/4 v4, 0x0
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setAlpha(F)V
    const/16 v4, 0xc
    invoke-direct {p0, v4}, Lcom/jiofix/btaudio/BtBannerOverlay;->dp(I)I
    move-result v4
    neg-int v4, v4
    int-to-float v4, v4
    invoke-virtual {v1, v4}, Landroid/widget/LinearLayout;->setTranslationY(F)V

    iget-object v4, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->wm:Landroid/view/WindowManager;
    if-eqz v4, :cond_15a

    :try_start_126
    invoke-interface {v4, v1, v2}, Landroid/view/WindowManager;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V
    iput-object v1, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->currentView:Landroid/view/View;

    invoke-virtual {v1}, Landroid/widget/LinearLayout;->animate()Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const/high16 v5, 0x3f800000    # 1.0f
    invoke-virtual {v4, v5}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const/4 v5, 0x0
    invoke-virtual {v4, v5}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    const-wide/16 v5, 0xdc
    invoke-virtual {v4, v5, v6}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;
    move-result-object v4
    invoke-virtual {v4}, Landroid/view/ViewPropertyAnimator;->start()V

    iget-object v4, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->handler:Landroid/os/Handler;
    iget-object v5, p0, Lcom/jiofix/btaudio/BtBannerOverlay;->hideRunnable:Ljava/lang/Runnable;
    const-wide/16 v6, 0xfa0
    invoke-virtual {v4, v5, v6, v7}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_149
    .catch Ljava/lang/Throwable; {:try_start_126 .. :try_end_149} :catch_14a

    goto :goto_15a

    :catch_14a
    move-exception v4
    const-string v5, "BtBannerOverlay"
    const-string v6, "addView failed"
    invoke-static {v5, v6, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :cond_15a
    :goto_15a
    return-void
.end method
