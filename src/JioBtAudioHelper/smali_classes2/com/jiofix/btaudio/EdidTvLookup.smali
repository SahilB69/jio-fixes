.class public Lcom/jiofix/btaudio/EdidTvLookup;
.super Ljava/lang/Object;

.field private static final EDID_PATH:Ljava/lang/String; = "/sys/class/amhdmitx/amhdmitx0/edid"

.field private static final TAG:Ljava/lang/String; = "EdidTvLookup"

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static cloneVendorForMode(Lcom/kehwin/irsetupsdk/bean/Vendor;Z)Lcom/kehwin/irsetupsdk/bean/Vendor;
    .registers 4
    new-instance v0, Lcom/kehwin/irsetupsdk/bean/Vendor;
    invoke-direct {v0}, Lcom/kehwin/irsetupsdk/bean/Vendor;-><init>()V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getId()I
    move-result v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setId(I)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getBrand()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setBrand(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getPnd()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setPnd(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getEquipment_type()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setEquipment_type(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getEquipment_model()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setEquipment_model(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getProtocol()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setProtocol(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getCustomer_code()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setCustomer_code(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getCarrier_frequency()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setCarrier_frequency(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getSignal()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setSignal(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getTv()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setTv(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getSource()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setSource(Ljava/lang/String;)V

    if-eqz p1, :cond_5a

    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_inc(Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_dec(Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setMute(Ljava/lang/String;)V
    goto :goto_75

    :cond_5a
    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getVol_inc()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_inc(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getVol_dec()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setVol_dec(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getMute()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->setMute(Ljava/lang/String;)V

    :goto_75
    return-object v0
.end method

.method private static isEmptyMap(Ljava/util/LinkedHashMap;)Z
    .registers 2
    if-eqz p0, :cond_a
    invoke-virtual {p0}, Ljava/util/LinkedHashMap;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_8
    goto :goto_a
    :cond_8
    const/4 v0, 0x0
    return v0
    :cond_a
    :goto_a
    const/4 v0, 0x1
    return v0
.end method

.method private static lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    .registers 4
    if-eqz p1, :cond_22
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z
    move-result v0
    if-eqz v0, :cond_e
    goto :goto_22

    :cond_e
    invoke-virtual {p0, p1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByBrandAccurate(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v0
    invoke-static {v0}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v1
    if-nez v1, :cond_19
    return-object v0

    :cond_19
    invoke-virtual {p0, p1}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByBrand(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v0
    return-object v0

    :cond_22
    :goto_22
    const/4 v0, 0x0
    return-object v0
.end method

.method private static readEdidFields()Ljava/util/Map;
    .registers 7
    new-instance v0, Ljava/util/HashMap;
    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const/4 v1, 0x0
    :try_start_6
    new-instance v2, Ljava/io/BufferedReader;
    new-instance v3, Ljava/io/FileReader;
    const-string v4, "/sys/class/amhdmitx/amhdmitx0/edid"
    invoke-direct {v3, v4}, Ljava/io/FileReader;-><init>(Ljava/lang/String;)V
    invoke-direct {v2, v3}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_12
    .catch Ljava/lang/Throwable; {:try_start_6 .. :try_end_12} :catch_4b

    move-object v1, v2

    :goto_13
    :try_start_13
    invoke-virtual {v1}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;
    move-result-object v2
    if-eqz v2, :cond_41

    const/16 v3, 0x3a
    invoke-virtual {v2, v3}, Ljava/lang/String;->indexOf(I)I
    move-result v3
    if-lez v3, :cond_goto_next

    const/4 v4, 0x0
    invoke-virtual {v2, v4, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v4

    add-int/lit8 v3, v3, 0x1
    invoke-virtual {v2, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v5

    invoke-interface {v0, v4, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_goto_next
    goto :goto_13

    :cond_41
    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V
    :try_end_44
    .catch Ljava/lang/Throwable; {:try_start_13 .. :try_end_44} :catch_45

    goto :goto_55

    :catch_45
    move-exception v2
    :try_start_46
    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V
    :try_end_49
    .catch Ljava/lang/Throwable; {:try_start_46 .. :try_end_49} :catch_4a

    :catch_4a
    goto :goto_55

    :catch_4b
    move-exception v2
    const-string v3, "EdidTvLookup"
    const-string v4, "Failed reading EDID"
    invoke-static {v3, v4, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_55
    return-object v0
.end method

.method public static resolveTvTarget(Landroid/content/Context;Lcom/kehwin/irsetupsdk/manager/KwManager;)Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
    .registers 11
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v0

    const-string v1, "jiofix_tv_brand"
    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1

    const-string v2, "jiofix_tv_pnd"
    invoke-static {v0, v2}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2

    const-string v3, "jiofix_tv_index"
    const/4 v4, 0x0
    invoke-static {v0, v3, v4}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I
    move-result v3

    invoke-static {}, Lcom/jiofix/btaudio/EdidTvLookup;->readEdidFields()Ljava/util/Map;
    move-result-object v5

    const/4 v6, 0x0
    if-eqz v1, :cond_23

    invoke-static {p1, v1}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_23
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_35

    if-eqz v2, :cond_35
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z
    move-result v7
    if-nez v7, :cond_35
    invoke-virtual {p1, v2}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByPnd(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_35
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_49

    const-string v7, "Rx Product Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_49
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_6d

    const-string v7, "Rx Monitor Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    if-eqz v7, :cond_6d
    const-string v8, "\\s+"
    invoke-virtual {v7, v8}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;
    move-result-object v7
    array-length v8, v7
    if-lez v8, :cond_6d
    aget-object v7, v7, v4
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_6d
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_87

    const-string v7, "Rx Manufacturer Name"
    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Ljava/lang/String;
    if-eqz v7, :cond_87
    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z
    move-result v8
    if-nez v8, :cond_87
    invoke-virtual {p1, v7}, Lcom/kehwin/irsetupsdk/manager/KwManager;->getProtocolsInfoByPnd(Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_87
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_95

    const-string v7, "LG"
    invoke-static {p1, v7}, Lcom/jiofix/btaudio/EdidTvLookup;->lookupBrand(Lcom/kehwin/irsetupsdk/manager/KwManager;Ljava/lang/String;)Ljava/util/LinkedHashMap;
    move-result-object v6

    :cond_95
    invoke-static {v6}, Lcom/jiofix/btaudio/EdidTvLookup;->isEmptyMap(Ljava/util/LinkedHashMap;)Z
    move-result v7
    if-eqz v7, :cond_9d

    const/4 v7, 0x0
    return-object v7

    :cond_9d
    invoke-virtual {v6}, Ljava/util/LinkedHashMap;->entrySet()Ljava/util/Set;
    move-result-object v7
    invoke-interface {v7}, Ljava/util/Set;->iterator()Ljava/util/Iterator;
    move-result-object v7

    const/4 v8, 0x0
    const/4 v0, 0x0
    :goto_a6
    invoke-interface {v7}, Ljava/util/Iterator;->hasNext()Z
    move-result v1
    if-eqz v1, :cond_c2

    invoke-interface {v7}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Ljava/util/Map$Entry;
    if-nez v0, :cond_b5
    move-object v0, v1
    :cond_b5
    if-ne v8, v3, :cond_ba
    move-object v0, v1
    goto :goto_c2
    :cond_ba
    add-int/lit8 v8, v8, 0x1
    goto :goto_a6

    :cond_c2
    :goto_c2
    if-nez v0, :cond_c6
    const/4 v1, 0x0
    return-object v1

    :cond_c6
    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Lcom/kehwin/irsetupsdk/bean/Vendor;
    invoke-interface {v0}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Lcom/kehwin/irsetupsdk/bean/Protocols;

    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    const-string v5, "Resolved TV brand="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getBrand()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v5, " id="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getId()I
    move-result v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v5, " proto="
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Lcom/kehwin/irsetupsdk/bean/Vendor;->getProtocol()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    const-string v5, "EdidTvLookup"
    invoke-static {v5, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    new-instance v4, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;
    invoke-direct {v4, v1, v2}, Lcom/jiofix/btaudio/EdidTvLookup$TvTarget;-><init>(Lcom/kehwin/irsetupsdk/bean/Vendor;Lcom/kehwin/irsetupsdk/bean/Protocols;)V
    return-object v4
.end method
