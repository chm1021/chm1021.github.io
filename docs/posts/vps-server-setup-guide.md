---
title: 新买海外 Ubuntu VPS 5 分钟实战：BBR+FQ 调优 + 双协议高可用服务端一键部署
description: 手把手教你在全新 Ubuntu 22.04/24.04 VPS 上开启 BBR+FQ、部署官方 Xray (TCP 443 REALITY + TCP 80 SS-2022 链式落地) 与 Hysteria2 端口跳跃，附开源透明一键脚本与 3x-ui/S-UI 备选清单。
---

# 新买海外 Ubuntu VPS 5 分钟实战：BBR+FQ 调优 + 双协议高可用服务端一键部署

买完一台纯净的美西双 ISP 或亚太云主机后，很多人的痛点是：**「客户端 YAML 模板我下载了，可服务端怎么配才能既不踩 IPv6/PMTUD/端口跳跃这些坑，又能严丝合缝对上模板里的参数？」**

本文提供我当前两台生产主机（ZgoCloud 洛杉矶双 ISP + AWS Lightsail 东京）完全一致的**双协议高可用服务端架构**——你可以直接用开源透明脚本 **5 分钟跑完并自动打印全部客户端占位符**，也可以对照文末清单用图形化面板手动配置。

---

## 一、这套服务端架构为什么稳？

一台 1 核 1G 内存的小机就能轻松跑满，核心由 **3 层组件** 协同工作：

| 组件 / 服务 | 监听端口 | 用途与解决的痛点 |
|---|---|---|
| **内核 BBR + FQ** | 系统内核层 | 大幅提升跨洋长肥管道（LFN）吞吐与抗抖动能力 |
| **Xray (`TCP 443`)** | `TCP 443` | **VLESS + REALITY + Vision**（直连主力，避开移动网络 UDP 限流；强制 `UseIPv4v6` 防止 AWS IPv6 抖动） |
| **Xray (`TCP/UDP 80`)** | `TCP/UDP 80` | **SS-2022 (`2022-blake3-aes-128-gcm`)**，**仅用于海外前置链式落地**，彻底消除 Vision 套 Vision 8 并发死锁与高端口被拦 |
| **Hysteria 2 (`UDP 443`)** | `UDP 443` + `UDP 20000-40000` 跳跃 | 抗丢包备用通道；显式启用 Brutal 带宽、`maxIdleTimeout: 20s` 抗运营商 30s NAT 回收、`disablePathMTUDiscovery: true` 防视频黑洞、`mode: 46` 优先 IPv4 |

---

## 二、方式一（推荐）：5 分钟透明开源脚本一键部署

我把上述全套调优封装成了一个不到 240 行的纯 Bash 脚本 <a href="/scripts/setup-vps.sh" download>setup-vps.sh</a>：
- **100% 开源透明**：直接调用 GitHub 上 **XTLS 官方 Xray 安装器** 与 **apernet 官方 Hysteria 2 安装器**，不含任何第三方黑盒二进制；
- **系统要求**：全新的 **Ubuntu 22.04 / 24.04 LTS** 或 **Debian 12**（需 `root` 或 `sudo` 权限）。

### 第 1 步：SSH 登录你的新 VPS

```bash
# ZgoCloud 等默认 root 登录的机器
ssh root@你的VPS_IP

# AWS Lightsail 等使用密钥登录的机器
ssh -i ~/.ssh/你的私钥.pem ubuntu@你的VPS_IP
```

> [!TIP]
> **Windows / OpenSSH 9.x 避坑**：如果你是通过本地代理连新 VPS，遇到 SSH 每次固定在 21 秒卡死断开，加上经典密钥交换参数即可秒连：
> `ssh -o KexAlgorithms=curve25519-sha256 root@你的VPS_IP`

### 第 2 步：下载脚本（建议先审查）并一键运行

```bash
# 下载脚本到本地
curl -fsSL https://chm1021.github.io/scripts/setup-vps.sh -o setup-vps.sh

# （推荐习惯）运行前先看一眼脚本源码确认安全
less setup-vps.sh

# 执行一键初始化（默认 Hysteria2 上下行带宽设为 100 Mbps，适配 ZgoCloud 100Mbps 端口）
sudo bash setup-vps.sh
```

如果你的服务器端口带宽更大（例如 AWS Lightsail 东京想把 Hysteria2 带宽上限放宽到 300 Mbps），可以通过环境变量自定义：

```bash
sudo HY2_UP_MBPS=100 HY2_DOWN_MBPS=300 bash setup-vps.sh
```

### 第 3 步：直接拿输出参数填入本站 4 端模板

