---
title: 零基础小白 15 分钟保姆级通关：从买一台纯净 VPS 到电脑/手机稳用 AI
description: 面向纯新手的全流程实操手册：从购买美西双 ISP VPS 选系统、Windows PowerShell SSH 盲打密码登录、一行脚本部署服务端、替换单机 YAML 占位符，到 Clash Verge Rev / iOS / 鸿蒙导入与 10 秒验收。
---

# 零基础小白 15 分钟保姆级通关：从买一台纯净 VPS 到电脑/手机稳用 AI

如果你以前从来没碰过 Linux 服务器，只想要一套**稳定、不降智、不折腾**的专属 AI（ChatGPT / Claude / Cursor / Codex / Gemini）网络环境——**这篇就是专门为你写的保姆级通关指南**。

整套流程只需要 **1 台纯净海外 VPS + 15 分钟复制粘贴**，不需要买任何第三方订阅，跟着下面 **6 个步骤** 一步步做完就能直接用。

---

## 第 1 步：准备 1 台纯净海外 VPS（下单必看 2 个选项）

如果你还没买服务器，推荐先去 [自费实测海外基建清单](/recommended) 选一台（主力推荐 **美西双 ISP**，如 ZgoCloud 洛杉矶 Starter，先季付 `$20` 试水，稳了再工单转年付 `$58`；想免费练手也可以先薅 AWS Lightsail 东京 3 个月免费试用）。

下单开通时只注意 **2 件事**：
1. **操作系统镜像（OS Template）**：一律选择 **`Ubuntu 24.04 LTS Minimal`**（或 Ubuntu 22.04 LTS），不要选 CentOS / AlmaLinux；
2. **记下 2 个核心信息**：开通后去邮箱或商家后台面板找到你的 **公网 IPv4 地址** 和 **`root` 登录密码**（AWS Lightsail 则是下载 `.pem` 私钥文件，并按[服务端指南](/posts/vps-server-setup-guide)在控制台放行 4 条防火墙端口）。

---

## 第 2 步：用电脑 SSH 连上你的新 VPS（避开新手最大坑）

### Windows 电脑
1. 在桌面按下快捷键 **`Win + X`**，点击 **「终端」** 或 **「Windows PowerShell」**；
2. 输入下面命令（把 `1.2.3.4` 换成你刚买到的真实公网 IP），按回车：
   ```powershell
   ssh root@1.2.3.4
   ```
3. **第一次连接弹窗**：终端会问 `Are you sure you want to continue connecting (yes/no/[fingerprint])?` —— 完整输入 **`yes`** 然后按回车；
4. **⚠️ 最关键的避坑提醒（90% 新手会卡在这里）**：
   - 接着终端会提示 `root@1.2.3.4's password:`；
   - **此时在键盘敲密码，或者右键粘贴密码，屏幕上什么都不会显示（连星号 `****` 都没有）！**
   - 这不是键盘坏了，而是 Linux 的密码防偷窥机制。你只需**鼠标右键点一下粘贴密码（注意不要多粘空格），然后直接按回车**即可登录成功！

### macOS 电脑
按 `Command + 空格` 搜 **「终端（Terminal）」** 打开，输入 `ssh root@1.2.3.4` 回车，其余步骤完全相同。

> [!TIP]
> 如果你电脑本身开着代理，导致 SSH 连新机固定在 21 秒卡死断开，改用这条命令即可秒连：
> `ssh -o KexAlgorithms=curve25519-sha256 root@1.2.3.4`

看到终端最前面变成类似 `root@vps:~#` 的提示符，就说明你已经成功登进服务器了！

---

## 第 3 步：复制一行命令，2 分钟自动搭好服务端

把下面整行命令复制粘贴到刚刚登录的 VPS 终端里，按回车等待 1~2 分钟自动跑完：

```bash
curl -fsSL https://chm1021.github.io/scripts/setup-vps.sh -o setup-vps.sh && sudo bash setup-vps.sh
```

脚本全部调用官方 Xray 与 Hysteria 2 安装源，会自动帮你开好 BBR+FQ 加速、双协议故障转移和端口跳跃。

**跑完后，终端会直接打印出 6 行参数**（类似下面这样），请完整复制粘贴到你电脑的**记事本**里备用：

```text
YOUR_VPS_IP / YOUR_US_ISP_VPS_IP  = 203.0.113.10
YOUR_REALITY_UUID                 = xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
YOUR_REALITY_PUBLIC_KEY           = xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
YOUR_SHORT_ID                     = xxxxxxxxxxxxxxxx
YOUR_SS2022_BASE64_KEY            = xxxxxxxxxxxxxxxxxxxxxxxx
YOUR_HYSTERIA2_PASSWORD           = xxxxxxxxxxxxxxxxxxxxxxxx
```

*(如果以后不小心关了终端，重新连上 VPS 执行 `cat /root/vps-client-params.txt` 就能再次看到。)*

---

## 第 4 步：下载「单机版」脱敏模板，替换 5 个参数

> [!IMPORTANT]
> **新手必看**：如果你目前只买了 **1 台 VPS**，请直接下载下面对应的 **「单机版」模板**，不需要任何外部订阅！等以后需要叠加第二台机器或前置专线时，再去进阶使用「三层融合链式版」。

按你的设备点击一键下载对应的 `.yaml` 文件：
- 💻 **Windows / macOS 电脑**：<a href="/templates/desktop-single-vps.yaml" download>desktop-single-vps.yaml</a>
- 📱 **iPhone / iPad (iOS)**：<a href="/templates/ios-low-memory.yaml" download>ios-low-memory.yaml</a>
- 📱 **华为 / 鸿蒙手机**：<a href="/templates/harmonyos-stable.yaml" download>harmonyos-stable.yaml</a>

