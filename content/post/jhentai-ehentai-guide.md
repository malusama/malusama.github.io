{
  "title": "我改了 JHenTai 的侧栏，顺便聊聊 E 站的货币、市场和捐赠",
  "date": "2026-12-01T00:15:25+08:00",
  "url": "/post/jhentai-ehentai-guide/",
  "draft": false,
  "tags": ["JHenTai", "E-Hentai", "Hath"],
  "categories": ["项目"]
}

我 fork 了 JHenTai，给手机侧栏加了张额度卡。打开侧栏就能看剩余的图片点数和免费归档额度，GP、Credits 和 Hath 的余额也放在下面。

JHenTai 是 jiangtian616 用 Flutter 写的第三方 E 站客户端，有手机、平板和桌面布局。平时可以拿它搜画廊、收藏、在线翻页，也能把归档下到本地看。我改的侧栏在 `feature/sidebar-download-quota` 分支，想试这张卡可以自己编译。上游有 Android、iOS 和桌面端发行包，iOS 的 IPA 需要自行签名。[我的 fork 和侧栏源码](https://github.com/malusama/JHenTai/tree/feature/sidebar-download-quota) · [上游发行页](https://github.com/jiangtian616/JHenTai/releases)

## 我在侧栏加了什么

- **图片点数**显示剩余量和上限。在线翻页、逐张下图都会扣，逐张下原图扣得更快。碰到 509 可以先看这一项。
- **捐赠归档**显示每周上限和估计剩余量。E 站每笔用掉的额度过七天才腾出来。我用本机最近七天的归档记录估算，在网页或另一台设备下的可能没算进去，具体看 E 站归档窗口。
- **GP、Credits 和 Hath** 显示账户余额。某个归档要扣多少，点进归档窗口就能看到。

{{< screenshot src="/img/jhentai/sidebar-account-quota.png" alt="JHenTai 手机侧栏的图片点数、捐赠归档估算和三种站内货币余额" width="556" height="676" displayWidth="390" >}}
手机侧栏里的额度卡。图中的数字是示例数据。
{{< /screenshot >}}

详情页的「下载」会一张张下图，可以边下边看，也会扣图片点数。「归档」是下 E 站打包好的 ZIP，走的是免费归档额度、GP 或 Credits，用不上图片点数。等 ZIP 下完解压，就能在 App 里离线看。[JHenTai 常见问题](https://github.com/jiangtian616/JHenTai/wiki/%E5%B8%B8%E8%A7%81%E9%97%AE%E9%A2%98) · [EHWiki 的归档规则](https://ehwiki.org/wiki/Archive)

## GP、Credits、Hath 分别花在哪

| 余额 | 常见用途 |
| --- | --- |
| **GP** | 下画廊归档、重置图片额度。上传画廊等站内贡献可以赚 GP，也可以用 Credits 买。 |
| **Credits（C）** | HentaiVerse 里买装备、训练角色，也是在交易所买 GP 和 Hath 的结算货币。归档时 GP 不够，站点可以按 GP 市场过去 24 小时的高价用 Credits 折算。 |
| **Hath** | 用来解锁 Hath Perks，例如提高图片额度或开启原图浏览。可以用 Credits 买，也能通过 Hentai@Home 等方式获得。 |

[GP](https://ehwiki.org/wiki/Gallery_Points) · [Credits](https://ehwiki.org/wiki/Credits) · [Hath](https://ehwiki.org/wiki/Hath) · [Hath Perks 列表](https://ehwiki.org/wiki/Hath_Perks)

**GP Exchange** 和 **Hath Exchange** 都在 My Home 里，用 Credits 挂单。GP 按千报价，200 C/kGP 就是 200 Credits 买 1,000 GP。Hath 按个报价。两个市场都是卖家付 1%，直接从成交收到的 Credits 里扣。偶尔下个归档，直接看归档窗口的 Credits 报价就行。下得多的话，可以对一下 GP 卖盘，看看先换 GP 能省多少。[官方 GP 盘口](https://e-hentai.org/exchange.php?t=gp) · [官方 Hath 盘口](https://e-hentai.org/exchange.php?t=hath) · [GP 交易规则](https://ehwiki.org/wiki/Gallery_Point_Exchange) · [Hath 交易规则](https://ehwiki.org/wiki/Hath_Exchange)

## 现在 1 Hath 多少，怎么买

我在 **2026 年 12 月 1 日 00:14（UTC+8）** 查了 E 站官方盘口。最低卖价是 **2,344 Credits / Hath**，这档有 **655 Hath**，下一档是 **2,350 Credits / Hath**。最高买价是 **2,335 Credits / Hath**，过去 24 小时成交均价是 **2,338 Credits / Hath**。按这次卖盘，买 **100 Hath 要 234,400 Credits**，买 **500 Hath 要 1,172,000 Credits**。买前再看一眼报价和每档的数量。[E 站 Hath Exchange](https://e-hentai.org/exchange.php?t=hath)

手里有 Credits 的话，登录 E 站，进 **My Home → Hath Exchange → Buy Hath**。在 **Count** 填数量，在 **Bid Price per Hath** 填每个 Hath 愿意付的最高价，再点 **Buy Hath!**。例如想按这次的卖价买 100 个，就填 `100` 和 `2344`。订单会从符合限价的最低卖单开始成交。想等便宜一点，可以把价格填低，挂买单等卖家。提交后通过导航重新打开交易所，直接刷新提交结果页可能重复提交。[Hath Exchange 操作规则](https://ehwiki.org/wiki/Hath_Exchange)

没有 Credits，可以在 HentaiVerse 里赚，也可以把已有的 GP 在 GP Exchange 换成 Credits。捐赠 E 站同样会给 Credits，按每美元 10,000 Credits 算，**捐赠 20 美元所得的 200,000 Credits 按这次卖价约能买 85 Hath**。这只是用捐赠所得 Credits 做的估算，实际花费还取决于充值和钱包手续费。[Credits 获取方式](https://ehwiki.org/wiki/Credits) · [捐赠奖励](https://ehwiki.org/wiki/Donation#One-Time)

## 捐赠之后，多了哪些功能

星级按累计金额算。之前捐了 20 美元，再捐 30 美元就到银星。每捐 1 美元会拿到 10,000 Credits。星级权益会一直保留，每日奖励要触发 Dawn of a New Day 才能领。[EHWiki 捐赠权益表](https://ehwiki.org/wiki/Donation#Rewards)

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

图片额度要一级一级买。比如 Lots of Pages 标价 500 Hath，从零买还要加 200 Hath 的 More Pages。表里的 Credits 按上面两档卖盘算。[官方 Hath Perks](https://e-hentai.org/hathperks.php) · [EHWiki 前置条件](https://ehwiki.org/wiki/Hath_Perks)

| 想要的功能 | 用 Hath 从零解锁 | 按卖价换算 | 哪个星级附带 |
| --- | ---: | ---: | --- |
| 10,000 图片点数（More Pages） | 200 Hath | 468,800 C | 铜星 $20 |
| 25,000 图片点数（Lots of Pages） | 200 + 500 = 700 Hath | 1,641,070 C | 银星 $50 |
| 50,000 图片点数（Too Many Pages） | 200 + 500 + 1,000 = 1,700 Hath | 3,991,070 C | 金星 $100 |
| 网页原图浏览（Source Nexus） | 1,000 Hath | 2,346,070 C | 银星 $50 |
| 网页多页阅读（Multi-Page Viewer） | 300 Hath | 703,200 C | 金星 $100 |

去广告和基础缩略图扩容各要 200 Hath，加上 More Pages 一共 600 Hath，铜星一次就给齐。[官方 Hath Perks](https://e-hentai.org/hathperks.php)

- **偶尔下归档，先用手里的 GP。** 图片点数还按 IP 算的话，My Home 可以花 20,000 GP 临时开一天账户额度。[图片额度规则](https://ehwiki.org/wiki/My_Home#Overview)
- **经常碰到 509，我会先捐 $20 拿铜星。** 图片点数绑到自己的账号，捐赠还给 200,000 Credits。手里已经有 200 Hath，也可以直接开 More Pages。
- **想看原图，或者每周 5 GB 用不够，再捐到 $50。** 已经是铜星就补 $30。如果只想把图片点数提到 25,000，铜星可以花 500 Hath 买 Lots of Pages。
- **25,000 图片点数或 10 GB 归档经常用完，再看 $100 金星。** 只为了网页多页阅读，花 300 Hath 就能开 MPV。JHenTai 自带连续滚动。

已经用 Hath 买过的 Perk，之后升星拿到同一项权益，E 站会退回当时花掉的 Hath。升档之前可以先去 **My Home → Hath Perks** 看已经解锁了哪些。[捐赠档位和 Hath 退还规则](https://ehwiki.org/wiki/Donation#Stars)

## 我另外做的 Hath Market

我也做了个网页叫 **Hath Market**，上面有 E 站的 Hath 参考盘口和采集时间。「E 站充值试算」可以填捐赠预算和钱包手续费，估一下拿到的 Credits 能换多少 Hath 或 GP。[Hath Market](https://hath.malu.moe/)

站上另有 Hath / BTC 撮合和演示。这次查价时，本站正式区没有可接的 Hath 卖单。EHWiki 对用站内资产换 BTC 的要求是 BTC 直接进入 E 站 Donation 钱包。目前 Hath 挂单的流程会先由平台收取买家按订单支付的款项，再向卖家的 Donation 地址支付 BTC，站方是否认可这套中转流程仍待确认。想看看它怎么走，可以用首页的「演示」。[EHWiki 的 BTC 交易规则](https://ehwiki.org/wiki/Donation#Trading_for_Bitcoins)
