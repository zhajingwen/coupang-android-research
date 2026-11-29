package com.coupang.mobile.signature;

import com.coupang.mobile.common.network.NetworkConstants;
import java.util.Map;
import kotlin.Result;
import kotlin.ResultKt;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.JvmStatic;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.functions.Function1;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.SourceDebugExtension;
import net.openid.appauth.AuthorizationManagementUtil;
import org.jetbrains.annotations.NotNull;
import org.jetbrains.annotations.Nullable;

/* JADX INFO: loaded from: classes2.dex */
public interface SignatureSdkFacade {

    @NotNull
    public static final Companion Companion = Companion.f148564a;

    @NotNull
    public static final String X_CP_S = "x-cp-s";

    @SourceDebugExtension({"SMAP\nSignatureSdkFacade.kt\nKotlin\n*S Kotlin\n*F\n+ 1 SignatureSdkFacade.kt\ncom/coupang/mobile/signature/SignatureSdkFacade$Abstract\n+ 2 fake.kt\nkotlin/jvm/internal/FakeKt\n*L\n1#1,202:1\n1#2:203\n*E\n"})
    public static abstract class Abstract implements SignatureSdkFacade {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final SignatureGenerator f148563a = new SignatureGeneratorImpl();

        /* JADX WARN: Multi-variable type inference failed */
        private final String f(Params params) {
            UrlParsed urlParsedE = e(params.c());
            if (urlParsedE == null) {
                return null;
            }
            String strA = urlParsedE.a();
            String strB = urlParsedE.b();
            Map mapA = CaseInsensitiveCollectionsKt.a(params.a());
            return CollectionsKt.I0(CollectionsKt.q(params.b(), strA, strB, mapA.get("coupang-app"), mapA.get("x-coupang-font-scale"), mapA.get("x-coupang-app-request"), mapA.get(NetworkConstants.HTTP_HEADER_REQUEST_TIME), mapA.get("x-coupang-target-market"), mapA.get("x-coupang-app-name"), mapA.get("x-cp-app-id"), mapA.get("x-cmg-dco"), mapA.get("x-coupang-origin-region"), mapA.get("x-coupang-accept-language"), mapA.get(AuthorizationManagementUtil.REQUEST_TYPE_AUTHORIZATION)), "|", null, null, 0, null, new Function1() { // from class: com.coupang.mobile.signature.h
                @Override // kotlin.jvm.functions.Function1
                public final Object invoke(Object obj) {
                    return SignatureSdkFacade.Abstract.g((String) obj);
                }
            }, 30, null);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static final CharSequence g(String str) {
            if (str == null) {
                str = "";
            }
            return str.length() == 0 ? "-" : str;
        }

        protected abstract String b();

        protected abstract String c();

        protected abstract void d(Throwable th);

        protected abstract UrlParsed e(String str);

        /* JADX WARN: Multi-variable type inference failed */
        @Override // com.coupang.mobile.signature.SignatureSdkFacade
        public String generateSignature(Params params) {
            Object objM3476constructorimpl;
            Intrinsics.checkNotNullParameter(params, "params");
            try {
                Result.Companion companion = Result.Companion;
                SignatureGenerator signatureGenerator = this.f148563a;
                String strF = f(params);
                if (strF == null) {
                    return "";
                }
                SignResult signResultSignData = signatureGenerator.signData(strF, b(), c(), true, getAlgorithmVersion());
                if (signResultSignData.a() != 0) {
                    throw new Exception(signResultSignData.c(), null, 2, 0 == true ? 1 : 0);
                }
                objM3476constructorimpl = Result.m3476constructorimpl(signResultSignData.b());
                Throwable thM3479exceptionOrNullimpl = Result.m3479exceptionOrNullimpl(objM3476constructorimpl);
                if (thM3479exceptionOrNullimpl != null) {
                    d(thM3479exceptionOrNullimpl);
                }
                return (String) (Result.m3479exceptionOrNullimpl(objM3476constructorimpl) == null ? objM3476constructorimpl : "");
            } catch (Throwable th) {
                Result.Companion companion2 = Result.Companion;
                objM3476constructorimpl = Result.m3476constructorimpl(ResultKt.a(th));
            }
        }

        protected String getAlgorithmVersion() {
            return Companion.f148565b;
        }
    }

