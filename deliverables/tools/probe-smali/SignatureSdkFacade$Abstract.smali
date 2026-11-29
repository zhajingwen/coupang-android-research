.class public abstract Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;
.super Ljava/lang/Object;
.source "SourceFile"

# interfaces
.implements Lcom/coupang/mobile/signature/SignatureSdkFacade;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coupang/mobile/signature/SignatureSdkFacade;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x409
    name = "Abstract"
.end annotation

.annotation build Lkotlin/jvm/internal/SourceDebugExtension;
    value = {
        "SMAP\nSignatureSdkFacade.kt\nKotlin\n*S Kotlin\n*F\n+ 1 SignatureSdkFacade.kt\ncom/coupang/mobile/signature/SignatureSdkFacade$Abstract\n+ 2 fake.kt\nkotlin/jvm/internal/FakeKt\n*L\n1#1,202:1\n1#2:203\n*E\n"
    }
.end annotation


# instance fields
.field private final a:Lcom/coupang/mobile/signature/SignatureGenerator;


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2
    .line 3
    .line 4
    new-instance v0, Lcom/coupang/mobile/signature/SignatureGeneratorImpl;

    .line 5
    .line 6
    invoke-direct {v0}, Lcom/coupang/mobile/signature/SignatureGeneratorImpl;-><init>()V

    .line 7
    .line 8
    .line 9
    iput-object v0, p0, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->a:Lcom/coupang/mobile/signature/SignatureGenerator;

    .line 10
    .line 11
    return-void
.end method

