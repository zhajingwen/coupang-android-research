# 仪器完整性协议（Instrument Integrity Protocol）

> 立规原因：阶段二十之前，整个项目用一个**自己没察觉已经损坏的被测物**去归因服务端风控，
> 于是一条客户端构建缺陷被写成了"硬件密钥证明信任分级"。
> 这份协议的作用只有一个：**在做出任何归因之前，机械地证明"我的仪器是好的"**。

---

## 规则 0：先证明仪器，再测量对象

任何一次"App 行为"实验之前，必须先通过 `tools/canary.sh`：

1. 产物与官方**逐字节资源对拍**通过（`tools/res_parity.py` → PASS）
2. 冷启动无 `FATAL EXCEPTION` / `InflateException`
3. 首屏能渲染（文本节点数 > 阈值，不是空白/错误页）
4. 进入一个**已知应当 200** 的页面并能显示（本项目用 home + brand-shop）
5. 进入详情页时 top activity 是目标 Activity，**不是** `ErrorLandingActivity`

任一条不过 = 仪器坏了，**禁止**继续做归因。基线不过的时候，测出来的所有数字都无意义。

> 反面教材：上一版包第一屏就崩，被当成"服务器在拦"，连续推理了 6 个阶段。

## 规则 1：工具作用域必须匹配目标产物结构

- 被测物是 **AAB 拆出来的多包结构**（base + config split），运行时由 framework 合并成一张资源表；
- `apktool` / `apk-mitm` 这类工具是**按单包工作**的，不合并 split → 跨包引用必然悬空；
- 因此：**不要对分包应用做破坏性的资源全量重编译**。

正确做法（按侵入性从低到高）：

| 目的 | 做法 |
|---|---|
| 运行期插桩（本项目） | **只换 DEX**，资源/arsc/assets/lib 逐字节保留官方（`tools/repack_apk.py`） |
| 静态分析（jadx 读代码） | 可用 APKEditor 等**合并后再解**，但产物只用于读，**绝不拿去跑运行期实验** |
| 确实要改资源 | 改哪一条就只重编译那一条，并立刻做全量对拍确认其余 8170 条未变 |

合并只解决"静态可读性"，不解决"运行期保真"；把合并产物当运行期被测物，
等于又换了一个和真机不同的环境（`isSplitRequired`、per-split 资源、签名组合全变了）。

## 规则 2：一次只动一个变量

设备、网络出口、产物内容、平台声明、时钟、登录态——**同一轮实验里只允许一个与前一轮不同**。
其余全部固定并写进本次实验的记录。

上一轮同时动过：重打包 + 重签名 + 改 network config + 换设备（解锁小米 vs 零售 iPhone）+
改平台声明 + 改时钟 + 换出口，然后和一台零改动的 iPhone 比结论。变量多于 2 个的对照，
能"论证"出任何想要的答案。

## 规则 3：只用真实报文，禁止自建报文冒充 App

- 允许：`CPWIRE`（拦截器记录的 App 真实请求）、`CPDUMP`（真实响应）、UI 真实导航。
- **禁止**：`tools/pdp_once.py` / `HttpProbe` 这类"自建 OkHttp 请求 + 硬编码头"的结果
  被表述成"App 自己也是 403"。
  （`smali_classes26/.../HttpTask.smali` 里写死了一份 MI 8 的 `coupang-app` 快照，
   它测的是"我用 App 的 socket 发我自己拼的请求"，不是"App 发它自己的请求"。）

自建报文只可用于**路由存在性 / 准入位**探测，且结论必须标注方法。

## 规则 4：客户端失败与服务端失败必须分开记账

| 现象 | 归属 | 判据 |
|---|---|---|
| 白屏 / 闪退 / 掉 `ErrorLandingActivity` | 客户端 | logcat 有 `FATAL EXCEPTION` / `InflateException` / `Resources$NotFound` |
| 有 HTTP 状态码 + 结构化 body（`RET9999` 等） | 服务端 | `CPDUMP` 里有 `rCode` |

两者都表现为"打不开详情页"，但一个是**我的包坏了**，一个是**服务器不给我**。
混在一本账上，就会写出"设备信任分级导致 PDP 403"这种把构建缺陷并入风控叙事的结论。

## 规则 5：重打包的隐式契约要机器校验，不靠眼睛

`apktool` 的 `@null` 只是其中一把刀。已知的静默契约还有：

- `resources.arsc` 必须 **STORED**（Android 11+ 硬要求，压缩了就装不上）
- `lib/*.so` 必须 **STORED + 页对齐**（`extractNativeLibs=false` 时直接加载失败）
- `META-INF/services/**` 必须保留（丢了 → Kotlin 协程 Main dispatcher 缺失 → 启动即崩）
- `META-INF/*.kotlin_module`、`*.version` 必须保留
- 只能删 v1 签名文件（`MANIFEST.MF` / `*.SF` / `*.RSA` / `*.DSA` / `*.EC`）

以上全部由 `tools/repack_apk.py` 实现、`tools/res_parity.py` 校验。

---

## 附：本协议是怎么被写出来的

不是凭空立规，是三次真实翻车换来的：

1. `apktool b` 重编译 → 571 个 split-only 资源 ID 变 `@null` → 1511 处引用失效 → 特定卡片一出现就崩；
2. 我第一次修的时候丢了整个 `META-INF/` → `Module with the Main dispatcher is missing` → 启动即崩；
3. 上一轮拿 `HttpProbe` 自建报文当"App 自己的请求"，把方法学污染进了结论。

三条都符合同一个模式：**改动生效了、报错没出现、于是以为对了**。
唯一能挡住它的是规则 0 的机械自检，不是更小心。
