# 开源多端脱敏配置模板库

本站所有配置模板均已**彻底脱敏**（不含任何真实 IP、UUID、密码、密钥或第三方服务链接），基于 Mihomo（Clash Meta）内核编写，涵盖桌面端与移动端核心避坑细节。

> [!IMPORTANT]
> 本站仅提供开源客户端语法模板与网络分流架构参考，**不提供任何节点、订阅或代搭建服务**。下载模板后，请使用你自己的合法合规服务器参数替换所有 `YOUR_*` 占位符。

---

## 一、模板清单与一键下载

> [!TIP]
> **新手怎么选？** 如果你只买了 **1 台 VPS**，请优先下载带 **「新手推荐」** 标记的单机版模板，替换 5 个参数就能直接用（配合 [小白 15 分钟保姆级通关指南](/posts/beginner-quickstart)）；如果你有多条线路或需要前置中转，再选进阶融合链式版。

| 适用设备 | 推荐客户端 | 模板文件 | 核心优化亮点 |
|---|---|---|---|
| **Windows / macOS（单机直连版 · 新手推荐）** | Clash Verge Rev / Mihomo Party / FlClash | <a href="/templates/desktop-single-vps.yaml" download>desktop-single-vps.yaml</a> | **1 台 VPS 即可独立运行**、TCP REALITY + UDP Hysteria2 端口跳跃故障转移、国内 DoH 防污染、禁用 IPv6、`sniffer` 嗅探、Steam 直连 |
| **iPhone / iPad（新手推荐）** | Clash Mi / Stash | <a href="/templates/ios-low-memory.yaml" download>ios-low-memory.yaml</a> | 精简规则防触发 iOS 50MB VPN 内存杀后台、原生兼容 4G/5G NAT64、Apple 推送 / iCloud / App Store 全套直连 |
| **鸿蒙设备（HarmonyOS · 新手推荐）** | ClashBox / FlClash / Mihomo | <a href="/templates/harmonyos-stable.yaml" download>harmonyos-stable.yaml</a> | 华为连通性检测域名加入 `fake-ip-filter` 彻底消除感叹号、华为云空间/应用市场/推送直连、省电低频探活 |
| **Windows / macOS（融合链式版 · 进阶多线路）** | Clash Verge Rev / Mihomo Party / FlClash | <a href="/templates/desktop-hybrid-ai-chain.yaml" download>desktop-hybrid-ai-chain.yaml</a> | 适合「前置线路 + 独立纯净落地机」多线路玩家：三层极简开关、`dialer-proxy` 链式落地、`fallback` 锁死防 WebSocket 断连、仅拦海外 QUIC |

---

## 二、替换占位符指南（与 `setup-vps.sh` 输出 1:1 对齐）

> [!TIP]
> **还没部署服务端？** 直接看 [零基础 15 分钟保姆级通关指南](/posts/beginner-quickstart) 或在 Ubuntu VPS 上跑一遍 [一键初始化脚本](/posts/vps-server-setup-guide)，跑完会自动生成下方全部占位符的真实值，直接复制替换即可！

下载任意 `.yaml` 模板后，用记事本 / VS Code 全局搜索并替换以下占位符：

| 占位符 | 含义 | 来源 / 示例格式 |
|---|---|---|
| `YOUR_VPS_IP` / `YOUR_US_ISP_VPS_IP` | 你的海外服务器公网 IP | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_REALITY_UUID` | VLESS 协议 UUID | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_REALITY_PUBLIC_KEY` | REALITY 公钥（非私钥） | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_SHORT_ID` | REALITY Short ID | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_HYSTERIA2_PASSWORD` | Hysteria2 认证密码 | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_SS2022_BASE64_KEY` | （仅融合链式版）SS-2022 密钥 | 运行 `setup-vps.sh` 自动输出 |
| `YOUR_PRIMARY_PROVIDER_URL` | （仅融合链式版）外部前置线路配置地址 | 你自有的合规前置配置 URL |
| `YOUR_JP_VPS_IP` / `YOUR_SS2022_BASE64_KEY_2` | （仅融合链式版 · 可选）第二台备用落地机 | 若只有 1 台 VPS，删除该节点即可 |

---

## 三、如何验证配置语法无误？

在导入客户端前，建议先在本地用 Mihomo 内核测试配置文件语法：

```bash
# Windows（以 Clash Verge 内置内核为例）
verge-mihomo.exe -t -f desktop-hybrid-ai-chain.yaml

# macOS / Linux
mihomo -t -f desktop-hybrid-ai-chain.yaml
```

看到 `test is successful` 即可安全导入客户端。

---

## 四、配套阅读与实测主机选型

<div class="cta-box">
  <h4>🧭 模板配好了，还差一台稳定不降智的纯净落地机？</h4>
  <p>我把长期自费在用的美西双 ISP 落地机、AWS 东京备用机，以及真实踩过的双向计费/退款/静态 IP 暗坑都整理在了「自费实测清单」里。</p>
  <div class="cta-actions">
    <a class="cta-btn" href="/recommended">查看自费实测海外基建清单 →</a>
    <a class="cta-btn-secondary" href="/posts/ai-hybrid-routing-architecture">阅读三层链式分流原理</a>
    <a class="cta-btn-secondary" href="/posts/ios-harmonyos-optimization">阅读 iOS / 鸿蒙避坑指南</a>
  </div>
</div>