.method public static synthetic a(Ljava/lang/String;)Ljava/lang/CharSequence;
    .locals 0

    .line 1
    invoke-static {p0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->g(Ljava/lang/String;)Ljava/lang/CharSequence;

    move-result-object p0

    return-object p0
.end method

.method private final f(Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;)Ljava/lang/String;
    .locals 13

    .line 1
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;->c()Ljava/lang/String;

    .line 2
    .line 3
    .line 4
    move-result-object v0

    .line 5
    invoke-virtual {p0, v0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->e(Ljava/lang/String;)Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;

    .line 6
    .line 7
    .line 8
    move-result-object v0

    .line 9
    if-nez v0, :cond_0

    .line 10
    .line 11
    const/4 p1, 0x0

    .line 12
    return-object p1

    .line 13
    :cond_0
    invoke-virtual {v0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;->a()Ljava/lang/String;

    .line 14
    .line 15
    .line 16
    move-result-object v1

    .line 17
    invoke-virtual {v0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;->b()Ljava/lang/String;

    .line 18
    .line 19
    .line 20
    move-result-object v0

    .line 21
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;->a()Ljava/util/Map;

    .line 22
    .line 23
    .line 24
    move-result-object v2

    .line 25
    invoke-static {v2}, Lcom/coupang/mobile/signature/CaseInsensitiveCollectionsKt;->a(Ljava/util/Map;)Ljava/util/Map;

    .line 26
    .line 27
    .line 28
    move-result-object v2

    .line 29
    const/16 v3, 0xe

    .line 30
    .line 31
    new-array v3, v3, [Ljava/lang/String;

    .line 32
    .line 33
    const/4 v4, 0x0

    .line 34
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;->b()Ljava/lang/String;

    .line 35
    .line 36
    .line 37
    move-result-object p1

    .line 38
    aput-object p1, v3, v4

    .line 39
    .line 40
    const/4 p1, 0x1

    .line 41
    aput-object v1, v3, p1

    .line 42
    .line 43
    const/4 p1, 0x2

    .line 44
    aput-object v0, v3, p1

    .line 45
    .line 46
    const-string p1, "coupang-app"

    .line 47
    .line 48
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 49
    .line 50
    .line 51
    move-result-object p1

    .line 52
    const/4 v0, 0x3

    .line 53
    aput-object p1, v3, v0

    .line 54
    .line 55
    const-string/jumbo p1, "x-coupang-font-scale"

    .line 56
    .line 57
    .line 58
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 59
    .line 60
    .line 61
    move-result-object p1

    .line 62
    const/4 v0, 0x4

    .line 63
    aput-object p1, v3, v0

    .line 64
    .line 65
    const-string/jumbo p1, "x-coupang-app-request"

    .line 66
    .line 67
    .line 68
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 69
    .line 70
    .line 71
    move-result-object p1

    .line 72
    const/4 v0, 0x5

    .line 73
    aput-object p1, v3, v0

    .line 74
    .line 75
    const-string/jumbo p1, "x-cp-app-req-time"

    .line 76
    .line 77
    .line 78
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 79
    .line 80
    .line 81
    move-result-object p1

    .line 82
    const/4 v0, 0x6

    .line 83
    aput-object p1, v3, v0

    .line 84
    .line 85
    const-string/jumbo p1, "x-coupang-target-market"

    .line 86
    .line 87
    .line 88
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 89
    .line 90
    .line 91
    move-result-object p1

    .line 92
    const/4 v0, 0x7

    .line 93
    aput-object p1, v3, v0

    .line 94
    .line 95
    const-string/jumbo p1, "x-coupang-app-name"

    .line 96
    .line 97
    .line 98
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 99
    .line 100
    .line 101
    move-result-object p1

    .line 102
    const/16 v0, 0x8

    .line 103
    .line 104
    aput-object p1, v3, v0

    .line 105
    .line 106
    const-string/jumbo p1, "x-cp-app-id"

    .line 107
    .line 108
    .line 109
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 110
    .line 111
    .line 112
    move-result-object p1

    .line 113
    const/16 v0, 0x9

    .line 114
    .line 115
    aput-object p1, v3, v0

    .line 116
    .line 117
    const-string/jumbo p1, "x-cmg-dco"

    .line 118
    .line 119
    .line 120
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 121
    .line 122
    .line 123
    move-result-object p1

    .line 124
    const/16 v0, 0xa

    .line 125
    .line 126
    aput-object p1, v3, v0

    .line 127
    .line 128
    const-string/jumbo p1, "x-coupang-origin-region"

    .line 129
    .line 130
    .line 131
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 132
    .line 133
    .line 134
    move-result-object p1

    .line 135
    const/16 v0, 0xb

    .line 136
    .line 137
    aput-object p1, v3, v0

    .line 138
    .line 139
    const-string/jumbo p1, "x-coupang-accept-language"

    .line 140
    .line 141
    .line 142
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 143
    .line 144
    .line 145
    move-result-object p1

    .line 146
    const/16 v0, 0xc

    .line 147
    .line 148
    aput-object p1, v3, v0

    .line 149
    .line 150
    const-string p1, "authorization"

    .line 151
    .line 152
    invoke-interface {v2, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    .line 153
    .line 154
    .line 155
    move-result-object p1

    .line 156
    const/16 v0, 0xd

    .line 157
    .line 158
    aput-object p1, v3, v0

    .line 159
    .line 160
    invoke-static {v3}, Lkotlin/collections/CollectionsKt;->q([Ljava/lang/Object;)Ljava/util/List;

    .line 161
    .line 162
    .line 163
    move-result-object v4

    .line 164
    new-instance v10, Lcom/coupang/mobile/signature/h;

    .line 165
    .line 166
    invoke-direct {v10}, Lcom/coupang/mobile/signature/h;-><init>()V

    .line 167
    .line 168
    .line 169
    const/16 v11, 0x1e

    .line 170
    .line 171
    const/4 v12, 0x0

    .line 172
    const-string/jumbo v5, "|"

    .line 173
    .line 174
    .line 175
    const/4 v6, 0x0

    .line 176
    const/4 v7, 0x0

    .line 177
    const/4 v8, 0x0

    .line 178
    const/4 v9, 0x0

    .line 179
    invoke-static/range {v4 .. v12}, Lkotlin/collections/CollectionsKt;->I0(Ljava/lang/Iterable;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Ljava/lang/CharSequence;ILjava/lang/CharSequence;Lkotlin/jvm/functions/Function1;ILjava/lang/Object;)Ljava/lang/String;

    .line 180
    .line 181
    .line 182
    move-result-object p1

    .line 183
    return-object p1
.end method

.method private static final g(Ljava/lang/String;)Ljava/lang/CharSequence;
    .locals 1

    .line 1
    if-nez p0, :cond_0

    .line 2
    .line 3
    const-string p0, ""

    .line 4
    .line 5
    :cond_0
    invoke-interface {p0}, Ljava/lang/CharSequence;->length()I

    .line 6
    .line 7
    .line 8
    move-result v0

    .line 9
    if-nez v0, :cond_1

    .line 10
    .line 11
    const-string p0, "-"

    .line 12
    .line 13
    :cond_1
    return-object p0
.end method


# virtual methods
.method protected abstract b()Ljava/lang/String;
.end method

.method protected abstract c()Ljava/lang/String;
.end method

.method protected abstract d(Ljava/lang/Throwable;)V
.end method

.method protected abstract e(Ljava/lang/String;)Lcom/coupang/mobile/signature/SignatureSdkFacade$UrlParsed;
.end method

.method public generateSignature(Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;)Ljava/lang/String;
    .locals 8

    .line 1
    const-string v0, ""

    .line 2
    .line 3
    const-string v1, "params"

    .line 4
    .line 5
    invoke-static {p1, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 6
    .line 7
    .line 8
    :try_start_0
    sget-object v1, Lkotlin/Result;->Companion:Lkotlin/Result$Companion;

    .line 9
    .line 10
    iget-object v2, p0, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->a:Lcom/coupang/mobile/signature/SignatureGenerator;

    .line 11
    .line 12
    invoke-direct {p0, p1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->f(Lcom/coupang/mobile/signature/SignatureSdkFacade$Params;)Ljava/lang/String;

    .line 13
    .line 14
    .line 15
    move-result-object v3

    .line 16
    if-nez v3, :cond_0

    .line 17
    .line 18
    return-object v0

    .line 19
    :cond_0
    invoke-virtual {p0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->b()Ljava/lang/String;

    .line 20
    .line 21
    .line 22
    move-result-object v4

    .line 23
    invoke-virtual {p0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->c()Ljava/lang/String;

    .line 24
    .line 25
    .line 26
    move-result-object v5

    .line 27
    invoke-virtual {p0}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->getAlgorithmVersion()Ljava/lang/String;

    .line 28
    .line 29
    .line 30
    move-result-object v7

    .line 31
    const/4 v6, 0x1

    .line 32
    invoke-interface/range {v2 .. v7}, Lcom/coupang/mobile/signature/SignatureGenerator;->signData(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;)Lcom/coupang/mobile/signature/SignResult;

    .line 33
    .line 34
    .line 35
    move-result-object p1

    .line 36
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignResult;->a()I

    .line 37
    .line 38
    .line 39
    move-result v1

    .line 40
    if-nez v1, :cond_1

    .line 41
    .line 42
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignResult;->b()Ljava/lang/String;

    .line 43
    .line 44
    .line 45
    move-result-object p1

    .line 46
    invoke-static {p1}, Lkotlin/Result;->constructor-impl(Ljava/lang/Object;)Ljava/lang/Object;

    .line 47
    .line 48
    .line 49
    move-result-object p1

    .line 50
    goto :goto_1

    .line 51
    :catchall_0
    move-exception p1

    .line 52
    goto :goto_0

    .line 53
    :cond_1
    new-instance v1, Lcom/coupang/mobile/signature/SignatureSdkFacade$Exception;

    .line 54
    .line 55
    invoke-virtual {p1}, Lcom/coupang/mobile/signature/SignResult;->c()Ljava/lang/String;

    .line 56
    .line 57
    .line 58
    move-result-object p1

    .line 59
    const/4 v2, 0x2

    .line 60
    const/4 v3, 0x0

    .line 61
    invoke-direct {v1, p1, v3, v2, v3}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Exception;-><init>(Ljava/lang/String;Ljava/lang/Throwable;ILkotlin/jvm/internal/DefaultConstructorMarker;)V

    .line 62
    .line 63
    .line 64
    throw v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 65
    :goto_0
    sget-object v1, Lkotlin/Result;->Companion:Lkotlin/Result$Companion;

    .line 66
    .line 67
    invoke-static {p1}, Lkotlin/ResultKt;->a(Ljava/lang/Throwable;)Ljava/lang/Object;

    .line 68
    .line 69
    .line 70
    move-result-object p1

    .line 71
    invoke-static {p1}, Lkotlin/Result;->constructor-impl(Ljava/lang/Object;)Ljava/lang/Object;

    .line 72
    .line 73
    .line 74
    move-result-object p1

    .line 75
    :goto_1
    invoke-static {p1}, Lkotlin/Result;->exceptionOrNull-impl(Ljava/lang/Object;)Ljava/lang/Throwable;

    .line 76
    .line 77
    .line 78
    move-result-object v1

    .line 79
    if-eqz v1, :cond_2

    .line 80
    .line 81
    invoke-virtual {p0, v1}, Lcom/coupang/mobile/signature/SignatureSdkFacade$Abstract;->d(Ljava/lang/Throwable;)V

    .line 82
    .line 83
    .line 84
    :cond_2
    invoke-static {p1}, Lkotlin/Result;->exceptionOrNull-impl(Ljava/lang/Object;)Ljava/lang/Throwable;

    .line 85
    .line 86
    .line 87
    move-result-object v1

    .line 88
    if-nez v1, :cond_3

    .line 89
    .line 90
    move-object v0, p1

    .line 91
    :cond_3
    check-cast v0, Ljava/lang/String;

    .line 92
    .line 93
    return-object v0
.end method

.method protected getAlgorithmVersion()Ljava/lang/String;
    .locals 1

    .line 1
    const-string v0, "1.1.0"

    return-object v0
.end method
