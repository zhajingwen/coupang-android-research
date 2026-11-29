# 阶段二十五：strong_pif 真 App 实测——L1–L4 全打通 + PDP-RECHECK「令牌签不出」前提被镜像更替所限定 + L6a 剩余缺口精定位

> 时间：2026-11-28（UTC+8，接 STAGE24 当日稍晚）
> 环境：**换用 `strong` AVD**（system-image = `android-34/google_apis_playstore`，**真 Phonesky**，GMS+Play 签名一致 `7C:E8:3C`）；Magisk v31.1(ramdisk) + Zygisk(zygisksu) + PIF Fork v19 + TEESimulator-RS v6.0.1-282 + Replay Integrity 托管栈；**有头模式**运行
> App：`com.coupang.mobile` 9.5.1
> 承接：STAGE24（keybox 未吊销 + Ready for STRONG + 第二层暴露面）、PDP-RECHECK-20261127（在旧 `google_apis` 镜像上「令牌签不出」）
> 定位：本阶段（1）**限定并部分推翻** PDP-RECHECK 的「令牌本机根本签不出」——该结论是**旧 `google_apis` 桩 Phonesky 镜像**的现实，换到 `google_apis_playstore` 真 Phonesky 后 **Play Integrity API 实跑可签**；（2）在真 App 上**实测坐实 L1–L4 全部打通**；（3）把 L6a 的剩余缺口从「签不出」**精确化**为「账号=0 / 令牌新鲜度 / 型号泄露 / 服务端 DroidGuard 封顶」四项可测缺口。**L6 为核心墙的总结论暂不改**：仍缺「原生 SDP(2333) 在本镜像的实测结果」与「云端实测 STRONG verdict」。

---

## 〇、一句话结论

**把测试机从旧 `google_apis`（桩 Phonesky，令牌签不出）换到 `strong_pif` = `google_apis_playstore`（真 Phonesky）后：Play Integrity API 能签令牌了（不再 -6），真 App 的 L1–L4（Akamai/韩国 IP/双签名/会话 sid）在 logcat 里实测全部打通、大量 `RET0000 성공`，L6b 的 TEESimulator 正实时为 Coupang 供证。PDP-RECHECK 那条「令牌根本签不出」只对旧镜像成立。随后实测闭环（§三）：**不需登录**的 `/v3/categories/home` 同样 **403**，首页瀑布流商品内容加载不出（空白占位）——证明服务端实测 verdict 并未到 STRONG（「Ready for STRONG」只是组件就绪）；且补缺口 #1（登录 Google 账号）时，**Google 自身登录反欺诈拒绝该账号在此环境登录**（强制手机验证）。**软件/模拟器路到此为止，与 L6 核心墙完全吻合。**

---

## 一、镜像更替：PDP-RECHECK 的「签不出」前提被限定

| 维度 | 旧 `coupangplay`(google_apis) | 现 `strong`(google_apis_playstore) |
|---|---|---|
| Play 商店 | LicenseChecker **桩**（非 Phonesky） | **真 Phonesky**，与 GMS 同签名族 `7C:E8:3C` |
| Play Integrity API | 无法签发令牌 / `-6 GmsCore not available` | **实跑成功**，`requestIntegrityToken finished`，无 -6 |
| 对 PDP-RECHECK 的影响 | 其「令牌签不出」成立 | 其前提**在本镜像不再成立** |

> 结论限定：PDP-RECHECK-20261127 关于「Phonesky 桩 → 令牌签不出」的判断**仅适用于旧 google_apis 镜像**。本镜像令牌可签，墙是否过取决于「签出来够不够 STRONG」而非「能不能签」。

---

## 二、真 App L1–L4 实测全打通（logcat 实证，非代理/离线还原）

一次 Coupang 活动期间抓到的真实请求头（`com.coupang.mobile` 自带 CPNET/CPWIRE/CPDUMP 探针）：

