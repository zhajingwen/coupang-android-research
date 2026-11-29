.class public Lcom/coupang/mobile/network/http2/OkHttpStack;
.super Lcom/android/volley/toolbox/BaseHttpStack;
.source "SourceFile"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;,
        Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;,
        Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;,
        Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityRestoringInputStream;,
        Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityCancellableResponseBodyInputStream;,
        Lcom/coupang/mobile/network/http2/OkHttpStack$CancelableStream;
    }
.end annotation


# static fields
.field private static volatile c:Z = false


# instance fields
.field private a:Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;

.field private final b:Lokhttp3/OkHttpClient;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method public constructor <init>(Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/EventListener$Factory;Lokhttp3/Authenticator;)V
    .locals 1

    .line 1
    invoke-direct {p0}, Lcom/android/volley/toolbox/BaseHttpStack;-><init>()V

    .line 2
    .line 3
    .line 4
    new-instance v0, Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;

    .line 5
    .line 6
    invoke-direct {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;-><init>()V

    .line 7
    .line 8
    .line 9
    iput-object v0, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->a:Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;

    .line 10
    .line 11
    invoke-direct/range {p0 .. p6}, Lcom/coupang/mobile/network/http2/OkHttpStack;->b(Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/EventListener$Factory;Lokhttp3/Authenticator;)Lokhttp3/OkHttpClient;

    .line 12
    .line 13
    .line 14
    move-result-object p1

    .line 15
    iput-object p1, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->b:Lokhttp3/OkHttpClient;

    .line 16
    .line 17
    return-void
.end method

.method private a(Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/EventListener$Factory;)Lokhttp3/OkHttpClient;
    .locals 6

    .line 1
    sget-object v0, Lcom/coupang/mobile/network/http2/OkHttpWarmer;->INSTANCE:Lcom/coupang/mobile/network/http2/OkHttpWarmer;

    .line 2
    .line 3
    invoke-virtual {v0}, Lcom/coupang/mobile/network/http2/OkHttpWarmer;->f()Lokhttp3/OkHttpClient$Builder;

    .line 4
    .line 5
    .line 6
    move-result-object v1

    .line 7
    if-eqz v1, :cond_0

    .line 8
    .line 9
    goto :goto_0

    .line 10
    :cond_0
    new-instance v1, Lokhttp3/OkHttpClient$Builder;

    .line 11
    .line 12
    invoke-direct {v1}, Lokhttp3/OkHttpClient$Builder;-><init>()V

    .line 13
    .line 14
    .line 15
    :goto_0
    const/4 v2, 0x1

    .line 16
    invoke-virtual {v1, v2}, Lokhttp3/OkHttpClient$Builder;->followRedirects(Z)Lokhttp3/OkHttpClient$Builder;

    .line 17
    .line 18
    .line 19
    move-result-object v3

    .line 20
    invoke-virtual {v3, v2}, Lokhttp3/OkHttpClient$Builder;->followSslRedirects(Z)Lokhttp3/OkHttpClient$Builder;

    .line 21
    .line 22
    .line 23
    move-result-object v3

    .line 24
    invoke-virtual {v3, v2}, Lokhttp3/OkHttpClient$Builder;->retryOnConnectionFailure(Z)Lokhttp3/OkHttpClient$Builder;

    .line 25
    .line 26
    .line 27
    move-result-object v2

    .line 28
    iget-object v3, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->a:Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;

    .line 29
    .line 30
    invoke-virtual {v2, v3}, Lokhttp3/OkHttpClient$Builder;->addInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 31
    .line 32
    .line 33
    move-result-object v2

    .line 34
    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    .line 35
    .line 36
    const-wide/16 v4, 0x5

    .line 37
    .line 38
    invoke-virtual {v2, v4, v5, v3}, Lokhttp3/OkHttpClient$Builder;->connectTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    .line 39
    .line 40
    .line 41
    move-result-object v2

    .line 42
    invoke-virtual {v2, v4, v5, v3}, Lokhttp3/OkHttpClient$Builder;->writeTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    .line 43
    .line 44
    .line 45
    move-result-object v2

    .line 46
    invoke-virtual {v2, v4, v5, v3}, Lokhttp3/OkHttpClient$Builder;->readTimeout(JLjava/util/concurrent/TimeUnit;)Lokhttp3/OkHttpClient$Builder;

    .line 47
    .line 48
    .line 49
    invoke-virtual {v0}, Lcom/coupang/mobile/network/http2/OkHttpWarmer;->g()Z

    .line 50
    .line 51
    .line 52
    move-result v2

    .line 53
    if-eqz v2, :cond_1

    .line 54
    .line 55
    invoke-virtual {v0}, Lcom/coupang/mobile/network/http2/OkHttpWarmer;->e()Lokhttp3/ConnectionPool;

    .line 56
    .line 57
    .line 58
    move-result-object v0

    .line 59
    invoke-virtual {v1, v0}, Lokhttp3/OkHttpClient$Builder;->connectionPool(Lokhttp3/ConnectionPool;)Lokhttp3/OkHttpClient$Builder;

    .line 60
    .line 61
    .line 62
    :cond_1
    invoke-interface {p2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    .line 63
    .line 64
    .line 65
    move-result-object p2

    .line 66
    :goto_1
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    .line 67
    .line 68
    .line 69
    move-result v0

    .line 70
    if-eqz v0, :cond_2

    .line 71
    .line 72
    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 73
    .line 74
    .line 75
    move-result-object v0

    .line 76
    check-cast v0, Lokhttp3/Interceptor;

    .line 77
    .line 78
    invoke-virtual {v1, v0}, Lokhttp3/OkHttpClient$Builder;->addInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 79
    .line 80
    .line 81
    goto :goto_1

    .line 82
    :cond_2
    if-eqz p1, :cond_3

    .line 83
    .line 84
    invoke-virtual {v1, p1}, Lokhttp3/OkHttpClient$Builder;->addInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 85
    .line 86
    .line 87
    :cond_3
    invoke-interface {p4}, Ljava/util/List;->isEmpty()Z

    .line 88
    .line 89
    .line 90
    move-result p1

    .line 91
    if-nez p1, :cond_4

    .line 92
    .line 93
    invoke-interface {p4}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    .line 94
    .line 95
    .line 96
    move-result-object p1

    .line 97
    :goto_2
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    .line 98
    .line 99
    .line 100
    move-result p2

    .line 101
    if-eqz p2, :cond_5

    .line 102
    .line 103
    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 104
    .line 105
    .line 106
    move-result-object p2

    .line 107
    check-cast p2, Lokhttp3/Interceptor;

    .line 108
    .line 109
    invoke-virtual {v1, p2}, Lokhttp3/OkHttpClient$Builder;->addNetworkInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 110
    .line 111
    .line 112
    goto :goto_2

    .line 113
    :cond_4
    if-eqz p3, :cond_5

    .line 114
    .line 115
    invoke-virtual {v1, p3}, Lokhttp3/OkHttpClient$Builder;->addNetworkInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 116
    .line 117
    .line 118
    :cond_5
    sget-object p1, Lcom/coupang/mobile/network/http2/ConnectionReuseTracker;->INSTANCE:Lcom/coupang/mobile/network/http2/ConnectionReuseTracker;

    .line 119
    .line 120
    invoke-virtual {p1}, Lcom/coupang/mobile/network/http2/ConnectionReuseTracker;->g()Lokhttp3/Interceptor;

    .line 121
    .line 122
    .line 123
    move-result-object p2

    .line 124
    invoke-virtual {v1, p2}, Lokhttp3/OkHttpClient$Builder;->addNetworkInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    .line 125
    .line 126
    .line 127
    invoke-virtual {p1}, Lcom/coupang/mobile/network/http2/ConnectionReuseTracker;->e()Lokhttp3/EventListener$Factory;

    .line 128
    .line 129
    .line 130
    move-result-object p1

    .line 131
    if-eqz p5, :cond_6

    .line 132
    .line 133
    new-instance p2, Lcom/coupang/mobile/network/core/EventListenerFactoryDelegate;

    .line 134
    .line 135
    invoke-direct {p2}, Lcom/coupang/mobile/network/core/EventListenerFactoryDelegate;-><init>()V

    .line 136
    .line 137
    .line 138
    invoke-virtual {p2, p1}, Lcom/coupang/mobile/network/core/EventListenerFactoryDelegate;->a(Lokhttp3/EventListener$Factory;)V

    .line 139
    .line 140
    .line 141
    invoke-virtual {p2, p5}, Lcom/coupang/mobile/network/core/EventListenerFactoryDelegate;->a(Lokhttp3/EventListener$Factory;)V

    .line 142
    .line 143
    .line 144
    new-instance p1, Lcom/coupang/mobile/network/http2/TTIEventListenerFactory;

    .line 145
    .line 146
    invoke-direct {p1}, Lcom/coupang/mobile/network/http2/TTIEventListenerFactory;-><init>()V

    .line 147
    .line 148
    .line 149
    invoke-virtual {p2, p1}, Lcom/coupang/mobile/network/core/EventListenerFactoryDelegate;->a(Lokhttp3/EventListener$Factory;)V

    .line 150
    .line 151
    .line 152
    invoke-virtual {v1, p2}, Lokhttp3/OkHttpClient$Builder;->eventListenerFactory(Lokhttp3/EventListener$Factory;)Lokhttp3/OkHttpClient$Builder;

    .line 153
    .line 154
    .line 155
    goto :goto_3

    .line 156
    :cond_6
    invoke-virtual {v1, p1}, Lokhttp3/OkHttpClient$Builder;->eventListenerFactory(Lokhttp3/EventListener$Factory;)Lokhttp3/OkHttpClient$Builder;

    .line 157
    .line 158
    .line 159
    :goto_3
    invoke-virtual {v1}, Lokhttp3/OkHttpClient$Builder;->build()Lokhttp3/OkHttpClient;

    .line 160
    .line 161
    .line 162
    move-result-object p1

    .line 163
    return-object p1
.end method

.method private b(Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/EventListener$Factory;Lokhttp3/Authenticator;)Lokhttp3/OkHttpClient;
    .locals 0

    .line 1
    invoke-direct/range {p0 .. p5}, Lcom/coupang/mobile/network/http2/OkHttpStack;->a(Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/Interceptor;Ljava/util/List;Lokhttp3/EventListener$Factory;)Lokhttp3/OkHttpClient;

    .line 2
    .line 3
    .line 4
    move-result-object p1

    .line 5
    if-nez p6, :cond_0

    .line 6
    .line 7
    return-object p1

    .line 8
    :cond_0
    invoke-virtual {p1}, Lokhttp3/OkHttpClient;->newBuilder()Lokhttp3/OkHttpClient$Builder;

    .line 9
    .line 10
    .line 11
    move-result-object p1

    .line 12
    invoke-virtual {p1, p6}, Lokhttp3/OkHttpClient$Builder;->authenticator(Lokhttp3/Authenticator;)Lokhttp3/OkHttpClient$Builder;

    .line 13
    .line 14
    .line 15
    move-result-object p1

    .line 16
    invoke-virtual {p1}, Lokhttp3/OkHttpClient$Builder;->build()Lokhttp3/OkHttpClient;

    .line 17
    .line 18
    .line 19
    move-result-object p1

    .line 20
    return-object p1
.end method

.method private static c(Lcom/android/volley/Request;)Lokhttp3/RequestBody;
    .locals 1

    .line 1
    invoke-virtual {p0}, Lcom/android/volley/Request;->getBody()[B

    .line 2
    .line 3
    .line 4
    move-result-object v0

    .line 5
    if-nez v0, :cond_0

    .line 6
    .line 7
    const/4 v0, 0x0

    .line 8
    new-array v0, v0, [B

    .line 9
    .line 10
    :cond_0
    invoke-virtual {p0}, Lcom/android/volley/Request;->getBodyContentType()Ljava/lang/String;

    .line 11
    .line 12
    .line 13
    move-result-object p0

    .line 14
    invoke-static {p0}, Lokhttp3/MediaType;->parse(Ljava/lang/String;)Lokhttp3/MediaType;

    .line 15
    .line 16
    .line 17
    move-result-object p0

    .line 18
    invoke-static {p0, v0}, Lokhttp3/RequestBody;->create(Lokhttp3/MediaType;[B)Lokhttp3/RequestBody;

    .line 19
    .line 20
    .line 21
    move-result-object p0

    .line 22
    return-object p0
.end method

.method private static convertHeaders(Ljava/util/Map;)Ljava/util/List;
    .locals 6

    .line 1
    new-instance v0, Ljava/util/ArrayList;

    .line 2
    .line 3
    invoke-interface {p0}, Ljava/util/Map;->size()I

    .line 4
    .line 5
    .line 6
    move-result v1

    .line 7
    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(I)V

    .line 8
    .line 9
    .line 10
    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    .line 11
    .line 12
    .line 13
    move-result-object p0

    .line 14
    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    .line 15
    .line 16
    .line 17
    move-result-object p0

    .line 18
    :cond_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    .line 19
    .line 20
    .line 21
    move-result v1

    .line 22
    if-eqz v1, :cond_1

    .line 23
    .line 24
    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 25
    .line 26
    .line 27
    move-result-object v1

    .line 28
    check-cast v1, Ljava/util/Map$Entry;

    .line 29
    .line 30
    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    .line 31
    .line 32
    .line 33
    move-result-object v2

    .line 34
    if-eqz v2, :cond_0

    .line 35
    .line 36
    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    .line 37
    .line 38
    .line 39
    move-result-object v2

    .line 40
    check-cast v2, Ljava/util/List;

    .line 41
    .line 42
    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    .line 43
    .line 44
    .line 45
    move-result-object v2

    .line 46
    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    .line 47
    .line 48
    .line 49
    move-result v3

    .line 50
    if-eqz v3, :cond_0

    .line 51
    .line 52
    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 53
    .line 54
    .line 55
    move-result-object v3

    .line 56
    check-cast v3, Ljava/lang/String;

    .line 57
    .line 58
    new-instance v4, Lcom/android/volley/Header;

    .line 59
    .line 60
    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    .line 61
    .line 62
    .line 63
    move-result-object v5

    .line 64
    check-cast v5, Ljava/lang/String;

    .line 65
    .line 66
    invoke-direct {v4, v5, v3}, Lcom/android/volley/Header;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    .line 67
    .line 68
    .line 69
    invoke-interface {v0, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 70
    .line 71
    .line 72
    goto :goto_0

    .line 73
    :cond_1
    return-object v0
.end method

.method public static d(Z)V
    .locals 0

    .line 1
    sput-boolean p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->c:Z

    .line 2
    .line 3
    return-void
.end method

.method private e(Lcom/android/volley/Request;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;
    .locals 8

    .line 1
    move-object v0, p1

    .line 2
    check-cast v0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 3
    .line 4
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/VolleyRequest;->c()Lcom/coupang/mobile/network/NetworkRequestPriority;

    .line 5
    .line 6
    .line 7
    move-result-object v0

    .line 8
    invoke-static {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority;->a(Lcom/coupang/mobile/network/NetworkRequestPriority;)Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;

    .line 9
    .line 10
    .line 11
    move-result-object v0

    .line 12
    :try_start_0
    invoke-static {p2}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/Call;)Lokhttp3/Response;

    .line 13
    .line 14
    .line 15
    move-result-object v3

    :try_start_cpnet2
    new-instance v7, Ljava/lang/StringBuilder;
    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v3}, Lokhttp3/Response;->code()I
    move-result v6
    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v6, " "
    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Lokhttp3/Response;->request()Lokhttp3/Request;
    move-result-object v6
    invoke-virtual {v6}, Lokhttp3/Request;->url()Lokhttp3/HttpUrl;
    move-result-object v6
    invoke-virtual {v6}, Lokhttp3/HttpUrl;->toString()Ljava/lang/String;
    move-result-object v6
    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v6
    const-string v7, "CPNET"
    invoke-static {v7, v6}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_cpnet2
    .catch Ljava/lang/Throwable; {:try_start_cpnet2 .. :try_end_cpnet2} :catch_cpnet2

    goto :cpnet2_ok
    :catch_cpnet2
    move-exception v6
    :cpnet2_ok

    .line 16
    invoke-virtual {p1}, Lcom/android/volley/Request;->getMethod()I

    .line 17
    .line 18
    .line 19
    move-result p2

    .line 20
    invoke-virtual {v3}, Lokhttp3/Response;->code()I

    .line 21
    .line 22
    .line 23
    move-result v1

    .line 24
    invoke-static {p2, v1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->hasResponseBody(II)Z

    .line 25
    .line 26
    .line 27
    move-result p2

    .line 28
    if-nez p2, :cond_0

    .line 29
    .line 30
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 31
    .line 32
    .line 33
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 34
    .line 35
    invoke-virtual {v3}, Lokhttp3/Response;->code()I

    .line 36
    .line 37
    .line 38
    move-result p2

    .line 39
    invoke-virtual {v3}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 40
    .line 41
    .line 42
    move-result-object v1

    .line 43
    invoke-virtual {v1}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 44
    .line 45
    .line 46
    move-result-object v1

    .line 47
    invoke-static {v1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 48
    .line 49
    .line 50
    move-result-object v1

    .line 51
    invoke-direct {p1, p2, v1}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 52
    .line 53
    .line 54
    return-object p1

    .line 55
    :catch_0
    move-exception p1

    .line 56
    goto :goto_0

    .line 57
    :catch_1
    move-exception p1

    .line 58
    goto :goto_0

    .line 59
    :catch_2
    move-exception p1

    .line 60
    goto :goto_0

    .line 61
    :cond_0
    invoke-virtual {v3}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    .line 62
    .line 63
    .line 64
    move-result-object v4

    .line 65
    if-nez v4, :cond_1

    .line 66
    .line 67
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 68
    .line 69
    .line 70
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 71
    .line 72
    invoke-virtual {v3}, Lokhttp3/Response;->code()I

    .line 73
    .line 74
    .line 75
    move-result p2

    .line 76
    invoke-virtual {v3}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 77
    .line 78
    .line 79
    move-result-object v1

    .line 80
    invoke-virtual {v1}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 81
    .line 82
    .line 83
    move-result-object v1

    .line 84
    invoke-static {v1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 85
    .line 86
    .line 87
    move-result-object v1

    .line 88
    invoke-direct {p1, p2, v1}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 89
    .line 90
    .line 91
    return-object p1

    .line 92
    :cond_1
    invoke-virtual {v4}, Lokhttp3/ResponseBody;->contentLength()J

    .line 93
    .line 94
    .line 95
    move-result-wide v6

    .line 96
    new-instance v5, Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityRestoringInputStream;

    .line 97
    .line 98
    invoke-virtual {v4}, Lokhttp3/ResponseBody;->byteStream()Ljava/io/InputStream;

    .line 99
    .line 100
    .line 101
    move-result-object p2

    .line 102
    invoke-direct {v5, p2, v0}, Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityRestoringInputStream;-><init>(Ljava/io/InputStream;Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;)V

    .line 103
    .line 104
    .line 105
    move-object v1, p0

    .line 106
    move-object v2, p1

    .line 107
    invoke-direct/range {v1 .. v7}, Lcom/coupang/mobile/network/http2/OkHttpStack;->n(Lcom/android/volley/Request;Lokhttp3/Response;Lokhttp3/ResponseBody;Ljava/io/InputStream;J)Lcom/android/volley/toolbox/HttpResponse;

    .line 108
    .line 109
    .line 110
    move-result-object p1
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/Error; {:try_start_0 .. :try_end_0} :catch_0

    .line 111
    return-object p1

    .line 112
    :goto_0
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 113
    .line 114
    .line 115
    throw p1
.end method

.method private f(Lcom/coupang/mobile/network/core/VolleyRequest;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;
    .locals 9

    .line 1
    invoke-virtual {p1}, Lcom/android/volley/Request;->isCanceled()Z

    .line 2
    .line 3
    .line 4
    move-result v0

    .line 5
    if-nez v0, :cond_2

    .line 6
    .line 7
    new-instance v0, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;

    .line 8
    .line 9
    const/4 v1, 0x0

    .line 10
    invoke-direct {v0, p2, v1}, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;-><init>(Lokhttp3/Call;Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;)V

    .line 11
    .line 12
    .line 13
    invoke-virtual {p1, v0}, Lcom/coupang/mobile/network/core/VolleyRequest;->m(Ljava/lang/Runnable;)V

    .line 14
    .line 15
    .line 16
    :try_start_0
    invoke-static {p2}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/Call;)Lokhttp3/Response;

    .line 17
    .line 18
    .line 19
    move-result-object v4
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 20
    invoke-virtual {p1}, Lcom/android/volley/Request;->getMethod()I

    .line 21
    .line 22
    .line 23
    move-result v0

    .line 24
    invoke-virtual {v4}, Lokhttp3/Response;->code()I

    .line 25
    .line 26
    .line 27
    move-result v1

    .line 28
    invoke-static {v0, v1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->hasResponseBody(II)Z

    .line 29
    .line 30
    .line 31
    move-result v0

    .line 32
    if-nez v0, :cond_0

    .line 33
    .line 34
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 35
    .line 36
    .line 37
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 38
    .line 39
    invoke-virtual {v4}, Lokhttp3/Response;->code()I

    .line 40
    .line 41
    .line 42
    move-result p2

    .line 43
    invoke-virtual {v4}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 44
    .line 45
    .line 46
    move-result-object v0

    .line 47
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 48
    .line 49
    .line 50
    move-result-object v0

    .line 51
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 52
    .line 53
    .line 54
    move-result-object v0

    .line 55
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 56
    .line 57
    .line 58
    return-object p1

    .line 59
    :cond_0
    invoke-virtual {v4}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    .line 60
    .line 61
    .line 62
    move-result-object v5

    .line 63
    if-nez v5, :cond_1

    .line 64
    .line 65
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 66
    .line 67
    .line 68
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 69
    .line 70
    invoke-virtual {v4}, Lokhttp3/Response;->code()I

    .line 71
    .line 72
    .line 73
    move-result p2

    .line 74
    invoke-virtual {v4}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 75
    .line 76
    .line 77
    move-result-object v0

    .line 78
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 79
    .line 80
    .line 81
    move-result-object v0

    .line 82
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 83
    .line 84
    .line 85
    move-result-object v0

    .line 86
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 87
    .line 88
    .line 89
    return-object p1

    .line 90
    :cond_1
    new-instance v6, Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;

    .line 91
    .line 92
    invoke-direct {v6, p1, p2, v5}, Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;-><init>(Lcom/android/volley/Request;Lokhttp3/Call;Lokhttp3/ResponseBody;)V

    .line 93
    .line 94
    .line 95
    new-instance v0, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;

    .line 96
    .line 97
    invoke-direct {v0, p2, v6}, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;-><init>(Lokhttp3/Call;Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;)V

    .line 98
    .line 99
    .line 100
    invoke-virtual {p1, v0}, Lcom/coupang/mobile/network/core/VolleyRequest;->m(Ljava/lang/Runnable;)V

    .line 101
    .line 102
    .line 103
    invoke-virtual {v5}, Lokhttp3/ResponseBody;->contentLength()J

    .line 104
    .line 105
    .line 106
    move-result-wide v7

    .line 107
    move-object v2, p0

    .line 108
    move-object v3, p1

    .line 109
    invoke-direct/range {v2 .. v8}, Lcom/coupang/mobile/network/http2/OkHttpStack;->n(Lcom/android/volley/Request;Lokhttp3/Response;Lokhttp3/ResponseBody;Ljava/io/InputStream;J)Lcom/android/volley/toolbox/HttpResponse;

    .line 110
    .line 111
    .line 112
    move-result-object p1

    .line 113
    return-object p1

    .line 114
    :catch_0
    move-exception p2

    .line 115
    goto :goto_0

    .line 116
    :catch_1
    move-exception p2

    .line 117
    :goto_0
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 118
    .line 119
    .line 120
    throw p2

    .line 121
    :cond_2
    new-instance p1, Ljava/io/IOException;

    .line 122
    .line 123
    const-string p2, "Request cancelled"

    .line 124
    .line 125
    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    .line 126
    .line 127
    .line 128
    throw p1
.end method

.method private g(Lcom/coupang/mobile/network/core/VolleyRequest;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;
    .locals 10

    .line 1
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->c()Lcom/coupang/mobile/network/NetworkRequestPriority;

    .line 2
    .line 3
    .line 4
    move-result-object v0

    .line 5
    invoke-static {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority;->a(Lcom/coupang/mobile/network/NetworkRequestPriority;)Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;

    .line 6
    .line 7
    .line 8
    move-result-object v0

    .line 9
    invoke-virtual {p1}, Lcom/android/volley/Request;->isCanceled()Z

    .line 10
    .line 11
    .line 12
    move-result v1

    .line 13
    if-nez v1, :cond_2

    .line 14
    .line 15
    new-instance v1, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;

    .line 16
    .line 17
    const/4 v2, 0x0

    .line 18
    invoke-direct {v1, p2, v2}, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;-><init>(Lokhttp3/Call;Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;)V

    .line 19
    .line 20
    .line 21
    invoke-virtual {p1, v1}, Lcom/coupang/mobile/network/core/VolleyRequest;->m(Ljava/lang/Runnable;)V

    .line 22
    .line 23
    .line 24
    :try_start_0
    invoke-static {p2}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/Call;)Lokhttp3/Response;

    .line 25
    .line 26
    .line 27
    move-result-object v5
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/Error; {:try_start_0 .. :try_end_0} :catch_0

    .line 28
    invoke-virtual {p1}, Lcom/android/volley/Request;->getMethod()I

    .line 29
    .line 30
    .line 31
    move-result v1

    .line 32
    invoke-virtual {v5}, Lokhttp3/Response;->code()I

    .line 33
    .line 34
    .line 35
    move-result v2

    .line 36
    invoke-static {v1, v2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->hasResponseBody(II)Z

    .line 37
    .line 38
    .line 39
    move-result v1

    .line 40
    if-nez v1, :cond_0

    .line 41
    .line 42
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 43
    .line 44
    .line 45
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 46
    .line 47
    .line 48
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 49
    .line 50
    invoke-virtual {v5}, Lokhttp3/Response;->code()I

    .line 51
    .line 52
    .line 53
    move-result p2

    .line 54
    invoke-virtual {v5}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 55
    .line 56
    .line 57
    move-result-object v0

    .line 58
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 59
    .line 60
    .line 61
    move-result-object v0

    .line 62
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 63
    .line 64
    .line 65
    move-result-object v0

    .line 66
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 67
    .line 68
    .line 69
    return-object p1

    .line 70
    :cond_0
    invoke-virtual {v5}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    .line 71
    .line 72
    .line 73
    move-result-object v6

    .line 74
    if-nez v6, :cond_1

    .line 75
    .line 76
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 77
    .line 78
    .line 79
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 80
    .line 81
    .line 82
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 83
    .line 84
    invoke-virtual {v5}, Lokhttp3/Response;->code()I

    .line 85
    .line 86
    .line 87
    move-result p2

    .line 88
    invoke-virtual {v5}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 89
    .line 90
    .line 91
    move-result-object v0

    .line 92
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 93
    .line 94
    .line 95
    move-result-object v0

    .line 96
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 97
    .line 98
    .line 99
    move-result-object v0

    .line 100
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 101
    .line 102
    .line 103
    return-object p1

    .line 104
    :cond_1
    new-instance v7, Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityCancellableResponseBodyInputStream;

    .line 105
    .line 106
    invoke-direct {v7, p1, p2, v6, v0}, Lcom/coupang/mobile/network/http2/OkHttpStack$PriorityCancellableResponseBodyInputStream;-><init>(Lcom/android/volley/Request;Lokhttp3/Call;Lokhttp3/ResponseBody;Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;)V

    .line 107
    .line 108
    .line 109
    new-instance v0, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;

    .line 110
    .line 111
    invoke-direct {v0, p2, v7}, Lcom/coupang/mobile/network/http2/OkHttpStack$CallCanceller;-><init>(Lokhttp3/Call;Lcom/coupang/mobile/network/http2/OkHttpStack$CancellableResponseBodyInputStream;)V

    .line 112
    .line 113
    .line 114
    invoke-virtual {p1, v0}, Lcom/coupang/mobile/network/core/VolleyRequest;->m(Ljava/lang/Runnable;)V

    .line 115
    .line 116
    .line 117
    invoke-virtual {v6}, Lokhttp3/ResponseBody;->contentLength()J

    .line 118
    .line 119
    .line 120
    move-result-wide v8

    .line 121
    move-object v3, p0

    .line 122
    move-object v4, p1

    .line 123
    invoke-direct/range {v3 .. v9}, Lcom/coupang/mobile/network/http2/OkHttpStack;->n(Lcom/android/volley/Request;Lokhttp3/Response;Lokhttp3/ResponseBody;Ljava/io/InputStream;J)Lcom/android/volley/toolbox/HttpResponse;

    .line 124
    .line 125
    .line 126
    move-result-object p1

    .line 127
    return-object p1

    .line 128
    :catch_0
    move-exception p2

    .line 129
    goto :goto_0

    .line 130
    :catch_1
    move-exception p2

    .line 131
    goto :goto_0

    .line 132
    :catch_2
    move-exception p2

    .line 133
    :goto_0
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->b()V

    .line 134
    .line 135
    .line 136
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 137
    .line 138
    .line 139
    throw p2

    .line 140
    :cond_2
    invoke-virtual {v0}, Lcom/coupang/mobile/network/core/NetworkThreadPriority$Scope;->close()V

    .line 141
    .line 142
    .line 143
    new-instance p1, Ljava/io/IOException;

    .line 144
    .line 145
    const-string p2, "Request cancelled"

    .line 146
    .line 147
    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    .line 148
    .line 149
    .line 150
    throw p1
.end method

.method private static h(Lcom/android/volley/Request;)Z
    .locals 1

    .line 1
    instance-of v0, p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 2
    .line 3
    if-eqz v0, :cond_0

    .line 4
    .line 5
    check-cast p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 6
    .line 7
    invoke-virtual {p0}, Lcom/coupang/mobile/network/core/VolleyRequest;->h()Z

    .line 8
    .line 9
    .line 10
    move-result p0

    .line 11
    if-eqz p0, :cond_0

    .line 12
    .line 13
    const/4 p0, 0x1

    .line 14
    goto :goto_0

    .line 15
    :cond_0
    const/4 p0, 0x0

    .line 16
    :goto_0
    return p0
.end method

.method private static hasResponseBody(II)Z
    .locals 1

    const/4 v0, 0x4

    if-eq p0, v0, :cond_1

    const/16 p0, 0x64

    if-gt p0, p1, :cond_0

    const/16 p0, 0xc8

    if-lt p1, p0, :cond_1

    :cond_0
    const/16 p0, 0xcc

    if-eq p1, p0, :cond_1

    const/16 p0, 0x130

    if-eq p1, p0, :cond_1

    const/4 p0, 0x1

    goto :goto_0

    :cond_1
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static i(Lcom/android/volley/Request;)Z
    .locals 1

    .line 1
    instance-of v0, p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 2
    .line 3
    if-eqz v0, :cond_0

    .line 4
    .line 5
    check-cast p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 6
    .line 7
    invoke-virtual {p0}, Lcom/coupang/mobile/network/core/VolleyRequest;->i()Z

    .line 8
    .line 9
    .line 10
    move-result p0

    .line 11
    if-eqz p0, :cond_0

    .line 12
    .line 13
    const/4 p0, 0x1

    .line 14
    goto :goto_0

    .line 15
    :cond_0
    const/4 p0, 0x0

    .line 16
    :goto_0
    return p0
.end method

.method private static j(Lcom/android/volley/Request;)Z
    .locals 1

    .line 1
    instance-of v0, p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 2
    .line 3
    if-eqz v0, :cond_0

    .line 4
    .line 5
    check-cast p0, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 6
    .line 7
    invoke-virtual {p0}, Lcom/coupang/mobile/network/core/VolleyRequest;->j()Z

    .line 8
    .line 9
    .line 10
    move-result p0

    .line 11
    if-eqz p0, :cond_0

    .line 12
    .line 13
    const/4 p0, 0x1

    .line 14
    goto :goto_0

    .line 15
    :cond_0
    const/4 p0, 0x0

    .line 16
    :goto_0
    return p0
.end method

.method public static k()Z
    .locals 1

    .line 1
    sget-boolean v0, Lcom/coupang/mobile/network/http2/OkHttpStack;->c:Z

    .line 2
    .line 3
    return v0
.end method

.method private static l(Lokhttp3/Request$Builder;Lcom/android/volley/Request;)V
    .locals 2

    .line 1
    invoke-virtual {p1}, Lcom/android/volley/Request;->getMethod()I

    .line 2
    .line 3
    .line 4
    move-result v0

    .line 5
    const/4 v1, 0x0

    .line 6
    packed-switch v0, :pswitch_data_0

    .line 7
    .line 8
    .line 9
    new-instance p0, Ljava/lang/IllegalStateException;

    .line 10
    .line 11
    const-string p1, "Unknown method type."

    .line 12
    .line 13
    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    .line 14
    .line 15
    .line 16
    throw p0

    .line 17
    :pswitch_0
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->c(Lcom/android/volley/Request;)Lokhttp3/RequestBody;

    .line 18
    .line 19
    .line 20
    move-result-object p1

    .line 21
    invoke-virtual {p0, p1}, Lokhttp3/Request$Builder;->patch(Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 22
    .line 23
    .line 24
    goto :goto_0

    .line 25
    :pswitch_1
    const-string p1, "TRACE"

    .line 26
    .line 27
    invoke-virtual {p0, p1, v1}, Lokhttp3/Request$Builder;->method(Ljava/lang/String;Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 28
    .line 29
    .line 30
    goto :goto_0

    .line 31
    :pswitch_2
    const-string p1, "OPTIONS"

    .line 32
    .line 33
    invoke-virtual {p0, p1, v1}, Lokhttp3/Request$Builder;->method(Ljava/lang/String;Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 34
    .line 35
    .line 36
    goto :goto_0

    .line 37
    :pswitch_3
    invoke-virtual {p0}, Lokhttp3/Request$Builder;->head()Lokhttp3/Request$Builder;

    .line 38
    .line 39
    .line 40
    goto :goto_0

    .line 41
    :pswitch_4
    invoke-virtual {p0}, Lokhttp3/Request$Builder;->delete()Lokhttp3/Request$Builder;

    .line 42
    .line 43
    .line 44
    goto :goto_0

    .line 45
    :pswitch_5
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->c(Lcom/android/volley/Request;)Lokhttp3/RequestBody;

    .line 46
    .line 47
    .line 48
    move-result-object p1

    .line 49
    invoke-virtual {p0, p1}, Lokhttp3/Request$Builder;->put(Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 50
    .line 51
    .line 52
    goto :goto_0

    .line 53
    :pswitch_6
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->c(Lcom/android/volley/Request;)Lokhttp3/RequestBody;

    .line 54
    .line 55
    .line 56
    move-result-object p1

    .line 57
    invoke-virtual {p0, p1}, Lokhttp3/Request$Builder;->post(Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 58
    .line 59
    .line 60
    goto :goto_0

    .line 61
    :pswitch_7
    invoke-virtual {p0}, Lokhttp3/Request$Builder;->get()Lokhttp3/Request$Builder;

    .line 62
    .line 63
    .line 64
    goto :goto_0

    .line 65
    :pswitch_8
    invoke-virtual {p1}, Lcom/android/volley/Request;->getPostBody()[B

    .line 66
    .line 67
    .line 68
    move-result-object v0

    .line 69
    if-eqz v0, :cond_0

    .line 70
    .line 71
    invoke-virtual {p1}, Lcom/android/volley/Request;->getBodyContentType()Ljava/lang/String;

    .line 72
    .line 73
    .line 74
    move-result-object p1

    .line 75
    invoke-static {p1}, Lokhttp3/MediaType;->parse(Ljava/lang/String;)Lokhttp3/MediaType;

    .line 76
    .line 77
    .line 78
    move-result-object p1

    .line 79
    invoke-static {p1, v0}, Lokhttp3/RequestBody;->create(Lokhttp3/MediaType;[B)Lokhttp3/RequestBody;

    .line 80
    .line 81
    .line 82
    move-result-object p1

    .line 83
    invoke-virtual {p0, p1}, Lokhttp3/Request$Builder;->post(Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    .line 84
    .line 85
    .line 86
    :cond_0
    :goto_0
    return-void

    .line 87
    :pswitch_data_0
    .packed-switch -0x1
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static m(Lokhttp3/Request$Builder;)V
    .locals 2

    .line 1
    const-string v0, "http.agent"

    .line 2
    .line 3
    invoke-static {v0}, Ljava/lang/System;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    .line 4
    .line 5
    .line 6
    move-result-object v0

    .line 7
    if-eqz v0, :cond_0

    .line 8
    .line 9
    goto :goto_0

    .line 10
    :cond_0
    const-string v0, ""

    .line 11
    .line 12
    :goto_0
    const-string v1, "User-Agent"

    .line 13
    .line 14
    invoke-virtual {p0, v1, v0}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    .line 15
    .line 16
    .line 17
    return-void
.end method

.method private n(Lcom/android/volley/Request;Lokhttp3/Response;Lokhttp3/ResponseBody;Ljava/io/InputStream;J)Lcom/android/volley/toolbox/HttpResponse;
    .locals 2

    .line 1
    instance-of p3, p1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 2
    .line 3
    if-eqz p3, :cond_1

    .line 4
    .line 5
    check-cast p1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 6
    .line 7
    invoke-virtual {p1}, Lcom/coupang/mobile/network/core/VolleyRequest;->k()Z

    .line 8
    .line 9
    .line 10
    move-result p3

    .line 11
    if-eqz p3, :cond_1

    .line 12
    .line 13
    invoke-virtual {p2}, Lokhttp3/Response;->code()I

    .line 14
    .line 15
    .line 16
    move-result p3

    .line 17
    const/16 v0, 0xc8

    .line 18
    .line 19
    if-lt p3, v0, :cond_1

    .line 20
    .line 21
    invoke-virtual {p2}, Lokhttp3/Response;->code()I

    .line 22
    .line 23
    .line 24
    move-result p3

    .line 25
    const/16 v0, 0x12b

    .line 26
    .line 27
    if-gt p3, v0, :cond_1

    .line 28
    .line 29
    invoke-virtual {p2}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 30
    .line 31
    .line 32
    move-result-object p3

    .line 33
    invoke-virtual {p3}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 34
    .line 35
    .line 36
    move-result-object p3

    .line 37
    invoke-static {p1, p4, p3}, Lcom/coupang/mobile/network/core/StreamParseSupport;->j(Lcom/coupang/mobile/network/core/VolleyRequest;Ljava/io/InputStream;Ljava/util/Map;)Lcom/coupang/mobile/network/core/StreamParseSupport$Result;

    .line 38
    .line 39
    .line 40
    move-result-object p3

    .line 41
    if-eqz p3, :cond_0

    .line 42
    .line 43
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 44
    .line 45
    invoke-virtual {p2}, Lokhttp3/Response;->code()I

    .line 46
    .line 47
    .line 48
    move-result p4

    .line 49
    invoke-virtual {p2}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 50
    .line 51
    .line 52
    move-result-object p2

    .line 53
    invoke-virtual {p2}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 54
    .line 55
    .line 56
    move-result-object p2

    .line 57
    invoke-static {p2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 58
    .line 59
    .line 60
    move-result-object p2

    .line 61
    invoke-virtual {p3}, Lcom/coupang/mobile/network/core/StreamParseSupport$Result;->a()I

    .line 62
    .line 63
    .line 64
    move-result p5

    .line 65
    invoke-virtual {p3}, Lcom/coupang/mobile/network/core/StreamParseSupport$Result;->b()Ljava/io/InputStream;

    .line 66
    .line 67
    .line 68
    move-result-object p3

    .line 69
    invoke-direct {p1, p4, p2, p5, p3}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;ILjava/io/InputStream;)V

    .line 70
    .line 71
    .line 72
    return-object p1

    .line 73
    :cond_0
    const/4 p2, 0x0

    .line 74
    invoke-virtual {p1, p2}, Lcom/coupang/mobile/network/core/VolleyRequest;->t(Z)V

    .line 75
    .line 76
    .line 77
    new-instance p1, Ljava/io/IOException;

    .line 78
    .line 79
    const-string p2, "stream parse failed"

    .line 80
    .line 81
    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    .line 82
    .line 83
    .line 84
    throw p1

    .line 85
    :cond_1
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 86
    .line 87
    invoke-virtual {p2}, Lokhttp3/Response;->code()I

    .line 88
    .line 89
    .line 90
    move-result p3

    .line 91
    invoke-virtual {p2}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 92
    .line 93
    .line 94
    move-result-object p2

    .line 95
    invoke-virtual {p2}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 96
    .line 97
    .line 98
    move-result-object p2

    .line 99
    invoke-static {p2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 100
    .line 101
    .line 102
    move-result-object p2

    .line 103
    const-wide/32 v0, 0x7fffffff

    .line 104
    .line 105
    .line 106
    cmp-long v0, p5, v0

    .line 107
    .line 108
    if-lez v0, :cond_2

    .line 109
    .line 110
    const/4 p5, -0x1

    .line 111
    goto :goto_0

    .line 112
    :cond_2
    long-to-int p5, p5

    .line 113
    :goto_0
    invoke-direct {p1, p3, p2, p5, p4}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;ILjava/io/InputStream;)V

    .line 114
    .line 115
    .line 116
    return-object p1
.end method


# virtual methods
.method public executeRequest(Lcom/android/volley/Request;Ljava/util/Map;)Lcom/android/volley/toolbox/HttpResponse;
    .locals 9

    :try_start_cpnet
    invoke-virtual {p1}, Lcom/android/volley/Request;->getUrl()Ljava/lang/String;
    move-result-object v7
    new-instance v8, Ljava/lang/StringBuilder;
    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V
    const-string v0, "REQ "
    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v7
    const-string v8, "CPNET"
    invoke-static {v8, v7}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_cpnet
    .catch Ljava/lang/Throwable; {:try_start_cpnet .. :try_end_cpnet} :catch_cpnet

    goto :cpnet_ok
    :catch_cpnet
    move-exception v7
    :cpnet_ok

    .line 1
    iget-object v0, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->a:Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;

    .line 2
    .line 3
    invoke-virtual {p1}, Lcom/android/volley/Request;->getTimeoutMs()I

    .line 4
    .line 5
    .line 6
    move-result v1

    .line 7
    iput v1, v0, Lcom/coupang/mobile/network/http2/OkHttpStack$TimeoutInterceptor;->a:I

    .line 8
    .line 9
    new-instance v0, Lokhttp3/Request$Builder;

    .line 10
    .line 11
    invoke-direct {v0}, Lokhttp3/Request$Builder;-><init>()V

    .line 12
    .line 13
    .line 14
    invoke-virtual {p1}, Lcom/android/volley/Request;->getUrl()Ljava/lang/String;

    .line 15
    .line 16
    .line 17
    move-result-object v1

    .line 18
    invoke-virtual {v0, v1}, Lokhttp3/Request$Builder;->url(Ljava/lang/String;)Lokhttp3/Request$Builder;

    .line 19
    .line 20
    .line 21
    move-result-object v1

    .line 22
    invoke-virtual {p1}, Lcom/android/volley/Request;->getTag()Ljava/lang/Object;

    .line 23
    .line 24
    .line 25
    move-result-object v2

    .line 26
    invoke-virtual {v1, v2}, Lokhttp3/Request$Builder;->tag(Ljava/lang/Object;)Lokhttp3/Request$Builder;

    .line 27
    .line 28
    .line 29
    sget-boolean v1, Lcom/coupang/mobile/network/http2/OkHttpStack;->c:Z

    .line 30
    .line 31
    if-eqz v1, :cond_0

    .line 32
    .line 33
    instance-of v1, p1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 34
    .line 35
    if-eqz v1, :cond_0

    .line 36
    .line 37
    move-object v1, p1

    .line 38
    check-cast v1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 39
    .line 40
    invoke-virtual {v1}, Lcom/coupang/mobile/network/core/VolleyRequest;->f()Ljava/lang/ref/WeakReference;

    .line 41
    .line 42
    .line 43
    move-result-object v1

    .line 44
    const-class v2, Ljava/lang/ref/WeakReference;

    .line 45
    .line 46
    invoke-virtual {v0, v2, v1}, Lokhttp3/Request$Builder;->tag(Ljava/lang/Class;Ljava/lang/Object;)Lokhttp3/Request$Builder;

    .line 47
    .line 48
    .line 49
    :cond_0
    invoke-virtual {p1}, Lcom/android/volley/Request;->getHeaders()Ljava/util/Map;

    .line 50
    .line 51
    .line 52
    move-result-object v1

    .line 53
    invoke-interface {v1}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    .line 54
    .line 55
    .line 56
    move-result-object v1

    .line 57
    invoke-interface {v1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    .line 58
    .line 59
    .line 60
    move-result-object v1

    .line 61
    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    .line 62
    .line 63
    .line 64
    move-result v2

    .line 65
    if-eqz v2, :cond_1

    .line 66
    .line 67
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 68
    .line 69
    .line 70
    move-result-object v2

    .line 71
    check-cast v2, Ljava/util/Map$Entry;

    .line 72
    .line 73
    invoke-interface {v2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    .line 74
    .line 75
    .line 76
    move-result-object v3

    .line 77
    check-cast v3, Ljava/lang/String;

    .line 78
    .line 79
    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    .line 80
    .line 81
    .line 82
    move-result-object v2

    .line 83
    check-cast v2, Ljava/lang/String;

    .line 84
    .line 85
    invoke-virtual {v0, v3, v2}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    .line 86
    .line 87
    .line 88
    goto :goto_0

    .line 89
    :cond_1
    invoke-interface {p2}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    .line 90
    .line 91
    .line 92
    move-result-object p2

    .line 93
    invoke-interface {p2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    .line 94
    .line 95
    .line 96
    move-result-object p2

    .line 97
    :goto_1
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    .line 98
    .line 99
    .line 100
    move-result v1

    .line 101
    if-eqz v1, :cond_2

    .line 102
    .line 103
    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    .line 104
    .line 105
    .line 106
    move-result-object v1

    .line 107
    check-cast v1, Ljava/util/Map$Entry;

    .line 108
    .line 109
    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    .line 110
    .line 111
    .line 112
    move-result-object v2

    .line 113
    check-cast v2, Ljava/lang/String;

    .line 114
    .line 115
    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    .line 116
    .line 117
    .line 118
    move-result-object v1

    .line 119
    check-cast v1, Ljava/lang/String;

    .line 120
    .line 121
    invoke-virtual {v0, v2, v1}, Lokhttp3/Request$Builder;->addHeader(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    .line 122
    .line 123
    .line 124
    goto :goto_1

    .line 125
    :cond_2
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->m(Lokhttp3/Request$Builder;)V

    .line 126
    .line 127
    .line 128
    invoke-static {v0, p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->l(Lokhttp3/Request$Builder;Lcom/android/volley/Request;)V

    .line 129
    .line 130
    .line 131
    invoke-virtual {v0}, Lokhttp3/Request$Builder;->build()Lokhttp3/Request;

    .line 132
    .line 133
    .line 134
    move-result-object p2

    :try_start_cpnet3
    new-instance v7, Ljava/lang/StringBuilder;
    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V
    const-string v8, "HDR "
    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {p2}, Lokhttp3/Request;->headers()Lokhttp3/Headers;
    move-result-object v8
    invoke-virtual {v8}, Lokhttp3/Headers;->toString()Ljava/lang/String;
    move-result-object v8
    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v7
    const-string v8, "CPNET"
    invoke-static {v8, v7}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_cpnet3
    .catch Ljava/lang/Throwable; {:try_start_cpnet3 .. :try_end_cpnet3} :catch_cpnet3

    goto :cpnet3_ok
    :catch_cpnet3
    move-exception v7
    :cpnet3_ok

    .line 135
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->h(Lcom/android/volley/Request;)Z

    .line 136
    .line 137
    .line 138
    move-result v0

    .line 139
    if-eqz v0, :cond_3

    .line 140
    .line 141
    iget-object v0, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->b:Lokhttp3/OkHttpClient;

    .line 142
    .line 143
    const/4 v1, 0x1

    .line 144
    invoke-static {v0, p2, v1}, Lcom/coupang/mobile/network/http3/Http3CallSelector;->a(Lokhttp3/OkHttpClient;Lokhttp3/Request;Z)Lokhttp3/Call;

    .line 145
    .line 146
    .line 147
    move-result-object p2

    .line 148
    goto :goto_2

    .line 149
    :cond_3
    iget-object v0, p0, Lcom/coupang/mobile/network/http2/OkHttpStack;->b:Lokhttp3/OkHttpClient;

    .line 150
    .line 151
    invoke-virtual {v0, p2}, Lokhttp3/OkHttpClient;->newCall(Lokhttp3/Request;)Lokhttp3/Call;

    .line 152
    .line 153
    .line 154
    move-result-object p2

    .line 155
    :goto_2
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->j(Lcom/android/volley/Request;)Z

    .line 156
    .line 157
    .line 158
    move-result v0

    .line 159
    if-eqz v0, :cond_5

    .line 160
    .line 161
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->i(Lcom/android/volley/Request;)Z

    .line 162
    .line 163
    .line 164
    move-result v0

    .line 165
    if-eqz v0, :cond_4

    .line 166
    .line 167
    check-cast p1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 168
    .line 169
    invoke-direct {p0, p1, p2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->g(Lcom/coupang/mobile/network/core/VolleyRequest;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;

    .line 170
    .line 171
    .line 172
    move-result-object p1

    .line 173
    return-object p1

    .line 174
    :cond_4
    check-cast p1, Lcom/coupang/mobile/network/core/VolleyRequest;

    .line 175
    .line 176
    invoke-direct {p0, p1, p2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->f(Lcom/coupang/mobile/network/core/VolleyRequest;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;

    .line 177
    .line 178
    .line 179
    move-result-object p1

    .line 180
    return-object p1

    .line 181
    :cond_5
    invoke-static {p1}, Lcom/coupang/mobile/network/http2/OkHttpStack;->i(Lcom/android/volley/Request;)Z

    .line 182
    .line 183
    .line 184
    move-result v0

    .line 185
    if-eqz v0, :cond_6

    .line 186
    .line 187
    invoke-direct {p0, p1, p2}, Lcom/coupang/mobile/network/http2/OkHttpStack;->e(Lcom/android/volley/Request;Lokhttp3/Call;)Lcom/android/volley/toolbox/HttpResponse;

    .line 188
    .line 189
    .line 190
    move-result-object p1

    .line 191
    return-object p1

    .line 192
    :cond_6
    invoke-static {p2}, Lcom/google/firebase/perf/network/FirebasePerfOkHttpClient;->execute(Lokhttp3/Call;)Lokhttp3/Response;

    .line 193
    .line 194
    .line 195
    move-result-object v2

    .line 196
    invoke-virtual {p1}, Lcom/android/volley/Request;->getMethod()I

    .line 197
    .line 198
    .line 199
    move-result p2

    .line 200
    invoke-virtual {v2}, Lokhttp3/Response;->code()I

    .line 201
    .line 202
    .line 203
    move-result v0

    .line 204
    invoke-static {p2, v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->hasResponseBody(II)Z

    .line 205
    .line 206
    .line 207
    move-result p2

    .line 208
    if-nez p2, :cond_7

    .line 209
    .line 210
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 211
    .line 212
    invoke-virtual {v2}, Lokhttp3/Response;->code()I

    .line 213
    .line 214
    .line 215
    move-result p2

    .line 216
    invoke-virtual {v2}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 217
    .line 218
    .line 219
    move-result-object v0

    .line 220
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 221
    .line 222
    .line 223
    move-result-object v0

    .line 224
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 225
    .line 226
    .line 227
    move-result-object v0

    .line 228
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 229
    .line 230
    .line 231
    return-object p1

    .line 232
    :cond_7
    invoke-virtual {v2}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    .line 233
    .line 234
    .line 235
    move-result-object v3

    .line 236
    if-nez v3, :cond_8

    .line 237
    .line 238
    new-instance p1, Lcom/android/volley/toolbox/HttpResponse;

    .line 239
    .line 240
    invoke-virtual {v2}, Lokhttp3/Response;->code()I

    .line 241
    .line 242
    .line 243
    move-result p2

    .line 244
    invoke-virtual {v2}, Lokhttp3/Response;->headers()Lokhttp3/Headers;

    .line 245
    .line 246
    .line 247
    move-result-object v0

    .line 248
    invoke-virtual {v0}, Lokhttp3/Headers;->toMultimap()Ljava/util/Map;

    .line 249
    .line 250
    .line 251
    move-result-object v0

    .line 252
    invoke-static {v0}, Lcom/coupang/mobile/network/http2/OkHttpStack;->convertHeaders(Ljava/util/Map;)Ljava/util/List;

    .line 253
    .line 254
    .line 255
    move-result-object v0

    .line 256
    invoke-direct {p1, p2, v0}, Lcom/android/volley/toolbox/HttpResponse;-><init>(ILjava/util/List;)V

    .line 257
    .line 258
    .line 259
    return-object p1

    .line 260
    :cond_8
    invoke-virtual {v3}, Lokhttp3/ResponseBody;->contentLength()J

    .line 261
    .line 262
    .line 263
    move-result-wide v5

    .line 264
    invoke-virtual {v3}, Lokhttp3/ResponseBody;->byteStream()Ljava/io/InputStream;

    .line 265
    .line 266
    .line 267
    move-result-object v4

    .line 268
    move-object v0, p0

    .line 269
    move-object v1, p1

    .line 270
    invoke-direct/range {v0 .. v6}, Lcom/coupang/mobile/network/http2/OkHttpStack;->n(Lcom/android/volley/Request;Lokhttp3/Response;Lokhttp3/ResponseBody;Ljava/io/InputStream;J)Lcom/android/volley/toolbox/HttpResponse;

    .line 271
    .line 272
    .line 273
    move-result-object p1

    .line 274
    return-object p1
.end method