    @SourceDebugExtension({"SMAP\nSignatureSdkFacade.kt\nKotlin\n*S Kotlin\n*F\n+ 1 SignatureSdkFacade.kt\ncom/coupang/mobile/signature/SignatureSdkFacade$Companion\n+ 2 fake.kt\nkotlin/jvm/internal/FakeKt\n*L\n1#1,202:1\n1#2:203\n*E\n"})
    public static final class Companion {

        @NotNull
        public static final String X_CP_S = "x-cp-s";

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ Companion f148564a = new Companion();

        /* JADX INFO: renamed from: b, reason: collision with root package name */
        private static String f148565b = "1.0.0";

        /* JADX INFO: renamed from: c, reason: collision with root package name */
        private static volatile boolean f148566c;

        /* JADX INFO: renamed from: d, reason: collision with root package name */
        private static volatile boolean f148567d;

        /* JADX INFO: renamed from: e, reason: collision with root package name */
        private static volatile boolean f148568e;

        /* JADX INFO: renamed from: f, reason: collision with root package name */
        private static volatile Function0 f148569f;

        /* JADX INFO: renamed from: g, reason: collision with root package name */
        private static volatile Function0 f148570g;

        private Companion() {
        }

        public final String b() {
            return f148565b;
        }

        public final boolean c() {
            Object objM3476constructorimpl;
            try {
                Result.Companion companion = Result.Companion;
                Function0 function0 = f148569f;
                objM3476constructorimpl = Result.m3476constructorimpl(function0 != null ? (Boolean) function0.invoke() : null);
            } catch (Throwable th) {
                Result.Companion companion2 = Result.Companion;
                objM3476constructorimpl = Result.m3476constructorimpl(ResultKt.a(th));
            }
            Boolean bool = (Boolean) (Result.m3481isFailureimpl(objM3476constructorimpl) ? null : objM3476constructorimpl);
            return bool != null ? bool.booleanValue() : f148567d;
        }

        public final boolean d() {
            Object objM3476constructorimpl;
            try {
                Result.Companion companion = Result.Companion;
                Function0 function0 = f148570g;
                objM3476constructorimpl = Result.m3476constructorimpl(function0 != null ? (Boolean) function0.invoke() : null);
            } catch (Throwable th) {
                Result.Companion companion2 = Result.Companion;
                objM3476constructorimpl = Result.m3476constructorimpl(ResultKt.a(th));
            }
            Boolean bool = (Boolean) (Result.m3481isFailureimpl(objM3476constructorimpl) ? null : objM3476constructorimpl);
            return bool != null ? bool.booleanValue() : f148568e;
        }

        public final boolean e() {
            return f148566c;
        }

        public final void f(String version) {
            Intrinsics.checkNotNullParameter(version, "version");
            f148565b = version;
        }

        public final void g(boolean z9) {
            f148569f = null;
            f148567d = z9;
        }

        public final void h(Function0 function0) {
            f148569f = function0;
        }

        public final void i(boolean z9) {
            f148570g = null;
            f148568e = z9;
        }

        public final void j(Function0 function0) {
            f148570g = function0;
        }

        public final void k(boolean z9) {
            f148566c = z9;
        }
    }

    public static final class Dummy implements SignatureSdkFacade {

        @NotNull
        public static final Dummy INSTANCE = new Dummy();

        private Dummy() {
        }

        @Override // com.coupang.mobile.signature.SignatureSdkFacade
        public String generateSignature(Params params) {
            Intrinsics.checkNotNullParameter(params, "params");
            return "";
        }
    }

    /* JADX INFO: loaded from: classes10.dex */
    public static final class Exception extends RuntimeException {
        public /* synthetic */ Exception(String str, Throwable th, int i9, DefaultConstructorMarker defaultConstructorMarker) {
            this(str, (i9 & 2) != 0 ? null : th);
        }

        public Exception(@Nullable String str, @Nullable Throwable th) {
            super(str, th);
        }
    }

    public static final class Params {