大约 1~2 分钟脚本执行完毕，终端会直接打印出类似下面的参数清单（同时已加密权限 `600` 保存在 `/root/vps-client-params.txt`）：

```text
YOUR_VPS_IP / YOUR_US_ISP_VPS_IP  = 203.0.113.10
YOUR_REALITY_UUID                 = xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
YOUR_REALITY_PUBLIC_KEY           = xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
YOUR_SHORT_ID                     = xxxxxxxxxxxxxxxx
YOUR_SS2022_BASE64_KEY            = xxxxxxxxxxxxxxxxxxxxxxxx
YOUR_HYSTERIA2_PASSWORD           = xxxxxxxxxxxxxxxxxxxxxxxx
```

接着前往本站 [脱敏配置模板库](/templates/) 下载对应的 Windows / iOS / 鸿蒙 YAML 文件，全局替换对应的 `YOUR_*` 占位符，导入客户端即可直接起飞！

---

## 三、云厂商防火墙放行（AWS Lightsail 必看！）

- **ZgoCloud / 常规 KVM 裸机**：默认不带外部安全组，脚本已自动处理本机 UFW 与 `iptables`，跑完即可直连；
- **AWS Lightsail / 阿里云国际 / GCP 等带外部防火墙的厂商**：**务必到云厂商网页控制台 → Networking / 防火墙**，手动放行以下 4 条入站规则：

| 协议 | 端口范围 | 用途 |
|---|---|---|
| `TCP` | `443` | Xray VLESS + REALITY 直连 |
| `TCP` | `80` | Xray SS-2022 链式落地专用 |
| `UDP` | `443` | Hysteria 2 主端口 |
| `UDP` | `20000 - 40000` | Hysteria 2 端口跳跃（iptables DNAT 转发至 443） |

> [!WARNING]
> **安全红线提醒**：`TCP 80` 上的 **SS-2022 仅用于海外前置链式落地**（第一跳已过境），**严禁在国内宽带/手机直接裸连 80 端口**！直连请始终使用 `443` 的 REALITY 或 Hysteria 2。

---

## 四、日常 4 条运维排障命令（复制备查）

```bash
# 1. 查看 Xray 与 Hysteria2 运行状态
sudo systemctl status xray.service hysteria-server.service --no-pager

# 2. 查看监听端口是否正常（应看到 TCP 80/443 与 UDP 443）
sudo ss -tulnp | grep -iE 'xray|hysteria'

# 3. 检查 iptables UDP 20000-40000 端口跳跃规则
sudo iptables -t nat -S PREROUTING

# 4. 查看最近 50 行服务日志排障
sudo journalctl -u xray.service -n 50 --no-pager
sudo journalctl -u hysteria-server.service -n 50 --no-pager
```

---

## 五、方式二（纯小白图形化备选）：使用开源 Web 面板

如果你完全不习惯 SSH 命令行，希望在浏览器里点鼠标管理节点，也可以选择社区成熟的开源面板：
- **3x-ui**（适合只跑 Xray REALITY + SS-2022 的轻量场景）
- **S-UI**（基于 sing-box，原生态支持同时在面板里可视化管理 REALITY、SS-2022 与 Hysteria 2）

无论用哪种面板手动配置，请务必逐条核对以下 **5 项踩坑必改参数**：
1. 服务端系统先开启 **BBR + FQ**；
2. 出站路由规则设为 **IPv4 优先**（Xray `UseIPv4v6` / Hysteria2 `mode: 46`）；
3. Hysteria 2 务必显式填入上下行 **`bandwidth`**（否则 Brutal 不生效，日志 `tx: 0`）；
4. Hysteria 2 开启 **`disablePathMTUDiscovery: true`** 并将 **`maxIdleTimeout`** 调低至 **`20s`**；
5. 客户端若使用融合链式分流，落地端走 `SS-2022:80`，切勿 `Vision` 套 `Vision`。

---

## 六、下一步：下载客户端模板或挑选主力落地机

<div class="cta-box">
  <h4>⚡ 打通最后一步：导入多端模板或挑选实测纯净主机</h4>
  <p>服务端部署完成后，直接下载本站已调优好的 Windows / iOS / 鸿蒙脱敏模板替换参数即可；如果你还没选好用来跑 AI 的美西双 ISP 服务器，可以先看我的自费实测清单。</p>
  <div class="cta-actions">
    <a class="cta-btn" href="/templates/">前往下载 4 端脱敏配置模板 →</a>
    <a class="cta-btn-secondary" href="/recommended">查看自费实测海外基建清单</a>
    <a class="cta-btn-secondary" href="/scripts/setup-vps.sh" download>直接下载 setup-vps.sh 脚本</a>
  </div>
</div>
