.class public Lcom/coupang/probe/HttpTask;
.super Ljava/lang/Object;
.source "HttpTask.java"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field private final cpS:Ljava/lang/String;
.field private final sig:Ljava/lang/String;
.field private final url:Ljava/lang/String;

.field private final auth:Ljava/lang/String;

.field private final ph:Ljava/lang/String;

.field private final pn:Ljava/lang/String;

.field private final pu:Ljava/lang/String;

.field private final pp:Ljava/lang/String;
.field private final view:Ljava/lang/String;


.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/coupang/probe/HttpTask;->url:Ljava/lang/String;

    iput-object p2, p0, Lcom/coupang/probe/HttpTask;->cpS:Ljava/lang/String;

    iput-object p3, p0, Lcom/coupang/probe/HttpTask;->sig:Ljava/lang/String;

    iput-object p4, p0, Lcom/coupang/probe/HttpTask;->view:Ljava/lang/String;

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/coupang/probe/HttpTask;->auth:Ljava/lang/String;

    return-void
.end method


.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/coupang/probe/HttpTask;->url:Ljava/lang/String;

    iput-object p2, p0, Lcom/coupang/probe/HttpTask;->cpS:Ljava/lang/String;

    iput-object p3, p0, Lcom/coupang/probe/HttpTask;->sig:Ljava/lang/String;

    iput-object p4, p0, Lcom/coupang/probe/HttpTask;->view:Ljava/lang/String;

    iput-object p5, p0, Lcom/coupang/probe/HttpTask;->auth:Ljava/lang/String;

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/coupang/probe/HttpTask;->ph:Ljava/lang/String;

    iput-object v0, p0, Lcom/coupang/probe/HttpTask;->pn:Ljava/lang/String;

    iput-object v0, p0, Lcom/coupang/probe/HttpTask;->pu:Ljava/lang/String;

    iput-object v0, p0, Lcom/coupang/probe/HttpTask;->pp:Ljava/lang/String;

    return-void
.end method


.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/coupang/probe/HttpTask;->url:Ljava/lang/String;

    iput-object p2, p0, Lcom/coupang/probe/HttpTask;->cpS:Ljava/lang/String;

    iput-object p3, p0, Lcom/coupang/probe/HttpTask;->sig:Ljava/lang/String;

    iput-object p4, p0, Lcom/coupang/probe/HttpTask;->view:Ljava/lang/String;

    iput-object p5, p0, Lcom/coupang/probe/HttpTask;->auth:Ljava/lang/String;

    iput-object p6, p0, Lcom/coupang/probe/HttpTask;->ph:Ljava/lang/String;

    iput-object p7, p0, Lcom/coupang/probe/HttpTask;->pn:Ljava/lang/String;

    iput-object p8, p0, Lcom/coupang/probe/HttpTask;->pu:Ljava/lang/String;

    iput-object p9, p0, Lcom/coupang/probe/HttpTask;->pp:Ljava/lang/String;

    return-void
.end method


