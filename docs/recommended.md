---
title: 自费实测海外基建清单（AI 落地服务器与多端工具）
description: 长期自费使用的海外 AI 落地云主机（美西双 ISP、AWS Lightsail 东京）、多端 Mihomo 客户端与网络检测工具实测清单，含优缺点与避坑提示。
---

# 自费实测海外基建清单

这个页面汇总了我日常重度使用 **ChatGPT / Claude / Codex / Cursor / Antigravity** 过程中，**真正自费购买并长期主力运行**的海外云主机、多端客户端与检测工具。

> [!TIP]
> **选品原则**：这里**不收录任何我没花钱买过的「云评测」机器**，也不推跑路风险高的低价小厂。每台机器都会如实写明缺点与计费暗坑，帮你少交学费。

---

## 一、AI 专属纯净落地主机推荐

### 1. ZgoCloud 洛杉矶双 ISP（主力首选 · AI 防降智）

<div class="aff-card">
  <div class="rec-header">
    <h4>🇺🇸 ZgoCloud — Los Angeles ISP VPS (Starter)</h4>
    <span class="rec-badge">主力在用</span>
  </div>
  <ul>
    <li><strong>核心卖点</strong>：AMD EPYC 7452 + NVMe + <strong>美区双 ISP 原生 IPv4</strong> + 联通 AS9929 / 移动 CMIN2 优化回程</li>
    <li><strong>实测表现</strong>：浙江移动 CMIN2 回程 <code>176 ms / 0% 丢包</code>（手机直连流畅 YouTube 4K）；前置专线链式落地 ChatGPT 端到端 <code>547–650 ms</code>，IP 极其纯净</li>
    <li><strong>参考价格</strong>：季付试水 <code>$20/季</code>（~¥48/月）；特惠年付 <code>$58/年</code>（~¥35/月，常规年付 <code>$72/年</code>）</li>
    <li><strong>实话实说（缺点与避坑）</strong>：
      1）500 GB/月流量为<strong>双向计费</strong>（实际可用代理流量约 250 GB/月），强烈建议配合本站<a href="/posts/ai-hybrid-routing-architecture">三层分流架构</a>仅用于 AI 流量；<br/>
      2）促销/ISP 机型通常<strong>不支持退款</strong>，且经常缺货——建议先季付试水，稳了再发工单转年付（不丢 IP 和数据）；<br/>
      3）电信普通 163 晚高峰直连有丢包（实测 ~15%），电信宽带建议搭配低丢包前置链式落地。
    </li>
  </ul>
  <div class="cta-actions">
    <a class="cta-btn" href="https://clients.zgovps.com/?affid=2309" target="_blank" rel="noopener noreferrer">查看 ZgoCloud 洛杉矶双 ISP 套餐 →</a>
    <a class="cta-btn-secondary" href="/posts/vps-server-setup-guide">买完后 5 分钟一键部署脚本</a>
    <a class="cta-btn-secondary" href="/posts/us-dual-isp-vs-aws-tokyo">查看完整实测报告</a>
  </div>
  <p class="aff-note">💡 含推广返佣链接（Affiliate），不增加你的购买费用，感谢支持本站持续自费测评。</p>
</div>

---

### 2. AWS Lightsail 东京（大厂亚太备用 / 新人 3 个月免费试用）

