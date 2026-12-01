.class public Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
.super Ljava/lang/Object;

.field public final protocols:Lcom/kehwin/irsetupsdk/bean/Protocols;

.field public final vendor:Lcom/kehwin/irsetupsdk/bean/Vendor;

.method public constructor <init>(Lcom/kehwin/irsetupsdk/bean/Vendor;Lcom/kehwin/irsetupsdk/bean/Protocols;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;->vendor:Lcom/kehwin/irsetupsdk/bean/Vendor;
    iput-object p2, p0, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;->protocols:Lcom/kehwin/irsetupsdk/bean/Protocols;
    return-void
.end method
