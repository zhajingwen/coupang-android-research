package com.coupang.mobile.domain.sdp.presentation.model;

import android.content.Context;
import com.coupang.mobile.common.abtest.schema.CspUnavailableEvent;
import com.coupang.mobile.common.account.DeviceUser;
import com.coupang.mobile.common.dto.ContributionVO;
import com.coupang.mobile.common.dto.i18n.PriceWrapper;
import com.coupang.mobile.common.dto.widget.ImageVO;
import com.coupang.mobile.common.logger.facade.ErrorCollectorFacadeObject;
import com.coupang.mobile.common.module.CommonABTestMap;
import com.coupang.mobile.common.module.CommonModule;
import com.coupang.mobile.common.multisourcemap.abtestmap.ABTestMapKt;
import com.coupang.mobile.common.network.CoupangNetwork;
import com.coupang.mobile.common.network.HttpCodeUtils;
import com.coupang.mobile.common.network.url.builder.UrlParamsHandler;
import com.coupang.mobile.domain.cart.common.ABValue;
import com.coupang.mobile.domain.sdp.interfaces.ProductDetailImplicitConstants;
import com.coupang.mobile.domain.sdp.monitoring.log.availablelog.ErrorName;
import com.coupang.mobile.domain.sdp.monitoring.log.availablelog.EventName;
import com.coupang.mobile.domain.sdp.monitoring.log.availablelog.PageName;
import com.coupang.mobile.domain.sdp.monitoring.log.availablelog.SDPAvailabilityLogger;
import com.coupang.mobile.duplo.ModuleLazy;
import com.coupang.mobile.duplo.ModuleManager;
import com.coupang.mobile.foundation.util.StringUtil;
import com.coupang.mobile.foundation.util.UrlUtil;
import com.coupang.mobile.foundation.util.device.DeviceInfoUtil;
import com.coupang.mobile.i18n.currency.CurrencyBehavior;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.SourceDebugExtension;
import org.jetbrains.annotations.NotNull;

/* JADX INFO: loaded from: classes19.dex */
@SourceDebugExtension({"SMAP\nProductDetailLandingParam.kt\nKotlin\n*S Kotlin\n*F\n+ 1 ProductDetailLandingParam.kt\ncom/coupang/mobile/domain/sdp/presentation/model/ProductDetailLandingParam\n+ 2 _Maps.kt\nkotlin/collections/MapsKt___MapsKt\n*L\n1#1,858:1\n216#2,2:859\n*S KotlinDebug\n*F\n+ 1 ProductDetailLandingParam.kt\ncom/coupang/mobile/domain/sdp/presentation/model/ProductDetailLandingParam\n*L\n758#1:859,2\n*E\n"})
public final class ProductDetailLandingParam {

    @NotNull
    public static final Companion Companion = new Companion(null);

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private final CoupangNetwork f103283a;

    /* JADX INFO: renamed from: b, reason: collision with root package name */
    private final HashMap f103284b;

    /* JADX INFO: renamed from: c, reason: collision with root package name */
    private final HashMap f103285c;

    /* JADX INFO: renamed from: d, reason: collision with root package name */
    private ImageVO f103286d;

    /* JADX INFO: renamed from: e, reason: collision with root package name */
    private ContributionVO f103287e;

    /* JADX INFO: renamed from: f, reason: collision with root package name */
    private final ModuleLazy f103288f;

    public static final class Companion {
        private Companion() {
        }

        public final ProductDetailLandingParam a(CoupangNetwork network) {
            Intrinsics.checkNotNullParameter(network, "network");
            return new ProductDetailLandingParam(network);
        }