.method public run()V
    .locals 8

    const-string v0, "CPHTTP"

    :try_start_0
    new-instance v1, Lokhttp3/OkHttpClient$Builder;

    invoke-direct {v1}, Lokhttp3/OkHttpClient$Builder;-><init>()V

    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->ph:Ljava/lang/String;

    if-eqz v3, :cond_noproxy

    iget-object v4, p0, Lcom/coupang/probe/HttpTask;->pn:Ljava/lang/String;

    if-eqz v4, :cond_noproxy

    new-instance v3, Ljava/net/Proxy;

    sget-object v4, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v5, Ljava/net/InetSocketAddress;

    iget-object v6, p0, Lcom/coupang/probe/HttpTask;->ph:Ljava/lang/String;

    iget-object v7, p0, Lcom/coupang/probe/HttpTask;->pn:Ljava/lang/String;

    invoke-static {v7}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v7

    invoke-direct {v5, v6, v7}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v3, v4, v5}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    invoke-virtual {v1, v3}, Lokhttp3/OkHttpClient$Builder;->proxy(Ljava/net/Proxy;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v1

    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->pu:Ljava/lang/String;

    if-eqz v3, :cond_noproxy

    new-instance v3, Lcom/coupang/probe/ProxyAuth;

    iget-object v4, p0, Lcom/coupang/probe/HttpTask;->pu:Ljava/lang/String;

    iget-object v5, p0, Lcom/coupang/probe/HttpTask;->pp:Ljava/lang/String;

    invoke-direct {v3, v4, v5}, Lcom/coupang/probe/ProxyAuth;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v3}, Lokhttp3/OkHttpClient$Builder;->proxyAuthenticator(Lokhttp3/Authenticator;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v1

    :cond_noproxy
    const-wide/32 v3, 0x61a8

    sget-object v5, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v1, v3, v4, v5}, Lokhttp3/OkHttpClient$Builder;->connectTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v1

    const-wide/32 v3, 0xafc8

    invoke-virtual {v1, v3, v4, v5}, Lokhttp3/OkHttpClient$Builder;->readTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v1

    const-wide/32 v3, 0xea60

    invoke-virtual {v1, v3, v4, v5}, Lokhttp3/OkHttpClient$Builder;->callTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v1

    invoke-virtual {v1}, Lokhttp3/OkHttpClient$Builder;->build()Lokhttp3/OkHttpClient;

    move-result-object v1

    :try_start_dbg
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "client.proxy="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Lokhttp3/OkHttpClient;->proxy()Ljava/net/Proxy;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string v4, " sysProp="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "http.proxyHost"

    invoke-static {v4}, Ljava/lang/System;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, ":"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "http.proxyPort"

    invoke-static {v4}, Ljava/lang/System;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "CPPROXY"

    invoke-static {v4, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_dbg
    .catch Ljava/lang/Throwable; {:try_start_dbg .. :try_end_dbg} :catch_dbg

    goto :dbg_ok

    :catch_dbg
    move-exception v3

    :dbg_ok

    new-instance v2, Lokhttp3/Request$Builder;

    invoke-direct {v2}, Lokhttp3/Request$Builder;-><init>()V

    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->url:Ljava/lang/String;

    invoke-virtual {v2, v3}, Lokhttp3/Request$Builder;->url(Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object v2

    :try_start_dpop
    sget-object v3, Lcom/coupang/mobile/common/network/DpopAuthSchemeProvider;->INSTANCE:Lcom/coupang/mobile/common/network/DpopAuthSchemeProvider;

    invoke-virtual {v3}, Lcom/coupang/mobile/common/network/DpopAuthSchemeProvider;->a()Lcom/coupang/mobile/common/network/DpopAuthSchemeProvider$Provider;

    move-result-object v3

    if-eqz v3, :cond_dpop

    const-string v4, "GET"

    iget-object v5, p0, Lcom/coupang/probe/HttpTask;->url:Ljava/lang/String;

    invoke-interface {v3, v4, v5}, Lcom/coupang/mobile/common/network/DpopAuthSchemeProvider$Provider;->buildAuthorizationAndDpopHeader(Ljava/lang/String;Ljava/lang/String;)Ljava/util/Map;

    move-result-object v3

    if-eqz v3, :cond_dpop

    invoke-static {v3}, Lokhttp3/Headers;->of(Ljava/util/Map;)Lokhttp3/Headers;

    move-result-object v3

    invoke-virtual {v2, v3}, Lokhttp3/Request$Builder;->headers(Lokhttp3/Headers;)Lokhttp3/Request$Builder;

    move-result-object v2

    :cond_dpop
    :try_end_dpop
    .catch Ljava/lang/Throwable; {:try_start_dpop .. :try_end_dpop} :catch_dpop

    goto :dpop_ok

    :catch_dpop
    move-exception v3

    :dpop_ok
    const-string v3, "coupang-app"
    const-string v4, "COUPANG|Android|15|9.5.1||null|3f43ef46-530f-3c0e-ae4d-481e86a909c1|Y|MI 8|3f43ef46530f8c0e2e4d481e86a909c1|7628e7f6-a468-43ee-84ac-e97a7e12d70c|XXHDPI|17955959376127336724962||0||wifi|-1|||Asia/Shanghai|bdda480cf51e40b5903ca3de03d900b0093aa771||1080|420|-1|1.0|true"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-font-scale"
    const-string v4, "1.0"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-app-request"
    const-string v4, "true"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-target-market"
    const-string v4, "KR"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-app-name"
    const-string v4, "coupang"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-cp-app-id"
    const-string v4, "com.coupang.mobile"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-cmg-dco"
    const-string v4, "1792550221000|411|1.0"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-origin-region"
    const-string v4, "KR"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "x-coupang-accept-language"
    const-string v4, "en-US"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "run-mode"
    const-string v4, "production"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    const-string v3, "user-agent"
    const-string v4, "Dalvik/2.1.0 (Linux; U; Android 15; MI 8 Build/BP1A.250505.005)"
    invoke-virtual {v2, v3, v4}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;
    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->cpS:Ljava/lang/String;

    if-eqz v3, :cond_nocps

    const-string v4, "x-cp-s"

    invoke-virtual {v2, v4, v3}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    :cond_nocps
    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->sig:Ljava/lang/String;

    if-eqz v3, :cond_nosig

    const-string v4, "x-signature"

    invoke-virtual {v2, v4, v3}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    :cond_nosig
    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->view:Ljava/lang/String;

    if-eqz v3, :cond_noview

    const-string v4, "x-view-name"

    invoke-virtual {v2, v4, v3}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    :cond_noview
    iget-object v3, p0, Lcom/coupang/probe/HttpTask;->auth:Ljava/lang/String;

    if-eqz v3, :cond_noauth

    const-string v4, "Authorization"

    invoke-virtual {v2, v4, v3}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    :cond_noauth
    invoke-virtual {v2}, Lokhttp3/Request$Builder;->build()Lokhttp3/Request;

    move-result-object v2

    invoke-virtual {v1, v2}, Lokhttp3/OkHttpClient;->newCall(Lokhttp3/Request;)Lokhttp3/Call;

    move-result-object v1

    invoke-interface {v1}, Lokhttp3/Call;->execute()Lokhttp3/Response;

    move-result-object v1

    invoke-virtual {v1}, Lokhttp3/Response;->code()I

    move-result v2

    invoke-virtual {v1}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    move-result-object v1

    invoke-virtual {v1}, Lokhttp3/ResponseBody;->string()Ljava/lang/String;

    move-result-object v1

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v4, "||"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v4, 0x0

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v5

    const-string v6, "CPBODY"

    :cpb_loop
    if-ge v4, v5, :cpb_done

    add-int/lit16 v7, v4, 0x7d0

    if-le v7, v5, :cpb_sub

    move v7, v5

    :cpb_sub
    invoke-virtual {v1, v4, v7}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v3

    invoke-static {v6, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    move v4, v7

    goto :cpb_loop

    :cpb_done
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "ERR: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method