| 层 | 实测证据 | 判定 |
|---|---|---|
| L2 地理/IP | 设备代理 `10.0.2.2:7899` → 出口 `118.235.26.200`（**KR·Jeonju·Korea Telecom AS4766**）；头 `X-COUPANG-TARGET-MARKET: KR` / `X-COUPANG-ORIGIN-REGION: KR` / `X-COUPANG-ACCEPT-LANGUAGE: ko-KR` | ✅ 过 |
| L3 双签名 | `X-Signature: aef8d6f397e63c811ac9d861d8815a926a57763527c5536f1063173bd89fa965` + `x-cp-s:`（base64 ECDH，含 c7 裸 P-256 公钥、s1/s2/s3 签名段）——**真 App 自签** | ✅ 过 |
| L4 会话 sid | `{"sid":"e51924837ebd4812b50cfaae9dfab77a909c4ada","cartItemCount":"0","rCode":"RET0000"}`，intro/cart/abtest 多条 `RET0000 성공` | ✅ 过 |
| L6b 硬件 Key Attestation | `TEESimulator: Using EC keybox keybox.xml; attestation cert serials: 7b1b1e61d2986e42c7e0247eaf6eb5a3, 5b327dc93f8b…, 924250191903…, 84a9d0297b0e…`；`com.coupang.mobile` **在 target.txt** | ✅ 实时供证 |

`target.txt` 实测内容：
```
com.google.android.gms!   com.google.android.gsf!   com.android.vending!
com.coupang.mobile        dev.nercone.replayintegrity   com.topjohnwu.magisk
com.henrikherzig.playintegritychecker   io.github.vvb2060.keyattestation
```

> 与旧研究对比：L1–L5 的软件可破层，旧流程靠「韩国代理 + 离线破解签名 + 刷新 sid」还原；现在是**真 App 在真 playstore 镜像里自己跑**，上述头/签名/sid 全由 App 原生产出并被服务端 `RET0000` 接受。

---

## 三、实测闭环：内容层被设备完整性门 403（含不需登录的路由）

本会话用真 App 实际点击，坐实了「内容层整体被 403」，且用一条**不需登录**的路由把「这是设备完整性门、不是登录」钉死：

| 路由 | 需登录? | 实测结果（`Volley: Unexpected response code`） |
|---|---|---|
| `/v3/categories/home?treeNavigateType=V2`（类目菜单） | **否** | **403**（重试两次均 403）← 关键：无登录需求仍 403 = 设备完整性门 |
| `/v3/products?filter=KEYWORD:nike…@SEARCH`（搜索） | 是（Coupang 搜索需登录） | 403（搁置——可能是登录门，非代表性） |
| 首页瀑布流商品内容 | 否 | 加载不出，整屏 `coupang` 空白占位（内容模块被挡） |

- UI 层把 403 包装成「일시적으로 사용자가 증가하여 서비스 접속이 원활하지 않습니다（服务暂时拥挤）」话术。
- **PDP(2333) 与类目/瀑布流同属一道门**：外部 `am start VIEW .../vp/products/{id}` 一律弹回桌面/落 /home（Coupang 安全设计不接外部深链进 PDP），而 App 内又因内容层 403、瀑布流空置而无法点进商品——∴ 内容层被同一道门封死，PDP 自然进不去。**不是因为要登录，是因为设备没过完整性。**
- **对「Ready for STRONG」的硬核证伪**：组件层已 Ready-for-STRONG，但不需登录的 `/v3/categories/home` 仍 403 ⇒ **服务端实测 verdict 并未到 STRONG**。坐实「组件就绪 ≠ 云端实测 verdict」，并直接命中 §四 缺口 #5（DroidGuard 服务端封顶）。