        public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
            this();
        }
    }

    public ProductDetailLandingParam(CoupangNetwork network) {
        Intrinsics.checkNotNullParameter(network, "network");
        this.f103283a = network;
        this.f103284b = new HashMap();
        HashMap map = new HashMap();
        this.f103285c = map;
        ModuleLazy moduleLazy = new ModuleLazy(CommonModule.DEVICE_USER);
        this.f103288f = moduleLazy;
        map.put("sid", ((DeviceUser) moduleLazy.a()).getSid());
        map.put(ProductDetailConstants.LANDING_CHROME_VERSION, DeviceInfoUtil.c((Context) ModuleManager.a(CommonModule.APPLICATION_CONTEXT)));
        map.put(ProductDetailImplicitConstants.LANDING_PARAM_IMPLICIT_LOGGING, ABValue.f37906B);
    }

    public final String A() {
        return (String) this.f103284b.get("title");
    }

    public final ProductDetailLandingParam A0(Map map) {
        if (map != null) {
            for (Map.Entry entry : map.entrySet()) {
                this.f103285c.put((String) entry.getKey(), (String) entry.getValue());
            }
        }
        return this;
    }

    public final String B() {
        try {
            if (this.f103284b.get("productId") == null) {
                SDPAvailabilityLogger.INSTANCE.h(CspUnavailableEvent.EventType.RENDER, EventName.SDP_PAGE, ErrorName.NO_LANDING_PRODUCTID, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 8) != 0 ? null : null, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 16) != 0 ? CspUnavailableEvent.Source.SERVER : CspUnavailableEvent.Source.NATIVE, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 32) != 0 ? null : null, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 64) != 0 ? new LinkedHashMap() : null, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 128) != 0 ? PageName.ProductDetailActivity : null);
            }
            StringBuilder sbI = UrlParamsHandler.i(this.f103283a);
            sbI.append("/modular/v1/endpoints/2333/sdp/v2/platform/products/" + this.f103284b.get("productId"));
            String string = sbI.toString();
            Intrinsics.checkNotNull(string);
            return string;
        } catch (Exception e9) {
            SDPAvailabilityLogger sDPAvailabilityLogger = SDPAvailabilityLogger.INSTANCE;
            CspUnavailableEvent.EventType eventType = CspUnavailableEvent.EventType.RENDER;
            CspUnavailableEvent.Source source = CspUnavailableEvent.Source.NATIVE;
            sDPAvailabilityLogger.h(eventType, EventName.SDP_PAGE, ErrorName.GENERATE_LANDING_URL_ERROR, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 8) != 0 ? null : "Error: " + e9.getMessage(), (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 16) != 0 ? CspUnavailableEvent.Source.SERVER : source, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 32) != 0 ? null : null, (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 64) != 0 ? new LinkedHashMap() : !ABTestMapKt.a(CommonABTestMap.AVAILABILITY_LOG) ? HttpCodeUtils.INSTANCE.b(e9) : MapsKt.k(), (ProductDetailConstants.ACTIVITY_RESULT_POPUP_WEB_SHARE_WITH_OPTION_REQ_CODE & 128) != 0 ? PageName.ProductDetailActivity : null);
            ErrorCollectorFacadeObject.INSTANCE.startActionCrashlyticsCollect(new Exception("ProductDetail Failed To Build Landing Url : params:" + this.f103284b + ", requestParams: " + this.f103285c));
            return "";
        }
    }

    public final ProductDetailLandingParam B0(String str) {
        this.f103284b.put("salePrice", str);
        return this;
    }

    public final String C() {
        return (String) this.f103284b.get("vendorItemId");
    }

    public final ProductDetailLandingParam C0(PriceWrapper priceWrapper, CurrencyBehavior currencyBehavior) {
        Intrinsics.checkNotNullParameter(currencyBehavior, "currencyBehavior");
        if (priceWrapper != null) {
            this.f103284b.put(ProductDetailConstants.LANDING_PARAM_SALE_PRICE_WRAPPER, currencyBehavior.formatDecimalAmountByPattern(priceWrapper.getAmount().doubleValue()));
        }
        return this;
    }

    public final boolean D() {
        return Intrinsics.areEqual(this.f103284b.get(ProductDetailConstants.LANDING_USE_NEW_API_CONVENTION), "true");
    }

    public final ProductDetailLandingParam D0(String str) {
        this.f103284b.put("searchId", str);
        this.f103285c.put("searchId", str);
        return this;
    }

    public final ProductDetailLandingParam E(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("adId", str);
            this.f103285c.put("adId", str);
        }
        return this;
    }

    public final ProductDetailLandingParam E0(String str) {
        this.f103284b.put("keyword", str);
        this.f103285c.put("keyword", str);
        return this;
    }

    public final ProductDetailLandingParam F(String autoEasyLoginV2Result) {
        Intrinsics.checkNotNullParameter(autoEasyLoginV2Result, "autoEasyLoginV2Result");
        this.f103284b.put("autoEasyLoginV2Result", autoEasyLoginV2Result);
        return this;
    }

    public final ProductDetailLandingParam F0(String str) {
        this.f103284b.put("searchKeywordForPac", str);
        this.f103285c.put("searchKeywordForPac", str);
        return this;
    }

    public final ProductDetailLandingParam G(boolean z9) {
        this.f103284b.put("autoTranslateReview", String.valueOf(z9));
        this.f103285c.put("autoTranslateReview", String.valueOf(z9));
        return this;
    }

    public final ProductDetailLandingParam G0(String str) {
        this.f103284b.put("searchRank", str);
        this.f103285c.put("searchRank", str);
        return this;
    }

    public final ProductDetailLandingParam H(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("banner_id", str);
            this.f103285c.put("banner_id", str);
        }
        return this;
    }

    public final ProductDetailLandingParam H0(String str) {
        this.f103284b.put("selectedAttribute", str);
        this.f103285c.put("selectedAttribute", str);
        return this;
    }

    public final ProductDetailLandingParam I(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_BENEFIT_BADGE, str);
        this.f103285c.put(ProductDetailConstants.LANDING_PARAM_BENEFIT_BADGE, str);
        return this;
    }

    public final ProductDetailLandingParam I0(String str) {
        this.f103284b.put("shareChannel", str);
        this.f103285c.put("shareChannel", str);
        return this;
    }

    public final ProductDetailLandingParam J(String str) {
        this.f103284b.put("campaignId", str);
        this.f103285c.put("campaignId", str);
        return this;
    }

    public final ProductDetailLandingParam J0(String str) {
        this.f103284b.put("shoppingAgentConversationId", str);
        this.f103285c.put("shoppingAgentConversationId", str);
        return this;
    }

    public final ProductDetailLandingParam K(String str) {
        this.f103284b.put("categoryId", str);
        this.f103285c.put("categoryId", str);
        return this;
    }

    public final ProductDetailLandingParam K0(String str) {
        this.f103284b.put("shoppingAgentImageSearchFrom", str);
        this.f103285c.put("shoppingAgentImageSearchFrom", str);
        return this;
    }

    public final ProductDetailLandingParam L(String str) {
        this.f103284b.put("cdpEntryType", str);
        this.f103285c.put("cdpEntryType", str);
        return this;
    }

    public final ProductDetailLandingParam L0(String str) {
        this.f103284b.put("shoppingAgentMessageId", str);
        this.f103285c.put("shoppingAgentMessageId", str);
        return this;
    }

    public final ProductDetailLandingParam M(String str) {
        this.f103284b.put("clickEventId", str);
        this.f103285c.put("clickEventId", str);
        return this;
    }

    public final ProductDetailLandingParam M0(String str) {
        this.f103284b.put("slideSimilarCategoryId", str);
        this.f103285c.put("slideSimilarCategoryId", str);
        return this;
    }

    public final ProductDetailLandingParam N(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("componentId", str);
            this.f103285c.put("componentId", str);
        }
        return this;
    }

    public final ProductDetailLandingParam N0(String str) {
        this.f103284b.put("slideSimilarKeyword", str);
        this.f103285c.put("slideSimilarKeyword", str);
        return this;
    }

    public final ProductDetailLandingParam O(ContributionVO contributionVO) {
        this.f103287e = contributionVO;
        if (contributionVO != null) {
            this.f103284b.put("trAid", contributionVO.getTrAid());
            this.f103284b.put("trCid", contributionVO.getTrCid());
            this.f103285c.put("trAid", contributionVO.getTrAid());
            this.f103285c.put("trCid", contributionVO.getTrCid());
        }
        return this;
    }

    public final ProductDetailLandingParam O0(String str) {
        this.f103284b.put("slideSimilarKeywordType", str);
        this.f103285c.put("slideSimilarKeywordType", str);
        return this;
    }

    public final ProductDetailLandingParam P(boolean z9) {
        this.f103284b.put(ProductDetailConstants.LANDING_DELIVERY_FEE_TOGGLE_STATUS_FROM_PREV_PAGE, String.valueOf(z9));
        this.f103285c.put(ProductDetailConstants.LANDING_DELIVERY_FEE_TOGGLE_STATUS_FROM_PREV_PAGE, String.valueOf(z9));
        return this;
    }

    public final ProductDetailLandingParam P0(String str) {
        this.f103284b.put("sourceType", str);
        this.f103285c.put("sourceType", str);
        return this;
    }

    public final ProductDetailLandingParam Q(String str) {
        this.f103284b.put("discountRate", str);
        return this;
    }

    public final ProductDetailLandingParam Q0(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("src", str);
            this.f103285c.put("src", str);
        }
        return this;
    }

    public final ProductDetailLandingParam R(String str) {
        this.f103284b.put("registeredEasyLogin", str);
        this.f103285c.put("registeredEasyLogin", str);
        return this;
    }

    public final ProductDetailLandingParam R0(boolean z9) {
        this.f103284b.put("store", String.valueOf(z9));
        this.f103285c.put("store", String.valueOf(z9));
        return this;
    }

    public final ProductDetailLandingParam S(String enableAutoEasyLoginFromFailedUser) {
        Intrinsics.checkNotNullParameter(enableAutoEasyLoginFromFailedUser, "enableAutoEasyLoginFromFailedUser");
        this.f103284b.put("enableAutoEasyLoginFromFailedUser", enableAutoEasyLoginFromFailedUser);
        return this;
    }

    public final ProductDetailLandingParam S0(String str) {
        this.f103284b.put("storeId", str);
        this.f103285c.put("storeId", str);
        return this;
    }

    public final ProductDetailLandingParam T(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("feedId", str);
            this.f103285c.put("feedId", str);
        }
        return this;
    }

    public final ProductDetailLandingParam T0(String str) {
        this.f103284b.put("style", str);
        this.f103285c.put("style", str);
        return this;
    }

    public final ProductDetailLandingParam U(String str) {
        this.f103284b.put("filterKey", str);
        this.f103285c.put("filterKey", str);
        return this;
    }

    public final ProductDetailLandingParam U0(String str) {
        this.f103284b.put("subSourceType", str);
        this.f103285c.put("subSourceType", str);
        return this;
    }

    public final ProductDetailLandingParam V(String str) {
        this.f103284b.put("imageModes", str);
        this.f103285c.put("imageModes", str);
        return this;
    }

    public final ProductDetailLandingParam V0(String str) {
        this.f103284b.put("templateId", str);
        this.f103285c.put("templateId", str);
        return this;
    }

    public final ProductDetailLandingParam W(Boolean bool) {
        this.f103284b.put("isAutoEasyLogin", bool != null ? bool.toString() : null);
        return this;
    }

    public final ProductDetailLandingParam W0(String str) {
        if (str != null) {
            this.f103284b.put(ProductDetailConstants.LANDING_PARAM_THEME, str);
        }
        return this;
    }

    public final ProductDetailLandingParam X(Boolean bool) {
        this.f103284b.put("isAutoEasyLoginMultiAccounts", bool != null ? bool.toString() : null);
        return this;
    }

    public final ProductDetailLandingParam X0(ImageVO imageVO) {
        Y0(imageVO);
        return this;
    }

    public final ProductDetailLandingParam Y(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_EGIFT_PROMOTION, str);
        this.f103285c.put(ProductDetailConstants.LANDING_PARAM_EGIFT_PROMOTION, str);
        return this;
    }

    public final void Y0(ImageVO imageVO) {
        if (imageVO != null) {
            imageVO.setUrl(UrlUtil.e(imageVO.getUrl()));
        }
        this.f103286d = imageVO;
    }

    public final ProductDetailLandingParam Z(String str) {
        this.f103284b.put("itemId", str);
        this.f103285c.put("itemId", str);
        return this;
    }

    public final ProductDetailLandingParam Z0(String str) {
        this.f103284b.put("title", str);
        return this;
    }

    public final String a() {
        String str = (String) this.f103284b.get("autoEasyLoginV2Result");
        return str == null ? "" : str;
    }

    public final ProductDetailLandingParam a0(String str) {
        this.f103284b.put("itemProductId", str);
        this.f103285c.put("itemProductId", str);
        return this;
    }

    public final ProductDetailLandingParam a1(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("toggleViewType", str);
        }
        return this;
    }

    public final String b() {
        return (String) this.f103284b.get("categoryId");
    }

    public final ProductDetailLandingParam b0(String str) {
        this.f103284b.put("kan3CategoryIdForPac", str);
        this.f103285c.put("kan3CategoryIdForPac", str);
        return this;
    }

    public final ProductDetailLandingParam b1(String str) {
        this.f103284b.put("unitPrice", str);
        return this;
    }

    public final String c() {
        return (String) this.f103284b.get("cdpEntryType");
    }

    public final ProductDetailLandingParam c0(String str) {
        this.f103284b.put("korePlacement", str);
        this.f103285c.put("korePlacement", str);
        return this;
    }

    public final ProductDetailLandingParam c1(boolean z9) {
        this.f103284b.put(ProductDetailConstants.LANDING_UNIT_PRICE_WITH_DELIVERY_FEE, String.valueOf(z9));
        this.f103285c.put(ProductDetailConstants.LANDING_UNIT_PRICE_WITH_DELIVERY_FEE, String.valueOf(z9));
        return this;
    }

    public final ContributionVO d() {
        return this.f103287e;
    }

    public final ProductDetailLandingParam d0(String str) {
        this.f103284b.put("koreSubPlacement", str);
        this.f103285c.put("koreSubPlacement", str);
        return this;
    }

    public final ProductDetailLandingParam d1(boolean z9) {
        this.f103284b.put(ProductDetailConstants.LANDING_USE_NEW_API_CONVENTION, String.valueOf(z9));
        this.f103285c.put(ProductDetailConstants.LANDING_USE_NEW_API_CONVENTION, String.valueOf(z9));
        return this;
    }

    public final String e() {
        String str = (String) this.f103284b.get("enableAutoEasyLoginFromFailedUser");
        return str == null ? "" : str;
    }

    public final ProductDetailLandingParam e0(String str) {
        this.f103284b.put("landingAfterAction", str);
        this.f103285c.put("landingAfterAction", str);
        return this;
    }

    public final ProductDetailLandingParam e1(String str) {
        this.f103284b.put("vendorId", str);
        this.f103285c.put("vendorId", str);
        return this;
    }

    public final boolean f() {
        return Intrinsics.areEqual(this.f103284b.get("isAutoEasyLogin"), "true");
    }

    public final ProductDetailLandingParam f0(String str) {
        this.f103284b.put("layoutScenario", str);
        this.f103285c.put("layoutScenario", str);
        return this;
    }

    public final ProductDetailLandingParam f1(String str) {
        this.f103284b.put("vendorItemId", str);
        this.f103285c.put("vendorItemId", str);
        return this;
    }

    public final boolean g() {
        return Intrinsics.areEqual(this.f103284b.get("isAutoEasyLoginMultiAccounts"), "true");
    }

    public final ProductDetailLandingParam g0(String str) {
        this.f103284b.put("navigationType", str);
        this.f103285c.put("navigationType", str);
        return this;
    }

    public final ProductDetailLandingParam g1(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put(ProductDetailConstants.LANDING_PARAM_VENDOR_ITEM_ID_RANKING_LIST, str);
            this.f103285c.put(ProductDetailConstants.LANDING_PARAM_VENDOR_ITEM_ID_RANKING_LIST, str);
        }
        return this;
    }

    public final String h() {
        return (String) this.f103284b.get("itemId");
    }

    public final ProductDetailLandingParam h0(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put(ProductDetailConstants.LANDING_PARAM_NEED_SRC_COUPON, str);
            this.f103285c.put(ProductDetailConstants.LANDING_PARAM_NEED_SRC_COUPON, str);
        }
        return this;
    }

    public final ProductDetailLandingParam h1(String str) {
        this.f103284b.put("vendorItemPackageId", str);
        this.f103285c.put("vendorItemPackageId", str);
        return this;
    }

    public final String i() {
        return (String) this.f103284b.get("itemProductId");
    }

    public final ProductDetailLandingParam i0(String str) {
        if (str != null && str.length() > 0) {
            this.f103284b.put("omsPageId", str);
            this.f103285c.put("omsPageId", str);
        }
        return this;
    }

    public final ProductDetailLandingParam i1(String str) {
        this.f103284b.put("vipId", str);
        this.f103285c.put("vipId", str);
        return this;
    }

    public final String j() {
        return (String) this.f103284b.get("layoutScenario");
    }

    public final ProductDetailLandingParam j0(String str) {
        this.f103284b.put("originalPrice", str);
        return this;
    }

    public final ProductDetailLandingParam j1(Boolean bool) {
        this.f103284b.put(ProductDetailConstants.TTI_WEB_SCHEMA, bool != null ? bool.toString() : null);
        return this;
    }

    public final HashMap k() {
        return this.f103284b;
    }

    public final ProductDetailLandingParam k0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_OUTBOUND_SHIPPING_PLACE_ID, str);
        this.f103285c.put(ProductDetailConstants.LANDING_PARAM_OUTBOUND_SHIPPING_PLACE_ID, str);
        return this;
    }

    public final ProductDetailLandingParam k1(String str) {
        this.f103284b.put(ProductDetailConstants.TTI_WEB_SCHEMA_URL, str);
        return this;
    }

    public final String l() {
        try {
            StringBuilder sbI = UrlParamsHandler.i(this.f103283a);
            sbI.append("/modular/v1/endpoints/112322/sdp/v2/platform/products/" + this.f103284b.get("productId"));
            sbI.append("/preload");
            String string = sbI.toString();
            Intrinsics.checkNotNull(string);
            return string;
        } catch (Exception unused) {
            ErrorCollectorFacadeObject.INSTANCE.startActionCrashlyticsCollect(new Exception("ProductDetail Failed To Build Preload Image Url : params:" + this.f103284b + ", requestParams: " + this.f103285c));
            return "";
        }
    }

    public final ProductDetailLandingParam l0(String str) {
        this.f103284b.put("pickType", str);
        this.f103285c.put("pickType", str);
        return this;
    }

    public final ProductDetailLandingParam l1(String str) {
        this.f103284b.put("widgetPosition", str);
        this.f103285c.put("widgetPosition", str);
        return this;
    }

    public final List m() {
        ArrayList arrayList = new ArrayList();
        for (Object obj : this.f103285c.entrySet()) {
            Intrinsics.checkNotNullExpressionValue(obj, "next(...)");
            Map.Entry entry = (Map.Entry) obj;
            if (StringUtil.t((String) entry.getValue())) {
                if (Intrinsics.areEqual(entry.getKey(), "productId") || Intrinsics.areEqual(entry.getKey(), "itemId")) {
                    arrayList.add(entry);
                }
                if (Intrinsics.areEqual(entry.getKey(), "sourceType") && this.f103284b.containsKey(ProductDetailConstants.LANDING_PARAM_PRODUCT_IMAGE_SCALE_TYPE)) {
                    arrayList.add(entry);
                }
            }
        }
        return arrayList;
    }

    public final ProductDetailLandingParam m0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_PREVIEW, str);
        this.f103285c.put(ProductDetailConstants.LANDING_PARAM_PREVIEW, str);
        return this;
    }

    public final String n() {
        return (String) this.f103284b.get(ProductDetailConstants.LANDING_PARAM_PRE_ACTIVITY);
    }

    public final ProductDetailLandingParam n0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_PRE_ACTIVITY, str);
        return this;
    }

    public final String o() {
        return (String) this.f103284b.get("productId");
    }

    public final ProductDetailLandingParam o0(String str) {
        this.f103284b.put("previousCategoryId", str);
        this.f103285c.put("previousCategoryId", str);
        return this;
    }

    public final String p() {
        return (String) this.f103284b.get(ProductDetailConstants.LANDING_PARAM_PRODUCT_IMAGE_SCALE_TYPE);
    }

    public final ProductDetailLandingParam p0(String str) {
        this.f103284b.put("previousKeyword", str);
        this.f103285c.put("previousKeyword", str);
        return this;
    }

    public final String q() {
        return (String) this.f103284b.get(ProductDetailConstants.LANDING_PARAM_PRODUCT_IMAGE_WIDTH_HEIGHT_RATIO);
    }

    public final ProductDetailLandingParam q0(String str) {
        this.f103284b.put(ProductDetailConstants.TTI_PREVIOUS_VIEW_TYPE, str);
        return this;
    }

    public final String r() {
        return (String) this.f103284b.get("rank");
    }

    public final ProductDetailLandingParam r0(String productId) {
        Intrinsics.checkNotNullParameter(productId, "productId");
        this.f103284b.put("productId", productId);
        return this;
    }

    public final List s() {
        ArrayList arrayList = new ArrayList();
        for (Object obj : this.f103285c.entrySet()) {
            Intrinsics.checkNotNullExpressionValue(obj, "next(...)");
            Map.Entry entry = (Map.Entry) obj;
            if (StringUtil.t((String) entry.getValue())) {
                arrayList.add(entry);
            }
        }
        return arrayList;
    }

    public final ProductDetailLandingParam s0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_PRODUCT_IMAGE_SCALE_TYPE, str);
        return this;
    }

    public final List t() {
        return s();
    }

    public final ProductDetailLandingParam t0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_PRODUCT_IMAGE_WIDTH_HEIGHT_RATIO, str);
        return this;
    }

    public final String u() {
        return (String) this.f103284b.get("searchId");
    }

    public final ProductDetailLandingParam u0(String str) {
        this.f103284b.put("promotionId", str);
        this.f103285c.put("promotionId", str);
        return this;
    }

    public final String v() {
        return (String) this.f103284b.get("keyword");
    }

    public final ProductDetailLandingParam v0(String str) {
        this.f103284b.put("pvId", str);
        this.f103285c.put("pvId", str);
        return this;
    }

    public final String w() {
        return (String) this.f103284b.get("searchRank");
    }

    public final ProductDetailLandingParam w0(String str) {
        this.f103284b.put("rank", str);
        this.f103285c.put("rank", str);
        return this;
    }

    public final String x() {
        return (String) this.f103284b.get("sourceType");
    }

    public final ProductDetailLandingParam x0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_RATING_AVERAGE, str);
        return this;
    }

    public final String y() {
        return (String) this.f103284b.get("subSourceType");
    }

    public final ProductDetailLandingParam y0(String str) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_RATING_COUNT, str);
        return this;
    }

    public final ImageVO z() {
        return this.f103286d;
    }

    public final ProductDetailLandingParam z0(boolean z9) {
        this.f103284b.put(ProductDetailConstants.LANDING_PARAM_RATING_HIGHLIGHT, String.valueOf(z9));
        return this;
    }
}
