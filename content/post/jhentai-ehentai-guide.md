{
  "title": "我改了 JHenTai 的侧栏，顺便聊聊 E 站的货币、市场和捐赠",
  "date": "2026-12-01T00:15:25+08:00",
  "url": "/post/jhentai-ehentai-guide/",
  "draft": false,
  "tags": ["JHenTai", "E-Hentai", "Hath"],
  "categories": ["项目"]
}

打开 JHenTai 想下个归档，要知道的其实是几件事：今天还剩多少图片点数，这个归档能不能用捐赠额度，GP 够不够扣。E 站把这些数字放在不同页面，所以我 fork 了 JHenTai，把它们搬到手机侧栏，打开菜单就能一起看。

JHenTai 是 jiangtian616 用 Flutter 做的第三方 E-Hentai 客户端，有手机、平板和桌面布局，也支持搜索、收藏、在线阅读和离线归档。这篇主要介绍我改的版本。侧栏代码在 `feature/sidebar-download-quota` 分支，目前提供源码，可以从分支自行构建。平时只想用 JHenTai 的话，上游有 Android、iOS 和桌面端发行包，iOS 的 IPA 需要自行签名。[我的 fork 和侧栏源码](https://github.com/malusama/JHenTai/tree/feature/sidebar-download-quota) · [上游发行页](https://github.com/jiangtian616/JHenTai/releases)

## 我在侧栏加了什么

- **图片点数**显示剩余量和上限。在线翻页和逐张下载会消耗它，选择原图下载时消耗更快。遇到 509，可以先来看这里。
- **捐赠归档**显示每周上限和估计剩余量。E 站按最近 168 小时滚动计算，七天前用掉的额度会逐笔释放。我用本机的归档记录估算，网页或其他设备上的下载可能没算进去，最终以 E 站归档窗口为准。
- **GP、Credits 和 Hath** 是账户余额。归档窗口会显示这个压缩包要花多少钱，侧栏只负责把余额摆在一起。

{{< screenshot src="/img/jhentai/sidebar-account-quota.png" alt="JHenTai 手机侧栏的图片点数、捐赠归档估算和三种站内货币余额" width="556" height="676" displayWidth="390" >}}
手机侧栏里的额度卡。图中的数字是示例数据。
{{< /screenshot >}}

JHenTai 详情页有「下载」和「归档」两个入口。「下载」会逐张取图，可以边下边看。「归档」是让 E 站打包成 ZIP，符合条件时走免费归档额度，其他情况按站点报价扣 GP 或 Credits。用「归档」不会消耗在线翻页的图片点数，下载和解压完成后就能在 App 里离线看。[JHenTai 常见问题](https://github.com/jiangtian616/JHenTai/wiki/%E5%B8%B8%E8%A7%81%E9%97%AE%E9%A2%98) · [EHWiki 的归档规则](https://ehwiki.org/wiki/Archive)

## GP、Credits、Hath 分别花在哪

| 余额 | 常见用途 |
| --- | --- |
| **GP** | 下画廊归档、重置图片额度。上传画廊等站内贡献可以赚 GP，也可以用 Credits 买。 |
| **Credits（C）** | HentaiVerse 里买装备、训练角色，也是在交易所买 GP 和 Hath 的结算货币。归档时 GP 不够，站点可以按 GP 市场过去 24 小时的高价用 Credits 折算。 |
| **Hath** | 用来解锁 Hath Perks，例如提高图片额度或开启原图浏览。可以用 Credits 买，也能通过 Hentai@Home 等方式获得。 |

[GP](https://ehwiki.org/wiki/Gallery_Points) · [Credits](https://ehwiki.org/wiki/Credits) · [Hath](https://ehwiki.org/wiki/Hath) · [Hath Perks 列表](https://ehwiki.org/wiki/Hath_Perks)

E 站的 **GP Exchange** 和 **Hath Exchange** 都在 My Home 里，用 Credits 挂买单和卖单。GP 盘口按 **千 GP（kGP）** 报价，例如 200 C/kGP 表示 200 Credits 买 1,000 GP。Hath 则按单个报价。两边的 1% 成交手续费都从卖家收到的 Credits 里扣。只是偶尔下一两个归档，可以直接看归档窗口给的 Credits 报价。经常打包下载的话，可以先看看 GP 卖盘，比较手动兑换和自动折算的价格。[官方 GP 盘口](https://e-hentai.org/exchange.php?t=gp) · [官方 Hath 盘口](https://e-hentai.org/exchange.php?t=hath) · [GP 交易规则](https://ehwiki.org/wiki/Gallery_Point_Exchange) · [Hath 交易规则](https://ehwiki.org/wiki/Hath_Exchange)

## 现在 1 Hath 多少，怎么买

我在 **2026 年 12 月 1 日 00:14（UTC+8）** 查了 E 站官方盘口。最低卖价是 **2,344 Credits / Hath**，这档有 **655 Hath**，下一档是 **2,350 Credits / Hath**。最高买价是 **2,335 Credits / Hath**，过去 24 小时成交均价是 **2,338 Credits / Hath**。按这次卖盘，买 **100 Hath 要 234,400 Credits**，买 **500 Hath 要 1,172,000 Credits**。买前再看一眼报价和每档的数量。[E 站 Hath Exchange](https://e-hentai.org/exchange.php?t=hath)

手里有 Credits 的话，登录 E 站，进 **My Home → Hath Exchange → Buy Hath**。在 **Count** 填数量，在 **Bid Price per Hath** 填每个 Hath 愿意付的最高价，再点 **Buy Hath!**。例如想按这次的卖价买 100 个，就填 `100` 和 `2344`。订单会从符合限价的最低卖单开始成交。想等便宜一点，可以把价格填低，挂买单等卖家。提交后通过导航重新打开交易所，直接刷新提交结果页可能重复提交。[Hath Exchange 操作规则](https://ehwiki.org/wiki/Hath_Exchange)

没有 Credits，可以在 HentaiVerse 里赚，也可以把已有的 GP 在 GP Exchange 换成 Credits。捐赠 E 站同样会给 Credits，按每美元 10,000 Credits 算，**捐赠 20 美元所得的 200,000 Credits 按这次卖价约能买 85 Hath**。这只是用捐赠所得 Credits 做的估算，实际花费还取决于充值和钱包手续费。[Credits 获取方式](https://ehwiki.org/wiki/Credits) · [捐赠奖励](https://ehwiki.org/wiki/Donation#One-Time)

## 捐赠之后，多了哪些功能

E 站按**累计捐赠金额**给星级，先捐 20 美元，之后再捐 30 美元，就达到银星。每捐 1 美元会一次性给 10,000 Credits。星级权益会保留，每日奖励在触发 Dawn of a New Day 时发放。以下是几个和看图、归档关系比较大的档位。[EHWiki 捐赠权益表](https://ehwiki.org/wiki/Donation#Rewards)

| 星级 | 累计捐赠 | 免费归档 | 主要变化 |
| --- | ---: | ---: | --- |
| 铜星 | 20 美元 | 5 GB | 去广告，图片点数改按账户计算，基础上限提高到 10,000，缩略图可以多显示一些。 |
| 银星 | 50 美元 | 10 GB | 图片点数基础上限 25,000，获得 Source Nexus，可以在 E 站设置中开启原图浏览。 |
| 金星 | 100 美元 | 20 GB | 图片点数基础上限 50,000，解锁网页端 Multi-Page Viewer，还有更多 My Tags 分组和论坛权益。 |
| 三星、五星、七星 | 300、500、700 美元 | 40、60、80 GB | 继续增加免费归档额度、每日奖励和 HentaiVerse 加成。 |
| Catgirl | 1,000 美元起 | 100 GB | 增加论坛私信容量，开放专属版面，还可申请自定义论坛图标。 |

免费归档只适用于上传未满 365 天的画廊。老画廊即使还有余额，也要看归档窗口的 GP 或 Credits 报价。网页端原图浏览也有图片尺寸等条件。[归档费用](https://ehwiki.org/wiki/Archive#Costs) · [原图浏览设置](https://ehwiki.org/wiki/My_Home#My_Settings)

自己捐赠时，从站内 **My Home → Donations** 打开页面。BTC 和 BCH 对应不同的充值地址，到账后在页面填写要捐的美元金额，换算以页面显示为准。这个钱包只能入金，累计捐赠按实际在页面确认的金额计算。[E 站 Donation 页面](https://e-hentai.org/bitcoin.php) · [EHWiki 捐赠步骤](https://ehwiki.org/wiki/Donation#How-To)

## Hath Perks 怎么买最划算

先看自己想解决什么问题。下面用官方 Perks 页面标价，Credits 按上面两档卖盘的价格和数量估算。图片额度这条要逐级解锁，已经有前置 Perk 的话，只算还没买的部分。[官方 Hath Perks](https://e-hentai.org/hathperks.php) · [EHWiki 前置条件](https://ehwiki.org/wiki/Hath_Perks)

| 想要的功能 | 用 Hath 从零解锁 | 按卖价换算 | 哪个星级附带 |
| --- | ---: | ---: | --- |
| 10,000 图片点数（More Pages） | 200 Hath | 468,800 C | 铜星 $20 |
| 25,000 图片点数（Lots of Pages） | 200 + 500 = 700 Hath | 1,641,070 C | 银星 $50 |
| 50,000 图片点数（Too Many Pages） | 200 + 500 + 1,000 = 1,700 Hath | 3,991,070 C | 金星 $100 |
| 网页原图浏览（Source Nexus） | 1,000 Hath | 2,346,070 C | 银星 $50 |
| 网页多页阅读（Multi-Page Viewer） | 300 Hath | 703,200 C | 金星 $100 |

去广告和基础缩略图扩容各要 200 Hath，加上 More Pages 一共 600 Hath，铜星一次就给齐。[官方 Hath Perks](https://e-hentai.org/hathperks.php)

- **偶尔看看、偶尔下个归档，先花 $0。** 用现有 GP 按次付费。还按 IP 计算图片点数的话，可以在 My Home 用 20,000 GP 临时开 24 小时的账户图片额度。[图片额度规则](https://ehwiki.org/wiki/My_Home#Overview)
- **从零开始，只想缓解 509，$20 铜星通常最值。** 它把图片点数绑到账号，给 10,000 上限、5 GB 滚动归档额度、去广告和更多缩略图，还给 200,000 Credits。已经攒了 200 Hath、需求只有账户图片额度，可以直接买 More Pages。
- **常看原图，或经常用完 5 GB 归档，$50 银星比较合适。** 它带 Source Nexus、25,000 图片点数和 10 GB 免费归档。已经是铜星的话，再捐 $30 到这一档。手里已有铜星、只想加图片点数，也可以花 500 Hath 买 Lots of Pages。
- **经常用完 25,000 图片点数或 10 GB 归档，再考虑 $100 金星。** 这一档给 50,000 图片点数、20 GB 免费归档和网页 Multi-Page Viewer。只想在浏览器用 MPV、手里已有 Hath，单买花 300 Hath。平时用 JHenTai 的连续滚动阅读，可以继续用 App 自带的阅读布局。

已经用 Hath 买过的 Perk，之后升星拿到同一项权益，E 站会退回当时花掉的 Hath。升档之前可以先去 **My Home → Hath Perks** 看已经解锁了哪些。[捐赠档位和 Hath 退还规则](https://ehwiki.org/wiki/Donation#Stars)

## 我另外做的 Hath Market

我还做了一个独立网页 **Hath Market**，可以看 E 站的 Hath 参考盘口，也可以用「E 站充值试算」估一下捐赠所得的 Credits 按参考卖盘能换到多少 Hath 或 GP。试算时可以把钱包手续费算进去，盘口的采集时间也会显示在页面上。[Hath Market](https://hath.malu.moe/)

站上另有 Hath / BTC 撮合和演示。这次查价时，本站正式区没有可接的 Hath 卖单。EHWiki 对用站内资产换 BTC 的要求是 BTC 直接进入 E 站 Donation 钱包。目前 Hath 挂单的流程会先由平台收取买家按订单支付的款项，再向卖家的 Donation 地址支付 BTC，站方是否认可这套中转流程仍待确认。想看看它怎么走，可以用首页的「演示」。[EHWiki 的 BTC 交易规则](https://ehwiki.org/wiki/Donation#Trading_for_Bitcoins)
