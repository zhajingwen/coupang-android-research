# Coupang Android 9.5.1 — 模块化 API 端点清单（Tier 1）

> 网关形态：`https://cmapi.coupang.com/modular/v1/endpoints/{endpointId}/{resourcePath}`

> 来源：`base.apk` 全量 smali + jadx 源码字面量扫描。共 **280** 条路径、**271** 个 endpointId。

> `endpointId` 是服务端路由键，**不是** REST 资源；同一资源路径可挂在多个 id 下（灰度/多版本）。


| endpointId | resourcePath | 域 | 验证状态 | 定义位置 |
|---|---|---|---|---|
| `2333` | `sdp/v2/platform/products` | 商品/SDP | ❌ 403（业务层风控，缺 sid/上下文） | `DpopProofTimingPathProvider.smali` |
| `2333` | `sdp/v2/platform/products/` | 商品/SDP | ❌ 403（业务层风控，缺 sid/上下文） | `ProductDetailLandingParam.smali` |
| `2334` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2335` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2338` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2351` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2352` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2353` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2354` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `2356` | `sdp/v2/widget/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `10086` | `sdp/v1/modules/products/{productId` | 商品/SDP | ❓ | `LiveUrlConstants.smali` |
| `11027` | `api/v1/viewer/product/page-list-subscribed-products` | 商品/SDP | ❓ | `ProductPushListInteractor.smali` |
| `11029` | `api/v1/viewer/product/unsubscribe-all-products` | 商品/SDP | ❓ | `ProductPushListInteractor.smali` |
| `12369` | `api/v3/viewer/live-room/products/options` | 商品/SDP | ❓ | `LiveUrlConstants.smali` |
| `12386` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `SdpUrlRefiner.smali` |
| `12434` | `sdp/v2/platform/independent-handlebar/products/` | 商品/SDP | ❓ | `LandingParam.smali` |
| `12603` | `sdp/member/membership` | 商品/SDP | ❓ | `WowCompleteLoadingPageFragment.smali` |
| `12631` | `api/v1/sdp/products/{productId}/items/{itemId}/vendor-items/{vendorItemId}/overlay` | 商品/SDP | ❓ | `LiveUrlConstants.smali` |
| `12949` | `v3/viewed-products` | 商品/SDP | ❓ | `RecentlyViewedConstants.smali` |
| `12991` | `v3/reviewer/writableProducts` | 商品/SDP | ❓ | `ReviewUrlProviderImpl.smali` |
| `12993` | `v3/reviewer/demandReviewProducts` | 商品/SDP | ❓ | `ReviewDemandRemoteDataSourceImpl.smali` |
| `112322` | `sdp/v2/platform/products/` | 商品/SDP | ❓ | `ProductDetailLandingParam.smali` |
| `125722` | `v3/products/wish-list/you-may-like` | 商品/SDP | ❓ | `WishConstants.smali` |
| `125729` | `api/v3/viewer/live-room/event/products` | 商品/SDP | ❓ | `LuckyDrawInteractor.smali` |
| `12371` | `address/autocomplete` | 搜索 | ❓ | `TWIntroDefault.smali` |
| `12384` | `api/v1/viewer/search` | 搜索 | ⚠️ 200 但 RET9999（业务参数） | `LiveUrlConstants.smali` |
| `12385` | `api/v1/viewer/search/recommended-creators` | 搜索 | ❓ | `LiveUrlConstants.smali` |
| `12427` | `address/search-cvs` | 搜索 | ❓ | `TWIntroDefault.smali` |
| `12677` | `address/autocomplete` | 搜索 | ❓ | `AddressApi.smali` |
| `12679` | `address/search-cvs` | 搜索 | ❓ | `CvsApi.smali` |
| `12730` | `search-home/banner` | 搜索 | ❓ | `SearchRedesignViewModel.smali` |
| `12839` | `v2/querysuggestion` | 搜索 | ❓ | `SearchConstants.smali` |
| `12881` | `visual-search` | 搜索 | ❓ | `ImageSearchDataSourceImpl.smali` |
| `12885` | `visual-search/download` | 搜索 | ❓ | `ObjectDetectionModelDataSourceImpl.smali` |
| `12886` | `visual-search/imageUploadUrl` | 搜索 | ❓ | `ImageSearchDataSourceImpl.smali` |
| `12891` | `visual-search/check-model` | 搜索 | ❓ | `ModelFileNameProviderImpl.smali` |
| `12972` | `v3/review-search` | 搜索 | ❓ | `ProductReviewListUrlProviderImpl.smali` |
| `12994` | `v1/autocomplete` | 搜索 | ❓ | `SearchConstants.smali` |
| `13033` | `visualsearch/consent` | 搜索 | ❓ | `VisualSearchConsentDataSourceImpl.smali` |
| `13034` | `visualsearch/consent/config` | 搜索 | ❓ | `VisualSearchConsentDataSourceImpl.smali` |
| `125724` | `searchbar` | 搜索 | ❓ | `ApiEndpoints.smali` |
| `555` | `target-promotion-nudging` | 优惠/促销 | ❓ | `GlobalIntroDefault.smali` |
| `604` | `app-installed-popup-nudging` | 优惠/促销 | ❓ | `GlobalIntroDefault.smali` |
| `605` | `opt-in-popup-nudging` | 优惠/促销 | ❓ | `GlobalIntroDefault.smali` |
| `5553` | `bottom/message-box-nudging` | 优惠/促销 | ❓ | `GlobalIntroDefault.smali` |
| `10044` | `api/v1/viewer/live-room/coupon/download` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `10057` | `first-review-nudging` | 优惠/促销 | ❓ | `GlobalIntroDefault.smali` |
| `10092` | `api/v1/viewer/live-room/coupon/download-all` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `10099` | `promotion-header-nudging` | 优惠/促销 | ❓ | `PromotionHeaderRepositoryImpl.smali` |
| `10108` | `api/v1/viewer/live-room/coupons-new` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `11055` | `GET/api/coupon-mission/get-coupon-mission-detail-list` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `11059` | `api/v1/live-room/coupon-tooltip-info` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `12514` | `api/v3/live-room/mission-coupons` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `12665` | `api/v1/live-room/coupon/download/vendor-item` | 优惠/促销 | ❓ | `LiveUrlConstants.smali` |
| `600` | `seller/collection/categories` | 浏览/推荐 | ❓ | `GlobalIntroDefault.smali` |
| `901` | `mlp/mlgw/v1/modules/paged-reco-feeds` | 浏览/推荐 | ❓ | `MlgwApiProviderNew.smali` |
| `907` | `mlp/v1/modules/single-product-ads-landing` | 浏览/推荐 | ❓ | `MlpApiProvider.smali` |
| `10102` | `api/v1/home/category` | 浏览/推荐 | ✅ 200 RET0000 (8,638B) — 端到端验证 | `HomePagerInteractor.smali` |
| `11034` | `api/activity/poll/recordPoll` | 浏览/推荐 | ❓ | `LiveUrlConstants.smali` |
| `11053` | `category-page-meta/{idType}/{id}` | 浏览/推荐 | ❓ | `GlobalIntroDefault.smali` |
| `12383` | `global/categories/home` | 浏览/推荐 | ❓ | `TWIntroDefault.smali` |
| `12432` | `notice-popup` | 浏览/推荐 | ❓ | `GlobalIntroDefault.smali` |
| `12521` | `templates` | 浏览/推荐 | ❓ | `OkHttpTemplateProvider.smali` |
| `12602` | `mlp/v1/modules/trafficSplit` | 浏览/推荐 | ❓ | `MlpConstant.smali` |
| `12752` | `splash-screen` | 浏览/推荐 | ❓ | `SplashScreenRemoteDataSourceImpl.smali` |
| `12770` | `api/v1/program-collection-page` | 浏览/推荐 | ❓ | `LiveUrlConstants.smali` |
| `12821` | `mktlandingweb/api/v1/dal/` | 浏览/推荐 | ❓ | `MlpConstant.smali` |
| `12983` | `api/ui/auth-page/get-pin-auth` | 浏览/推荐 | ❓ | `PayboxApiUrl.smali` |
| `12984` | `api/ui/auth-page/verify-password` | 浏览/推荐 | ❓ | `PayboxApiUrl.smali` |
| `12985` | `api/auth-page/verify-biometric-auth` | 浏览/推荐 | ❓ | `PayboxApiUrl.smali` |
| `12986` | `api/auth-page/get-public-key` | 浏览/推荐 | ❓ | `PayboxApiUrl.smali` |
| `12987` | `api/auth-page/activate-biometric-auth` | 浏览/推荐 | ❓ | `PayboxApiUrl.smali` |
| `112234` | `variable-templates` | 浏览/推荐 | ✅ 200（3 MB 模板注册表） | `DcoBulkDownloader.smali` |
| `125714` | `mlp/mlgw/v1/modules/lapsed-reco-feeds` | 浏览/推荐 | ❓ | `MlgwApiProviderNew.smali` |
| `125738` | `mlp/v1/modules/organic-landing` | 浏览/推荐 | ❓ | `MlpApiProvider.smali` |
| `125748` | `mlp/v1/modules/mlp-landing` | 浏览/推荐 | ❓ | `MlpConstant.smali` |
| `10062` | `cart/tooltipInfo` | 购物车 | ❓ | `GlobalIntroDefault.smali` |
| `10127` | `api/v1/viewer/cart/itemCount` | 购物车 | ❓ 未验证 | `LivePlayerInteractorImpl.smali` |
| `10106` | `v1/seller-review` | 评价 | ❓ | `SellerReviewNotificationDetailUrlProviderImpl.smali` |
| `11071` | `api/preview/get-preview-calendar` | 评价 | ❓ | `LiveHomeFollowInteractor.smali` |
| `11072` | `api/preview/get-preview-page` | 评价 | ❓ | `LiveHomeFollowInteractor.smali` |
| `12667` | `api/preview/top-content` | 评价 | ❓ | `LiveHomeFollowInteractor.smali` |
| `12960` | `v3/review/interactionHistory` | 评价 | ❓ | `LoadReviewAlarmUseCaseImpl.smali` |
| `12961` | `v3/review/interactionHistory/check` | 评价 | ❓ | `RequestAlarmCheckUseCaseImpl.smali` |
| `12962` | `v3/review/home` | 评价 | ❓ | `ReviewLoungeRemoteDataSourceImpl.smali` |
| `12963` | `v3/review/bestReview` | 评价 | ❓ | `UpdateBestReviewUseCaseImpl.smali` |
| `12964` | `v3/review` | 评价 | ❓ | `ReviewUrlProviderImpl.smali` |
| `12965` | `v3/review/video` | 评价 | ❓ | `ReviewWriteRemoteDataSourceImpl.smali` |
| `12973` | `v1/seller-review/detail/{vendorId}` | 评价 | ❓ | `SellerReviewDetailUrlProvider.smali` |
| `12977` | `v3/review/writable-info` | 评价 | ❓ | `ReviewUrlDataSourceImpl.smali` |
| `12978` | `v3/review/write-template` | 评价 | ❓ | `ReviewUrlProviderImpl.smali` |
| `12979` | `v3/review/modify-template` | 评价 | ❓ | `ReviewUrlProviderImpl.smali` |
| `12980` | `v1/review/one-page-write/template` | 评价 | ❓ | `IntentProductData.smali` |
| `12982` | `v1/review/one-page-write/submit` | 评价 | ❓ | `ReviewableProductListViewModel.smali` |
| `627` | `api/checkout/render/checkoutId/` | 订单/支付/地址 | ❓ | `LandingRemoteDataSourceImpl.smali` |
| `635` | `api/count/orderFormLoadSuccess` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `636` | `api/count/paymentStart` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `11171` | `address/store-info` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `11172` | `address/guide` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12372` | `address/get-address-book` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12373` | `address/coord2location` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12374` | `address/default` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12375` | `address/delete` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12376` | `address/get-form` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12377` | `address/keyword2location` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12378` | `address/normalize` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12379` | `address/recommend` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12380` | `address/set-default` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12381` | `address/alltags` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12382` | `address/upsert` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12415` | `api/v1/payments/i18n/payment-methods/default-payment-method` | 订单/支付/地址 | ❓ | `PaymentApiUrl.smali` |
| `12416` | `api/v1/payments/i18n/payment-methods/payment-method` | 订单/支付/地址 | ❓ | `PaymentApiUrl.smali` |
| `12417` | `api/v1/payments/i18n/paybox/payment-info` | 订单/支付/地址 | ❓ | `PaymentApiUrl.smali` |
| `12418` | `api/v1/payments/i18n/payment-methods/payment-info` | 订单/支付/地址 | ❓ | `PaymentApiUrl.smali` |
| `12426` | `address/get-user-cvs-list` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12428` | `address/upsert-cvs` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12429` | `address/update-cvs-pickup` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12501` | `api/repayment/landing` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `12502` | `api/repayment/prepay` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `12503` | `address/tooltip` | 订单/支付/地址 | ❓ | `TWIntroDefault.smali` |
| `12676` | `address/get-user-cvs-list` | 订单/支付/地址 | ❓ | `CvsApi.smali` |
| `12678` | `address/get-form` | 订单/支付/地址 | ❓ | `AddressApi.smali` |
| `12680` | `address/upsert-cvs` | 订单/支付/地址 | ❓ | `CvsApi.smali` |
| `12681` | `address/coord2location` | 订单/支付/地址 | ❓ | `CvsApi.smali` |
| `12682` | `address/cvs-pickup-validate-info` | 订单/支付/地址 | ❓ | `PickupInfoRemoteDataSourceImpl.smali` |
| `12683` | `address/update-cvs-pickup` | 订单/支付/地址 | ❓ | `PickupInfoRemoteDataSourceImpl.smali` |
| `12743` | `api/app/v1/address/user-pickup-validate-info` | 订单/支付/地址 | ❓ | `PickupInfoRemoteDataSourceImpl.smali` |
| `12792` | `api/pay-box/get` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `12799` | `api/v1/pay-box/get-card-installment` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `12800` | `api/v1/pay-box/checkout/payload` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `12916` | `api/ui/pay-box/get` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `12917` | `api/ui/pay-box/get-card-installment` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `12918` | `api/ui/pay-box/checkout/payload` | 订单/支付/地址 | ❓ | `PayboxApiUrl.smali` |
| `112269` | `api/repayment/paybox` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `112270` | `api/repayment/cashReceipt` | 订单/支付/地址 | ❓ | `CheckoutConstants.smali` |
| `10034` | `api/v1/live-room-interact/follow/add` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10037` | `api/v1/streamer/home` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `10039` | `api/v1/viewer/follow/new/check` | 直播 | ❓ | `LiveHomeMainInteractor.smali` |
| `10040` | `api/v1/viewer/live-home` | 直播 | ❓ | `LiveHomeMainInteractor.smali` |
| `10041` | `api/v1/viewer/live-room-batch/complain` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10048` | `api/v1/viewer/userSig` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10051` | `api/v1/live-room-interact/follow/remove` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10052` | `api/v1/viewer/follow/list` | 直播 | ❓ | `FollowListInteractor.smali` |
| `10056` | `api/v1/viewer/live-room-batch/get-pull-url` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10090` | `api/v1/viewer/setNickname` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `10091` | `api/v1/viewer/getNickname` | 直播 | ❓ | `NicknameLiveData.smali` |
| `10105` | `api/viewer/task/check-task` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10110` | `api/live-room-batch/subscribe-live-stream` | 直播 | ❓ | `NoticeDetailInteractor.smali` |
| `10111` | `api/live-room-batch/unsubscribe-live-stream` | 直播 | ❓ | `NoticeDetailInteractor.smali` |
| `10116` | `api/v1/live/room/announce/liveRoomId/{productId` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `10117` | `api/v1/live/chatList` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `10121` | `api/v1/subscribe-streamer` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `10122` | `api/v1/unsubscribe-streamer` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `10125` | `api/v1/switch-off-all-streamer-switch` | 直播 | ❓ | `FollowListInteractor.smali` |
| `10128` | `api/viewer/config/params` | 直播 | ❓ | `ConfigServiceImpl.smali` |
| `10129` | `api/viewer/mine/page` | 直播 | ❓ | `MyLiveInteractor.smali` |
| `10130` | `api/viewer/mine/delete-items` | 直播 | ❓ | `MyLiveInteractor.smali` |
| `11013` | `api/v1/viewer/live-room-batch/preview/detail` | 直播 | ❓ | `NoticeDetailInteractor.smali` |
| `11020` | `api/v1/viewer/product/getImageList` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `11022` | `api/v1/live/room/share` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `11028` | `api/v1/viewer/product/subscribe-product` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `11030` | `api/v1/viewer/product/unsubscribe-product` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `11036` | `api/v1/viewer/time-calibration` | 直播 | ❓ | `LuckyDrawInteractor.smali` |
| `11037` | `api/v1/viewer/event/announcement` | 直播 | ❓ | `LuckyDrawInteractor.smali` |
| `11038` | `api/v1/viewer/event/result` | 直播 | ❓ | `LuckyDrawInteractor.smali` |
| `11039` | `api/v1/viewer/event/unconfirmed-rewards` | 直播 | ❓ | `LuckyDrawInteractor.smali` |
| `11040` | `api/v1/viewer/event/winner/confirm` | 直播 | ❓ | `LuckyDrawInteractor.smali` |
| `11050` | `api/v1/viewer/tag/subscribe` | 直播 | ❓ | `TagSubscribeInteractor.smali` |
| `11051` | `api/v1/viewer/tag/subscribe-status` | 直播 | ❓ | `TagSubscribeInteractor.smali` |
| `11052` | `api/v1/viewer/tag/unsubscribe` | 直播 | ❓ | `TagSubscribeInteractor.smali` |
| `11065` | `api/v1/viewer/exclusive` | 直播 | ❓ | `HomeSpecialInteractor.smali` |
| `11068` | `api/v2/viewer/live-home` | 直播 | ❓ | `LiveHomeMainInteractor.smali` |
| `11069` | `api/v1/viewer/categoryTagLives` | 直播 | ❓ | `HomeCategoryInteractor.smali` |
| `12516` | `api/v3/viewer/live-room/attachment` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `12517` | `api/v3/viewer/live-room/base` | 直播 | ❓ | `RecommendVideoSourceLiveData.smali` |
| `12519` | `api/v3/viewer/live-room/product-list` | 直播 | ❓ | `LivePlayerInteractorImpl.smali` |
| `12533` | `api/v1/live-room/praise` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `12534` | `api/v3/swipe/liveFeeds` | 直播 | ❓ | `LiveRoomDataProviderImpl.smali` |
| `12542` | `api/viewer/page/content` | 直播 | ❓ | `WidgetDetailInteractor.smali` |
| `12713` | `api/v1/viewer/cash/back/page` | 直播 | ❓ | `CashbackLiveData.smali` |
| `12966` | `v3/reviewer` | 直播 | ❓ | `ReviewerProfileDataSourceImpl.smali` |
| `12967` | `v3/reviewer/display-image/reset` | 直播 | ❓ | `ReviewerProfileDataSourceImpl.smali` |
| `12968` | `v3/reviewer/reviews` | 直播 | ❓ | `WrittenReviewDataSourceImpl.smali` |
| `12969` | `v3/reviewer/top` | 直播 | ❓ | `UpdateReviewerRankListUseCaseImpl.smali` |
| `12989` | `v3/reviewer` | 直播 | ❓ | `ReviewerProfileDataSourceImpl.smali` |
| `12990` | `v3/reviewer/reviews` | 直播 | ❓ | `WrittenReviewDataSourceImpl.smali` |
| `125710` | `api/v3/viewer/live-room/nudge-reco` | 直播 | ❓ | `LiveUrlConstants.smali` |
| `125717` | `api/pick-live/get-calendar-page` | 直播 | ❓ | `CoupangPickDetailInteractor.smali` |
| `125718` | `api/pick-live/get-calendar` | 直播 | ❓ | `CoupangPickDetailInteractor.smali` |
| `125725` | `api/v1/viewer/syncNickname` | 直播 | ❓ | `SyncNicknameLiveData.smali` |
| `12594` | `api/v1/loginSession` | 鉴权 | ❓ | `CoupangLogin$Builder$loginSessionUrlProvider$1.smali` |
| `12595` | `api/v1/accessToken/action/exchange` | 鉴权 | ❓ | `CoupangLogin$Builder$tokenExchangeUrlProvider$1.smali` |
| `12619` | `api/v1/accessToken/action/generate` | 鉴权 | ❓ | `CoupangLogin$Builder$generateTokenUrlProvider$1.smali` |
| `12727` | `getAuthorizationCode` | 鉴权 | ❓ | `SsoRemoteDataSource.smali` |
| `12742` | `api/v2/authFlow/action/getAuthorizationCode` | 鉴权 | ❓ | `SsoRemoteDataSource.smali` |
| `12757` | `v1/biometric/login/context` | 鉴权 | ❓ | `BiometricApi.smali` |
| `12781` | `easy-login/banner` | 鉴权 | ❓ | `EasyLoginBannerApi.smali` |
| `12783` | `authenticate/login` | 鉴权 | ❓ | `CoupangLogin$Builder$loginEndpointUrlProvider$1.smali` |
| `12863` | `token/action/generate` | 鉴权 | ❓ | `GlobalDeviceUuidPaths.smali` |
| `12871` | `easylogin/login/options` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12872` | `easylogin/registration/options` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12873` | `easylogin/registration/verification` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12876` | `identities/delete` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12877` | `auto-login/banner` | 鉴权 | ❓ | `OTPPopupDataSourceImpl.smali` |
| `12878` | `identities/passkey/exist/by/uuid` | 鉴权 | ❓ | `PasskeyApi.smali` |
| `12890` | `api/v1/global/login/check` | 鉴权 | ❓ | `GlobalLoginCheckApi.smali` |
| `12926` | `front/v1/identities/validate` | 鉴权 | ❓ | `BiometricApi.smali` |
| `12927` | `front/v1/identities/proof` | 鉴权 | ❓ | `BiometricApi.smali` |
| `12928` | `front/v1/identities` | 鉴权 | ❓ | `BiometricApi.smali` |
| `12930` | `front/v1/authentication/refresh/ack` | 鉴权 | ❓ | `EasyLoginAckRefreshTokenAPI.smali` |
| `12934` | `front/v1/identities/delete` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12947` | `api/v2/easylogin/registration-migration/options` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12948` | `api/v2/easylogin/registration-migration/verification` | 鉴权 | ❓ | `EasyLoginV2Api.smali` |
| `12959` | `api/v1/token/exchange` | 鉴权 | ❓ | `CheckoutTokenRemoteDataSourceImpl.smali` |
| `13005` | `sandbox/v2/getAdToken` | 鉴权 | ❓ | `AdTokenRequester.smali` |
| `13041` | `passkey/registration/eligibility` | 鉴权 | ❓ | `GlobalDeviceUuidPaths.smali` |
| `13043` | `passkey/registration/verification` | 鉴权 | ❓ | `NativePasskeyApi.smali` |
| `13051` | `passkey/registration/options` | 鉴权 | ❓ | `GlobalDeviceUuidPaths.smali` |
| `13070` | `front/v1/passkey/uuid-migration` | 鉴权 | ❓ | `GlobalDeviceUuidMigrationApi.smali` |
| `13080` | `passkey/authentication/options` | 鉴权 | ❓ | `AuthEndpointPathSet$PreDefinedSet.smali` |
| `654` | `v3/ablist` | 埋点/实验/配置 | ❓ | `SignatureSkipConfig.smali` |
| `12530` | `ff/v1/featureFlag/tracking` | 埋点/实验/配置 | ❓ | `FeatureFlagInteractorImpl.smali` |
| `12531` | `ff/v1/featureFlagList` | 埋点/实验/配置 | ❓ | `DpopProofTimingPathProvider.smali` |
| `12595` | `api/v1/metrics/record` | 埋点/实验/配置 | ❓ | `CoupangLogin$Builder$e2eMetricReportUrlProvider$1.smali` |
| `12900` | `ff/v1/featureFlag/batchTracking` | 埋点/实验/配置 | ❓ | `FeatureFlagInteractorImpl.smali` |
| `26` | `recommended-keywords/list` | 其他 | ❓ | `SearchConstants.smali` |
| `34` | `travel/gateway/layout` | 其他 | ❓ | `GlobalIntroDefault.smali` |
| `559` | `modular-eats/list` | 其他 | ❓ | `EatsStoreListPresenter.smali` |
| `627` | `api` | 其他 | ❓ | `CheckoutConstants.smali` |
| `651` | `api/count/standardMetric` | 其他 | ❓ | `CheckoutConstants.smali` |
| `3335` | `api/activity/turntable/save` | 其他 | ❓ | `RouletteInteractor.smali` |
| `10097` | `POST/api/v1/push-message` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `10123` | `api/v1/enable-night-send` | 其他 | ❓ | `FollowListInteractor.smali` |
| `10124` | `api/v1/disable-night-send` | 其他 | ❓ | `FollowListInteractor.smali` |
| `11017` | `api/push-notification/get-manual-push-switch-value` | 其他 | ❓ | `ManualPushInteractor.smali` |
| `11018` | `api/push-notification/unsubscribe-manual-push` | 其他 | ❓ | `ManualPushInteractor.smali` |
| `11019` | `api/push-notification/subscribe-manual-push` | 其他 | ❓ | `ManualPushInteractor.smali` |
| `11035` | `api/activity/poll/getUserOption` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `11041` | `main-lite-config` | 其他 | ❓ | `GlobalIntroDefault.smali` |
| `11083` | `api/v1/sub/listSubscribedShops` | 其他 | ❓ | `StoreFollowListInteractorImpl.smali` |
| `11170` | `member-agreement/confirm/policyOver18Agreement` | 其他 | ❓ | `TWIntroDefault.smali` |
| `12353` | `api/v1/video/short-form-list` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `12364` | `v3/members` | 其他 | ❓ | `WishConstants.smali` |
| `12364` | `v3/members/%s/wish-items` | 其他 | ❓ | `CartWishListLoadContentRemoteDataSourceKt.smali` |
| `12370` | `global/on-boarding` | 其他 | ❓ | `TWIntroDefault.smali` |
| `12592` | `api/v1/im/host/chat/list` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `12647` | `api/v3/wishlist/items/sdp` | 其他 | ❓ | `WishConstants.smali` |
| `12647` | `api/v3/wishlist/items/sdp/%d/%d/%d/delete` | 其他 | ❓ | `WishHandlerImpl.smali` |
| `12647` | `api/v3/wishlist/items/sdp/%s/%s/%s/delete` | 其他 | ❓ | `DeleteWishItemRemoteDataSourceImpl.smali` |
| `12649` | `api/v3/wishlist/items/ddp` | 其他 | ❓ | `WishConstants.smali` |
| `12649` | `api/v3/wishlist/items/ddp/%d/delete` | 其他 | ❓ | `DeleteWishItemRemoteDataSourceImpl.smali` |
| `12740` | `api/v1/subscribe-program` | 其他 | ❓ | `LivePlayerInteractorImpl.smali` |
| `12741` | `api/v1/unsubscribe-program` | 其他 | ❓ | `LivePlayerInteractorImpl.smali` |
| `12746` | `api/activity/interaction/signUp` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `12747` | `api/activity/interaction/announcement` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `12769` | `api/v1/batch-subscribe-programs` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `12772` | `single-ad-vo` | 其他 | ❓ | `WishAdsRepositoryImpl.smali` |
| `12784` | `ssoParameters/action/validate` | 其他 | ❓ | `SsoRemoteDataSource.smali` |
| `12811` | `v1-3/mobileAppInfo/region` | 其他 | ❓ | `UpdateSelectedRegionUseCaseImpl.smali` |
| `12819` | `social/securitycontexts` | 其他 | ❓ | `AuthEndpointPathSet$PreDefinedSet.smali` |
| `12859` | `api/v1/market/action/switch` | 其他 | ❓ | `MarketSwitchApi.smali` |
| `12931` | `front/v1/ecommerce/accounts/me/notification-agreements` | 其他 | ❓ | `UpdatePushSettingDataSourceImpl.smali` |
| `12933` | `front/v1/ecommerce/accounts/me/consent-requirement` | 其他 | ❓ | `CheckConsentApi.smali` |
| `12940` | `v3/members/wish-items-v2` | 其他 | ❓ | `WishConstants.smali` |
| `12944` | `v3/wishlist/count` | 其他 | ❓ | `WishConstants.smali` |
| `12946` | `api/v3/wishlist/items/ddp` | 其他 | ❓ | `WishConstants.smali` |
| `12946` | `api/v3/wishlist/items/ddp/%d` | 其他 | ❓ | `WishHandlerImpl.smali` |
| `12951` | `api/v3/wishlist/items/ddp` | 其他 | ❓ | `WishConstants.smali` |
| `12951` | `api/v3/wishlist/items/ddp/%d` | 其他 | ❓ | `WishHandlerImpl.smali` |
| `12952` | `m/r` | 其他 | ❓ | `DeviceSecuritySdk.smali` |
| `12953` | `m/c` | 其他 | ❓ | `DeviceSecuritySdk$1.smali` |
| `12955` | `m/er` | 其他 | ❓ | `DeviceSecuritySdk.smali` |
| `13023` | `front/v1/accounts/me/state` | 其他 | ❓ | `UserKVApi.smali` |
| `13024` | `front/v1/accounts/me/state` | 其他 | ❓ | `UserKVApi.smali` |
| `33335` | `api/activity/turntable/run` | 其他 | ❓ | `RouletteInteractor.smali` |
| `112271` | `superapp-retail-upgraded-popup` | 其他 | ❓ | `TWIntroDefault.smali` |
| `112320` | `api/v1/report/customer/message` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `125723` | `api/v1/im/reply/list` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `1257164` | `api/push-notification/get-push-config` | 其他 | ❓ | `LiveUrlConstants.smali` |
| `1257173` | `frequent-bought-item/list` | 其他 | ❓ | `FbiConstants.smali` |


---

## 页面端点（`/modular/v1/pages/{pageId}/{name}`）

| pageId | 路径 | 说明 |
|---|---|---|
| `32` | `/modular/v1/pages/32/home/main` | 首页（已实测 200 / 139 KB） |
| `45` | `/modular/v1/pages/45/home/main` | 首页 B 版 |
| `43` | `/modular/v1/pages/43/search-home` | 搜索首页 |
| `47` | `/modular/v1/pages/47/sdp-atf-ads` | SDP 首屏广告 |
| `53` | `/modular/v1/pages/53/ad-info` | 广告信息 |
| `20` | `/modular/v1/pages/20/products/promotions/{promotionId}` | 促销落地页 |
| `11` | `/modular/v1/pages/11/products/brand-shop` | — |
| `12` | `/modular/v1/pages/12/products/brand-shop/components/{componentId}` | — |
| `7` | `/modular/v1/pages/7/products/brand-shop/collection` | — |
| `9` | `/modular/v1/pages/9/seller/collection/list` | — |
| `10` | `/modular/v1/pages/10/seller/collection/detail` | — |
| `29` | `/modular/v1/pages/29/seller/collection/search` | — |
| `2` | `/modular/v1/pages/2/seller/store/webView` | — |
| `49` | `/modular/v1/pages/49/rlp/landing` | — |
| `55` | `/modular/v1/pages/55/rlp/carousel/image-gallery` | — |
| `56` | `/modular/v1/pages/56/rlp/carousel/video-gallery` | — |
| `10100` | `/modular/v1/pages/10100/rdp/landing` | — |
| `10101` | `/modular/v1/pages/10101/rlp/carousel/image-gallery` | — |
| `10102` | `/modular/v1/pages/10102/rlp/carousel/video-gallery` | — |
| `10103` | `/modular/v1/pages/10103/rlp/landing` | — |
| `10104` | `/modular/v1/pages/10104/rst/landing` | — |
| `54` | `/modular/v1/pages/54/rdp/landing` | — |

---

## SDP（商品详情）端点分工 — 由 `SdpUrlRefiner` 的正则常量确定

`com/coupang/mobile/domain/sdp/monitoring/malfunction/SdpUrlRefiner` 的 `<clinit>` 里硬编码了
**完整的 SDP URL 正则表**，这是判断"哪个 endpointId 对应哪个 PDP 子资源"的一手依据：

| endpointId | 资源模板 | 用途 |
|---|---|---|
| **2333** | `sdp/v2/platform/products/{productId}` | **PDP 主文档** |
| **2338** | `.../products/{productId}/option-list` | 选项列表 |
| **2334** | `.../products/{productId}/items/{itemId}/vendor-items/{vendorItemId}` | 单品详情 |
| **2355** | `.../vendor-items/{vendorItemId}/option-picker` | 选项选择器 |
| **2353** | `.../vendor-items/{vendorItemId}/fashion-option-picker` | 服饰尺码选择器 |
| **2352** | `.../vendor-items/{vendorItemId}/fashion-handlebar` | 服饰 handlebar |
| **2335** | `.../vendor-items/{vendorItemId}/handlebar` | 通用 handlebar |
| **12386** | `.../vendor-items/{vendorItemId}/instant-option-picker` | 即时购买选项 |
| **2354** | `.../vendor-items/{vendorItemId}/ce-insurance` | 保障服务 |
| **2351** | `.../vendor-items/{vendorItemId}/fashion-item` | 服饰单品块 |
| **2356** | `sdp/v2/widget/products/{productId}/add-to-cart` | 加购组件 |
| **10086** | `sdp/v1/modules/products/{productId}` | 模块级商品（旧版） |

⇒ 一个 PDP 页面在真机上会发 **1 + N** 个请求（主文档 + 异步子块），
   采集器不能只打 2333 —— 价格/库存/选项分散在 2334 / 2335 / 2338。

## PDP 请求参数（静态还原）

`ProductDetailLandingParam` 构造时默认带 3 个 query 参数：

```
sid           = DeviceUser.getSid()          ← cartSessionId（coupang-app 第 22 字段）
chromeVersion = DeviceInfoUtil.c(context)    ← WebView Chrome 版本
<implicitLogging> = ABValue.B                ← 埋点开关
```

其余 60 个可选参数由页面来源注入（`searchId` / `keyword` / `adId` / `banner_id` /
`categoryId` / `itemId` / `itemProductId` / `selectedAttribute` / `trAid` / `trCid` …），
全部来自 `f103285c` 映射，`s()` 过滤空值后由网络层拼成 query。

真实 productId 样本（首页抓包内取出）：
`35671790`、`9289101218`、`9107257945`
对应 vendorItemId：`3277789269`、`94445729019`、`93752024099`


---

## 端点准入实测（26 个，`evidence/endpoint_matrix.json`）

| 端点 | 结果 | 判定 |
|---|---|---|
| `pages/32/home/main?apiCall=true` | 200 / 137 KB | ✅ 放行 |
| `pages/32/home/main?curPage=2&nextPageKey=…` | 403 `rand` | ❌ 翻页被拦 |
| `10102` 首页类目 | 200 / 8.6 KB | ✅ |
| `v3/categories/all` | 200 / 167 KB | ✅ |
| `v3/categories/home?treeNavigateType=V2` | 403 `rand` | ❌ |
| `112234` 模板注册表 | 200 / 3 MB | ✅ |
| `v3/cart/itemCount/withSubscribeCart` | 200 | ✅ |
| `2333` PDP 主文档 | 403 `rand` | ❌ |
| `2334/2335/12386/2356` | 403 `rand` | ❌ |
| `2338/2351/2352/2353/2355` | 200（空/业务错） | ⚠️ 需会话上下文 |
| `pages/43/search-home` | 403 `rand` | ❌ |
| `v3/products?keyword=` | 403 `rand` | ❌ |
| `12994 / 12839 / v3/hot-keywords` | 403 `rand` | ❌ |
| `v3/products/components/{categoryId}` | 200（`totalCount=0`） | ⚠️ 需 params/type |
| `49 / 10103 rlp/landing` | 403 `rand` | ❌ |
| `54 / 10100 rdp/landing` | 200（空） | ⚠️ 需参数 |
| `901 / 598 / 26` | 200（业务错） | ⚠️ 需参数 |
| `12384` viewer/search（直播搜索） | 200（`RET9999`） | ⚠️ 需参数 |

**规律**：首屏免费，**翻页 / 详情 / 搜索**全拦。反采集设在网关的端点+分页策略上。

## v3 平铺接口面（67 条，非 modular）

App 很多功能走 `/v3/...` 而不是 `/modular/v1/endpoints/...`：

```
/v3/categories/all · /v3/categories/home · /v3/categories/themeCategories · /v3/links/categories/{id}
/v3/products · /v3/products/{id} · /v3/products/components/{categoryId}
/v3/deal/{coupangSrl} · /v3/coupons/deal/{coupangSrl} · /v3/deal/content/
/v3/search-filter · /v3/filters/types[/SEARCH] · /v3/hot-keywords · /v3/auto-completes/
/v3/review/{home,list,ddp-slot-list,video,bestReview} · /v3/review-search/smart-filters
/v3/cart/{itemCount,quantity,products/{id}/add} · /v3/restock/notifications
/v3/intro · /v3/ablist · /v3/abtest/tracking · /v3/auth/*.pang
```

类目树的 `requestUri` 字段直接给出 PLP 入口：
`/v3/products/components/{categoryId}[/types/EXTERN/CATEGORY_HOME?contentTypes=…]`
