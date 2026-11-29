.class public final Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;
.super Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;
.source "SourceFile"


# instance fields
.field private final b:Lcom/coupang/mobile/common/wrapper/CrashlyticsWrapper;

.field private final c:Ljava/lang/String;

.field private final d:Ljava/lang/String;

.field private final e:Lkotlin/text/Regex;


# direct methods
.method public constructor <init>(Landroid/content/Context;Lcom/coupang/mobile/common/wrapper/CrashlyticsWrapper;)V
    .locals 1

    .line 1
    const-string v0, "context"

    .line 2
    .line 3
    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 4
    .line 5
    .line 6
    const-string v0, "crashlyticsWrapper"

    .line 7
    .line 8
    invoke-static {p2, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 9
    .line 10
    .line 11
    invoke-direct {p0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;-><init>()V

    .line 12
    .line 13
    .line 14
    iput-object p2, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->b:Lcom/coupang/mobile/common/wrapper/CrashlyticsWrapper;

    .line 15
    .line 16
    sget-object p2, Lcom/coupang/mobile/common/util/AppVersionUtil;->INSTANCE:Lcom/coupang/mobile/common/util/AppVersionUtil;

    .line 17
    .line 18
    invoke-virtual {p2, p1}, Lcom/coupang/mobile/common/util/AppVersionUtil;->b(Landroid/content/Context;)Ljava/lang/String;

    .line 19
    .line 20
    .line 21
    move-result-object p2

    .line 22
    iput-object p2, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->c:Ljava/lang/String;

    .line 23
    .line 24
    invoke-virtual {p1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    .line 25
    .line 26
    .line 27
    move-result-object p1

    .line 28
    if-nez p1, :cond_0

    .line 29
    .line 30
    const-string p1, ""

    .line 31
    .line 32
    :cond_0
    iput-object p1, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->d:Ljava/lang/String;

    .line 33
    .line 34
    new-instance p1, Lkotlin/text/Regex;

    .line 35
    .line 36
    const-string p2, "https?:.*"

    .line 37
    .line 38
    sget-object v0, Lkotlin/text/RegexOption;->IGNORE_CASE:Lkotlin/text/RegexOption;

    .line 39
    .line 40
    invoke-direct {p1, p2, v0}, Lkotlin/text/Regex;-><init>(Ljava/lang/String;Lkotlin/text/RegexOption;)V

    .line 41
    .line 42
    .line 43
    iput-object p1, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->e:Lkotlin/text/Regex;

    .line 44
    .line 45
    return-void
.end method


# virtual methods
.method protected b()Ljava/lang/String;
    .locals 1

    .line 1
    iget-object v0, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->c:Ljava/lang/String;

    .line 2
    .line 3
    return-object v0
.end method

.method protected c()Ljava/lang/String;
    .locals 1

    .line 1
    iget-object v0, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->d:Ljava/lang/String;

    .line 2
    .line 3
    return-object v0
.end method

.method public d(Ljava/lang/Throwable;)V
    .locals 3

    .line 1
    const-string/jumbo v0, "throwable"

    .line 2
    .line 3
    .line 4
    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 5
    .line 6
    .line 7
    iget-object v0, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->b:Lcom/coupang/mobile/common/wrapper/CrashlyticsWrapper;

    .line 8
    .line 9
    invoke-interface {v0, p1}, Lcom/coupang/mobile/common/wrapper/CrashlyticsWrapper;->logException(Ljava/lang/Throwable;)V

    .line 10
    .line 11
    .line 12
    const-string v0, "release"

    .line 13
    .line 14
    const/4 v1, 0x1

    .line 15
    const-string v2, "qa"

    .line 16
    .line 17
    invoke-static {v2, v0, v1}, Lkotlin/text/StringsKt;->E(Ljava/lang/String;Ljava/lang/String;Z)Z

    .line 18
    .line 19
    .line 20
    move-result v0

    .line 21
    if-nez v0, :cond_0

    .line 22
    .line 23
    return-void

    .line 24
    :cond_0
    throw p1
.end method

.method public e(Ljava/lang/String;)Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;
    .locals 5

    .line 1
    const-string/jumbo v0, "url"

    .line 2
    .line 3
    .line 4
    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 5
    .line 6
    .line 7
    iget-object v0, p0, Lcom/coupang/mobile/common/network/SignatureSdkFacadeImpl;->e:Lkotlin/text/Regex;

    .line 8
    .line 9
    invoke-virtual {v0, p1}, Lkotlin/text/Regex;->matches(Ljava/lang/CharSequence;)Z

    .line 10
    .line 11
    .line 12
    move-result v0

    .line 13
    if-nez v0, :cond_0

    .line 14
    .line 15
    const/4 p1, 0x0

    .line 16
    return-object p1

    .line 17
    :cond_0
    sget-object v0, Lokhttp3/HttpUrl;->Companion:Lokhttp3/HttpUrl$Companion;

    .line 18
    .line 19
    invoke-virtual {v0, p1}, Lokhttp3/HttpUrl$Companion;->get(Ljava/lang/String;)Lokhttp3/HttpUrl;

    .line 20
    .line 21
    .line 22
    move-result-object p1

    .line 23
    new-instance v0, Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;

    .line 24
    .line 25
    invoke-virtual {p1}, Lokhttp3/HttpUrl;->host()Ljava/lang/String;

    .line 26
    .line 27
    .line 28
    move-result-object v1

    invoke-virtual {p1}, Lokhttp3/HttpUrl;->encodedQuery()Ljava/lang/String;

    move-result-object v2

    .line 29
    invoke-virtual {p1}, Lokhttp3/HttpUrl;->encodedPath()Ljava/lang/String;

    .line 30
    .line 31
    .line 32
    move-result-object p1

    if-eqz v2, :cond_noq

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "?"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :cond_noq


    .line 33
    invoke-direct {v0, v1, p1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    :try_start_lg
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "SIGPATH host="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " path="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "CPSIGPATH"

    invoke-static {v3, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_lg
    .catch Ljava/lang/Throwable; {:try_start_lg .. :try_end_lg} :catch_lg

    goto :lg_ok

    :catch_lg
    move-exception v2

    :lg_ok
    .line 34
    .line 35
    .line 36
    return-object v0
.end method