### 账号杠杆（缺口 #1）当场证伪
补「登录 Google 账号」时，`MinuteMaidActivity` 登录流程被 **Google 自身反欺诈拦截**：
> "We couldn't verify your info. There is something unusual about your activity."（账号 `lubowitzwm991997@gmail.com`）
TRY ANOTHER WAY 只给**手机号短信验证**一条路。即 **Google 自己也判定此环境不可信、不放行登录**。
- 含义：Coupang 的 L6 墙与 Google 登录墙**同源**——都是「这不是受信任的出厂真机」这一底层信号。账号这条软件杠杆在本模拟器上**走死**（除非换一个真机登录过、受信任的老号，用户本次不换）。

---

## 四、L6a 剩余缺口精定位（取代旧「签不出」）

令牌已可签，但「签出的 verdict 够不够 STRONG、Coupang 是否接受」取决于以下四项，按可能性排序：

1. 🔴 **Google 账号 = 0**（研究点名，仍未补）。Coupang 走 **Standard API**（`warmUpIntegrityToken`），零账号设备上该流程退化；真机必有账号。最可能的当前实际缺口。
2. 🟠 **「Ready for STRONG」≠ 实测 STRONG verdict**。Replay Integrity 证的是组件就绪（keybox 未吊销 + 指纹/模块齐全）；Coupang 真正收到的 verdict 级别未实测确认，若实为 DEVICE 则 2333 仍 403。
3. 🟠 **integrity token 新鲜度**。Standard API 缓存令牌；若在 STRONG 就绪前已 warmUp 过 DEVICE 级令牌，会沿用旧的——须清 GMS/Coupang integrity 缓存强制重签。
4. 🟡 **设备型号裸奔**。`User-Agent: …sdk_gphone64_arm64`、`coupang-app` 头含 `sdk_gphone64_arm64`——与 STRONG 自相矛盾，服务端 L6/L7 交叉核对即红旗。`resetprop` 把 build 属性对齐 PIF 的 Pixel 可消除（见 STAGE24 §2.3）。
5. ⚫ **DroidGuard 服务端自身的模拟器探测**（研究核心论点）。即便前四项补齐，Google 服务端仍可能据 goldfish/ranchu 等环境把 verdict 封顶在 DEVICE。**区别在于：现在这是可测的（能签令牌去验），不像旧镜像直接签不出。**

---

## 五、附带操作与下一步

- **磁盘**：删除废弃的 `coupangplay.avd`（12GB，旧 google_apis，过不了墙已弃用）腾空间，以便 `strong` AVD 有头模式启动（启动前曾因主机仅剩 1GB 触发 `hasSufficientDiskSpace` FATAL）。
- **备份**：当前 keybox 与 tricky_store 已备份至设备 `/data/local/tmp/ts_backup`（可恢复）；Replay Integrity 已托管栈并每 6h 自动刷新。
- **下一步（定位账号缺失 vs 服务端封顶）**：
  1. 登录一个 Google 账号（补缺口 1，需凭据，由机主执行）；
  2. `resetprop` 系统级对齐 build 属性为 Pixel（消缺口 4）；
  3. 清 Coupang + GMS DroidGuard 的 integrity 缓存（强制缺口 3 重签）；
  4. App 内真实导航到原生 PDP，抓 **2333 的 RET 码**一锤定音。
  - 若补齐后 2333 仍 `403 RET9999` → 坐实缺口 5（服务端封顶），即纯软件极限，转真机方案；若转 `RET0000` → L6 墙在本镜像被跨过。

---

## 六、交叉引用与对既有文档的影响

- 已同步增补至 `FINAL-STATUS.md` 与 `SECURITY-MODEL-20261127.md`（STAGE25 行）。
- **不改动** L6 为核心墙的总结论——仅把 L6a 从「令牌签不出」精确化为上述四缺口，并记录 L1–L4 在真 App/真镜像上已实测打通。
- PDP-RECHECK-20261127 的结论**按镜像限定**：其「签不出」仅对旧 `google_apis` 成立；本镜像可签，2333 实测待补。