        @NotNull
        public static final Companion Companion = new Companion(null);

        /* JADX INFO: renamed from: d, reason: collision with root package name */
        private static final Params f148571d = new Params("", "", MapsKt.k());

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final String f148572a;

        /* JADX INFO: renamed from: b, reason: collision with root package name */
        private final String f148573b;

        /* JADX INFO: renamed from: c, reason: collision with root package name */
        private final Map f148574c;

        public static final class Companion {
            private Companion() {
            }

            public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
                this();
            }
        }

        public Params(String method, String url, Map headers) {
            Intrinsics.checkNotNullParameter(method, "method");
            Intrinsics.checkNotNullParameter(url, "url");
            Intrinsics.checkNotNullParameter(headers, "headers");
            this.f148572a = method;
            this.f148573b = url;
            this.f148574c = headers;
        }

        public final Map a() {
            return this.f148574c;
        }

        public final String b() {
            return this.f148572a;
        }

        public final String c() {
            return this.f148573b;
        }

        public boolean equals(Object obj) {
            if (this == obj) {
                return true;
            }
            if (!(obj instanceof Params)) {
                return false;
            }
            Params params = (Params) obj;
            return Intrinsics.areEqual(this.f148572a, params.f148572a) && Intrinsics.areEqual(this.f148573b, params.f148573b) && Intrinsics.areEqual(this.f148574c, params.f148574c);
        }

        public int hashCode() {
            return (((this.f148572a.hashCode() * 31) + this.f148573b.hashCode()) * 31) + this.f148574c.hashCode();
        }

        public String toString() {
            return "Params(method=" + this.f148572a + ", url=" + this.f148573b + ", headers=" + this.f148574c + ")";
        }
    }

    public static final class UrlParsed {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final String f148575a;

        /* JADX INFO: renamed from: b, reason: collision with root package name */
        private final String f148576b;

        public UrlParsed(String host, String path) {
            Intrinsics.checkNotNullParameter(host, "host");
            Intrinsics.checkNotNullParameter(path, "path");
            this.f148575a = host;
            this.f148576b = path;
        }

        public final String a() {
            return this.f148575a;
        }

        public final String b() {
            return this.f148576b;
        }

        public boolean equals(Object obj) {
            if (this == obj) {
                return true;
            }
            if (!(obj instanceof UrlParsed)) {
                return false;
            }
            UrlParsed urlParsed = (UrlParsed) obj;
            return Intrinsics.areEqual(this.f148575a, urlParsed.f148575a) && Intrinsics.areEqual(this.f148576b, urlParsed.f148576b);
        }

        public int hashCode() {
            return (this.f148575a.hashCode() * 31) + this.f148576b.hashCode();
        }

        public String toString() {
            return "UrlParsed(host=" + this.f148575a + ", path=" + this.f148576b + ")";
        }
    }

    @JvmStatic
    @NotNull
    static String getAlgorithmVersion() {
        return Companion.b();
    }

    @JvmStatic
    static boolean isAllCoupangDomainsEnabled() {
        return Companion.c();
    }

    @JvmStatic
    static boolean isCookieMaxAgeEnabled() {
        return Companion.d();
    }

    @JvmStatic
    static boolean isUsingNativeSignature() {
        return Companion.e();
    }

    @JvmStatic
    static void setAlgorithmVersion(@NotNull String str) {
        Companion.f(str);
    }

    @JvmStatic
    static void setAllCoupangDomainsEnabled(boolean z9) {
        Companion.g(z9);
    }

    @JvmStatic
    static void setAllCoupangDomainsEnabledChecker(@Nullable Function0<Boolean> function0) {
        Companion.h(function0);
    }

    @JvmStatic
    static void setCookieMaxAgeEnabled(boolean z9) {
        Companion.i(z9);
    }

    @JvmStatic
    static void setCookieMaxAgeEnabledChecker(@Nullable Function0<Boolean> function0) {
        Companion.j(function0);
    }

    @JvmStatic
    static void setUsingNativeSignature(boolean z9) {
        Companion.k(z9);
    }

    @NotNull
    String generateSignature(@NotNull Params params);
}