用记事本或 VS Code 打开刚下载的 `.yaml` 文件，按 **`Ctrl + H`**（macOS 为 `Command + Option + F`）依次做 **5 次「全部替换」**，然后保存文件：

| 文件里的占位符 | 替换成第 3 步脚本输出的值 |
|---|---|
| `YOUR_VPS_IP` | 你的服务器公网 IP（如 `203.0.113.10`） |
| `YOUR_REALITY_UUID` | `YOUR_REALITY_UUID` 的值 |
| `YOUR_REALITY_PUBLIC_KEY` | `YOUR_REALITY_PUBLIC_KEY` 的值 |
| `YOUR_SHORT_ID` | `YOUR_SHORT_ID` 的值 |
| `YOUR_HYSTERIA2_PASSWORD` | `YOUR_HYSTERIA2_PASSWORD` 的值 |

*(注：单机直连版用不到 `YOUR_SS2022_BASE64_KEY`，先留着，等你以后升级融合链式版时再用。)*

---

## 第 5 步：安装正版客户端并导入本地 YAML

### 1. Windows / macOS（推荐使用开源 Clash Verge Rev）
1. **下载正版安装包**：前往官方 GitHub Releases 页面下载对应系统的安装包（**切勿在百度搜索下载第三方魔改包**）：
   - 官方发布页：[github.com/clash-verge-rev/clash-verge-rev/releases](https://github.com/clash-verge-rev/clash-verge-rev/releases)
   - Windows 常规电脑选 `Clash.Verge_x.x.x_x64-setup.exe`；macOS M 系列芯片选 `aarch64.dmg`。
2. **导入本地 YAML（5 步搞定）**：
   - 打开 Clash Verge → 点左侧菜单 **「订阅（Profiles）」**；
   - 点击右上角 **「新建（New）」** → 类型（Type）下拉选 **`Local`（本地）**；
   - 名称随便填（比如 `我的美西双ISP`）→ 点下面 **选择文件**，选中你刚改好并保存的 `desktop-single-vps.yaml` → 点保存；
   - 在订阅列表里**单击你刚建好的配置卡片**（出现高亮边框代表已激活）；
   - 点左侧 **「设置（Settings）」** → 打开 **「系统代理（System Proxy）」** 开关即可！
   - *(如果你还要用 Codex CLI / 终端工具，顺手打开下方 **「虚拟网卡模式（TUN Mode）」** 开关，详见[排障实录](/posts/codex-websocket-and-muse-fix)。)*

### 2. iPhone / iPad（推荐使用 Clash Mi）
1. **下载正版 App**：在 iOS App Store 登录一个**非中国大陆区的 Apple ID**（如美区/港区），搜索下载 **`Clash Mi`**（或付费的 `Stash`）；
2. **把改好的配置传到手机**：在电脑上用微信「文件传输助手」或苹果 AirDrop 把改好的 `ios-low-memory.yaml` 发到 iPhone 上；
3. **导入并生效**：在 iPhone 上点开收到的 `.yaml` 文件 → 点右上角分享按钮 → 选择 **「拷贝到 Clash Mi / 用 Clash Mi 打开」** 导入并选中；
4. **⚠️ 关键一步**：导入选中后，在 Clash Mi 首页**先关一次再开一次 VPN 总开关**，让新规则彻底生效。

### 3. 华为 / 鸿蒙手机
- **HarmonyOS 4.x**：兼容安卓 APK，下载开源的 `FlClash` 或 `Clash Meta for Android` 安装，同样把改好的 `harmonyos-stable.yaml` 用文件传输发到手机导入；
- **HarmonyOS 5+ / NEXT**：侧载原生鸿蒙客户端 `ClashBox`（`.hap`）导入 `harmonyos-stable.yaml`，并在手机「设置 → 电池 → 应用启动管理」中允许其后台运行，避免锁屏断连。

---

## 第 6 步：10 秒验收（确认你已经彻底成功！）

全部开好后，花 10 秒核对这 **3 项**：

1. **确认模式为「规则（Rule）」**：打开客户端的「代理（Proxies）」页，确认顶部选的是 **`规则（Rule）`**（这样国内网站和 Steam 自动直连，只有海外和 AI 才走你的 VPS）；
2. **核对出口 IP 已切换**：打开浏览器访问 [ipinfo.io](https://ipinfo.io)，确认显示的 IP 正是你刚买到的 VPS 公网 IP；
   - *如果发现网页打不开或 IP 没变*：检查 Chrome / Edge 浏览器的「设置 → 隐私和安全性 → 安全」，把浏览器自带的 **「使用安全 DNS」关闭**！
3. **打开 AI 实战检验**：访问 [chatgpt.com](https://chatgpt.com) 或 [claude.ai](https://claude.ai)，丝滑打开、正常对话不弹离谱验证码，恭喜你——**你已经拥有了一套属于自己的纯净 AI 专属网络！**

---

## 下一步：遇到进阶需求怎么升级？

<div class="cta-box">
  <h4>🚀 单机跑通后，随时按需升级到满血完全体</h4>
  <p>当你遇到「公司内网限制直连境外 IP」「晚高峰电信拥堵」或者「想把 YouTube 4K 流量分流出去省自建流量」时，直接进阶阅读以下三篇实战笔记：</p>
  <div class="cta-actions">
    <a class="cta-btn" href="/posts/ai-hybrid-routing-architecture">进阶：三层链式防降智 + 省流量架构 →</a>
    <a class="cta-btn-secondary" href="/posts/codex-websocket-and-muse-fix">排障：Codex 重连与 AI 流量劈叉修复</a>
    <a class="cta-btn-secondary" href="/recommended">查看自费实测海外主机清单</a>
  </div>
</div>