<div class="aff-card">
  <div class="rec-header">
    <h4>🇯🇵 AWS Lightsail — 东京区域 (ap-northeast-1)</h4>
    <span class="rec-badge rec-badge-alt">备用在用</span>
  </div>
  <ul>
    <li><strong>核心卖点</strong>：亚马逊云一线大厂 SLA、TB 级宽裕流量包、新账号享 <strong>前 3 个月免费试用</strong></li>
    <li><strong>实测表现</strong>：亚太链路极短（链式落地核心延迟仅 <code>95 ms</code>）；适合做亚太低延迟备用机、自建学习与测试环境</li>
    <li><strong>参考价格</strong>：前 3 个月 <code>$0</code>；之后 <code>$5–$7/月</code>（~¥36–50/月）</li>
    <li><strong>实话实说（缺点与避坑）</strong>：
      1）属于标准数据中心 IP 且走普通国际公网（晚高峰直连易堵），不适合单挑高风控 AI 账号；<br/>
      2）默认双栈 IPv6 出站易引发 Google 抖动，务必按本站教程强制 <code>UseIPv4v6</code> 优先 IPv4；<br/>
      3）<strong>重大计费坑</strong>：删除实例不会自动删除绑定的静态 IP，闲置静态 IP 会继续扣费，删机后务必顺手清理静态 IP！
    </li>
  </ul>
  <div class="cta-actions">
    <a class="cta-btn" href="https://aws.amazon.com/lightsail/" target="_blank" rel="noopener noreferrer">前往 AWS Lightsail 官网 →</a>
    <a class="cta-btn-secondary" href="/posts/us-dual-isp-vs-aws-tokyo">查看与美西双 ISP 横评</a>
  </div>
</div>

---

### 3. 更多路线备选（按场景对号入座）

| 你的核心诉求 | 推荐方案 | 说明 |
|---|---|---|
| **专攻 Claude / ChatGPT / Codex 不降智** | 美西双 ISP 落地 + 三层链式分流 | 预算约 ¥35/月起，IP 纯净度拉满，[查看架构](/posts/ai-hybrid-routing-architecture) |
| **移动 / 联通手机直连看 4K + 用 AI** | 9929 / CMIN2 美西双 ISP（如 ZgoCloud） | 实测浙江移动 CMIN2 `0%` 丢包，[下载手机模板](/templates/) |
| **电信家宽直连不想折腾链式** | 三网 CN2 GIA / 9929 / CMIN2 优化机 | 如美西 GIA 优化线路（待后续自费实测补齐数据） |
| **零成本体验建站与博客托管** | GitHub Pages + VitePress | 本站同款方案，托管费用 **$0** |

---

## 二、全端免费客户端清单（均基于 Mihomo / Xray 生态）

| 平台 | 推荐客户端 | 配套脱敏模板 |
|---|---|---|
| **Windows / macOS** | Clash Verge Rev / Mihomo Party / FlClash | [三层融合链式版](/templates/) / [单机双协议版](/templates/) |
| **iPhone / iPad (iOS)** | Clash Mi / Stash | [iOS 50MB 轻量防杀后台模板](/templates/) |
| **鸿蒙 (HarmonyOS 4.x / 5+)** | ClashBox (HarmonyOS 5+) / FlClash (4.x) | [鸿蒙防网络感叹号省电模板](/templates/) |

---

## 三、如何自助验收你买到的新服务器？

拿到新 VPS 后，建议按下面 4 步做体检（不要只看单线程测速）：
1. **检查 IP 纯净度与属性**：用 `ipinfo.io` / `ping0.cc` / `scamalytics` 确认 ASN 类型是否为 ISP/住宅属性；
2. **测晚高峰（20:00–23:00）三网回程路由**：用 `mtr` 或回程测试脚本核对是否真走 9929 / CMIN2 / CN2 GIA；
3. **跑 8 并发连接测试**：不要被单线程 `curl` 骗了！用 8 并发访问目标站点验证是否存在协议嵌套死锁（详见 [三层架构实测](/posts/ai-hybrid-routing-architecture)）；
4. **核对流量计费方向**：下载 100MB 测试文件看后台面板扣减 100MB（单向）还是 200MB（双向），提前规划好分流规则。

---

> [!NOTE]
> **透明度说明**：本站维护所有开源脱敏模板与排障文章均免费公开。如果你觉得这些实测数据和避坑经验帮你省下了试错时间或服务器费用，欢迎通过上方链接购买主机支持本站，感谢！
