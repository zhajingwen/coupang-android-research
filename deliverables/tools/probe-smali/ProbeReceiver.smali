.class public Lcom/coupang/probe/ProbeReceiver;
.super Landroid/content/BroadcastReceiver;
.source "ProbeReceiver.java"


.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 9

    new-instance v0, Lcom/coupang/mobile/signature/SignatureGeneratorImpl;

    invoke-direct {v0}, Lcom/coupang/mobile/signature/SignatureGeneratorImpl;-><init>()V

    const-string v1, "/modular/v1/pages/32/home/main"

    const-string v8, "p"
    invoke-virtual {p2, v8}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v8

    if-eqz v8, :cond_ready

    move-object v1, v8

    :cond_ready
    const-string v2, "9.5.1"

    const-string v3, "com.coupang.mobile"

    const/4 v4, 0x1

    const-string v5, "1.1.0"

    invoke-virtual/range {v0 .. v5}, Lcom/coupang/mobile/signature/SignatureGeneratorImpl;->signData(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;)Lcom/coupang/mobile/signature/SignResult;

    move-result-object v6

    const-string v7, "CPPROBE"

    if-eqz v6, :cond_null

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6}, Lcom/coupang/mobile/signature/SignResult;->a()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, "|"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Lcom/coupang/mobile/signature/SignResult;->b()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v7, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    return-void

    :cond_null
    const-string v0, "null-result"

    invoke-static {v7, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method
