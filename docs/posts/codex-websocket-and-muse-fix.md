---
title: Codex WebSocket 连续重连 149 次与桌面 AI 流量劈叉排障实录
description: 复盘 Codex CLI os error 10060 连续重连 149 次与 Meta Muse 跨区 IP 劈叉 403/TLS 报错 55 次的完整抓包根因，含 TUN、route-exclude-address 与 fallback 锁死方案。
---

# 排障实录：根治 Codex WebSocket 连续重连 149 次与桌面 AI 流量「劈叉」

把基础分流跑通只是第一步。真正每天用 **Codex CLI、Claude Code、Antigravity、Meta Muse** 这类重度 AI 研发工具干活时，最折磨人的往往不是「完全连不上」，而是：
- 浏览器访问网页秒开，但终端里的 Codex 每次提问都要卡 **1/5 ~ 5/5 重连（整整 75 秒）**；
- 隔三五分钟长连接就报 `unexpected-eof` 断流；
- 桌面端 AI 工具明明登录成功了，却反复弹出 TLS 超时或 403。

本文完整复盘我在线上真实抓包、翻查 SQLite/JSONL 日志解决的 **3 个硬核排障案例**。

---

## 案例一：Codex 每次提问重连 5 次，后台 WebSocket 失败 149 次

### 故障现象
切换成新的融合版配置后，浏览器打开 `chatgpt.com` 秒回 `200 OK`，但本地 `codex.exe` 每次发消息都会连续卡 5 次重连（每次 15 秒，共 75 秒），最后才勉强吐出结果。

翻查 `~/.codex/logs_2.sqlite` 日志发现：
- 前台：`falling back to HTTP reason="request_timeout"`（WebSocket 5 次全超时后被迫降级成 HTTP）；
- 后台：`remote_control::websocket` 已经因为 `os error 10060` 连续重试失败 **149 次**！

### 根因定位（两层叠加）

#### 根因 1：TUN 虚拟网卡「假开启」+ `route-exclude-address` 排除了内网 DNS 网段
1. **Codex 的 HTTP 请求走系统代理 `127.0.0.1:7897`，但 Responses / Remote Control 的 WebSocket (`wss://chatgpt.com`) 不走系统代理，完全依赖 TUN 接管**；
2. 抓系统网卡（`Get-NetAdapter` / `Get-NetRoute`）发现：`tun.stack: mixed` 在一次核心重启后没拉起 `Mihomo` 虚拟网卡，处于假开启状态；
3. 更隐蔽的是：**配置里把 `10.0.0.0/8` 写进了 `tun.route-exclude-address`**。在公司内网环境中，内网 DNS 服务器正好位于 `10.x.x.x` 网段——结果操作系统向 `10.x.x.x` 发起的 `chatgpt.com` DNS 查询直接绕过了 TUN 的 `dns-hijack`，拿回了被污染的假 IP（`31.13.82.33`），导致 `codex.exe` 拿着污染 IP 死磕直连，必然超时！

#### 根因 2：前置链式组用了激进的 `url-test` + 混入 WS 节点
即使 TUN 正常，长连接每隔几分钟依然会报 `unexpected-eof`。原因在于：
- 原配置里前置组用了 `type: url-test` + `tolerance: 35`（容差太小），只要延迟波动超过 35ms 就会自动切换前置节点——**普通网页无感，但 WebSocket 长连接会瞬间断开**；
- 前置池里混入了 `VMess-WS` 节点，在链式代理套娃中极易发生中途断流。

### 根治方案（3 步生效）

1. **恢复稳定的 TUN 栈并清空 `route-exclude-address`**：
   - 将 Clash Verge 的 `tun.stack` 设为稳定的 **`gvisor`**；
   - 将 `tun.route-exclude-address` 清空为 **`[]`**——内网流量照样由 `rules` 中的 `IP-CIDR,10.0.0.0/8,DIRECT,no-resolve` 和内网 `nameserver-policy` 正常直连，但外部域名的 DNS 查询会被 TUN 正确劫持为 Fake-IP，彻底杜绝拿到 `31.13.x.x` 污染 IP。
2. **把 AI 链式前置从 `url-test` 改为 `fallback` 锁死单条纯 SS 专线**：

```yaml
proxy-groups:
  - name: "🛡️ 前置稳定锁死"
    type: fallback          # 关键：只要当前专线没挂，绝不因几毫秒波动乱切节点
    use:
      - frontend_primary
    filter: "(?i)IEPL|日本|香港"
    exclude-filter: "(?i)vmess|ws|hysteria|hy2"
    url: https://www.gstatic.com/generate_204
    expected-status: 204
    interval: 180
    timeout: 5000
    lazy: false
```

3. **DNS 保持国内 DoH 直解析 + `respect-rules: false`**，防止代理偶发抖动连带把 DNS 解析也拖超时。

### 修复验证
彻底退出并重启 Clash Verge 后：
- `Mihomo` 虚拟网卡恢复 `Up`（`198.18.0.1/30`）；
- 模拟无代理直连 `curl --noproxy '*' https://chatgpt.com/` 秒回 **`HTTP/1.1 200 OK`**，出口 **`CF-RAY: ...-LAX`**（美西双 ISP）；
- Codex 日志在连续失败 149 次后瞬间打印：`remote control websocket status changed: Errored -> Connected`，实现全天零重连。

---

## 案例二：桌面端 AI 工具（Meta Muse）鉴权正常却反复 TLS/403 报错 55 次

### 故障现象
本地运行的桌面端 AI 客户端 `Muse.Root.exe` 经常断连、切回窗口卡死 120 秒、后台 `[Auth] Rollout config` 单日失败 **55 次**（满屏 `reason=tls` / `timeout` / `403`）。

### 抓包定位：典型的跨区流量「劈叉」
查看 Mihomo 实时连接表，立刻真相大白——规则里只写了 `muse.ai` 和 `meta.ai`，结果同一个客户端发出的 3 条关键请求被劈到了两个不同国家：

| 客户端实际连接的域名 | 用途 | 命中规则 | 实际出口 IP |
|---|---|---|---|
| `hatch-api.meta.ai` | 登录鉴权、签发 VM 凭据 | `meta.ai` | `🤖 AI 专用`（**美国洛杉矶双 ISP**） |
| **`hatch.metaaivm.com`** | **WebSocket 主长连接** | 漏网落入常规组 | `🌍 非国内流量`（**日本共享节点**） |
| **`meta.graph.meta.com`** | **Auth Rollout 配置接口** | 漏网落入常规组 | `🌍 非国内流量`（**日本共享节点**） |

**致命后果**：鉴权拿的是**美国双 ISP 身份**，建 WebSocket 长连接和拉配置却换成了**日本共享 IP**，直接触发服务端风控与链路抖动。

### 修复方案
补全关联域名，并直接对客户端进程做收口，确保同一应用的所有请求严格共享同一个纯净落地 IP：

```yaml
rules:
  - DOMAIN-SUFFIX,muse.ai,🤖 AI 专用
  - DOMAIN-SUFFIX,meta.ai,🤖 AI 专用
  - DOMAIN-SUFFIX,metaaivm.com,🤖 AI 专用
  - DOMAIN-SUFFIX,graph.meta.com,🤖 AI 专用
  - PROCESS-NAME,Muse.Root.exe,🤖 AI 专用
```

重载规则并断开旧连接后，日志立刻恢复 `[Node] supervisor Registered` 与 `[Auth] Rollout config status=ready reason=none`。

> [!NOTE]
> **通用排查心法**：以后遇到任何 AI 桌面客户端（Cursor、Windsurf、Claude Desktop、Muse 等）能登录但对话报错/403，第一步就是打开 Mihomo 的**实时连接面板**按进程名过滤，检查有没有隐藏的 API/WebSocket 副域名漏网劈叉到其他地区了。

---

## 案例三（彩蛋）：两个极容易忽略的底层网络诡异坑

### 1. SSH 通过代理连新 VPS，每次固定在 21 秒卡死断开
在 Windows 上用新版 OpenSSH 9.x 经代理连接新买的海外 VPS 时，连接总是在 `SSH2_MSG_KEXINIT` 阶段卡住 21 秒后断线。
- **原因**：OpenSSH 9.x 默认启用后量子密钥交换（`mlkem768x25519`），首个 KEX 握手包体积显著增大，触发了中间代理链路的 MTU 分片黑洞。
- **一行解决**：显式指定经典曲线算法即可秒连：
  ```bash
  ssh -o KexAlgorithms=curve25519-sha256 user@YOUR_VPS_IP
  ```

### 2. 笔记本从 Wi-Fi 切到网线后，所有网页固定变慢 `+2.1 秒`
在排查一次诡异的延迟升高时发现：走 `127.0.0.1:7897` 端口只需 `0.58s`，但走 TUN 虚拟网卡固定飙到 `2.78s`（整整多出 `2.1s`）。
- **原因**：物理网卡在 Wi-Fi 与有线以太网之间切换后，`gvisor` TUN 残留了旧接口路由状态。
- **解决**：切换物理网络后顺手开关一次 TUN 模式（或开启客户端的「自动检测网络切换」），延迟立刻回落正常。

---

## 总结

| 症状 | 高概率根因 | 关键修复点 |
|---|---|---|
| CLI 工具 WebSocket 反复超时，浏览器正常 | TUN 假开启 / 内网 DNS 绕过 `dns-hijack` | `tun.stack: gvisor` + 清空 `route-exclude-address` |
| 长连接每隔几分钟断开 `EOF` | 前置组 `url-test` 容差过小频繁切换 | 改用 `fallback` 锁死单条纯 SS 专线 |
| 桌面 AI 登录正常但对话 403 / TLS 失败 | 鉴权域名与 WebSocket 副域名跨区劈叉 | 查实时连接表补齐域名 + `PROCESS-NAME` 收口 |
| SSH 经代理 21 秒卡死 | OpenSSH 9.x 后量子 KEX 大包撞 MTU | 加 `-o KexAlgorithms=curve25519-sha256` |

<div class="cta-box">
  <h4>🛠️ 不想手动踩坑？直接套用同款稳定配置与纯净落地机</h4>
  <p>上述 <code>fallback</code> 单线锁死、防 IP 劈叉域名收口与 TUN 防污染细节，均已内置到本站免费脱敏模板中；如果你正在寻找对 Codex / Claude / Cursor 友好的纯净双 ISP 落地服务器，可以直接看我的自费实测清单。</p>
  <div class="cta-actions">
    <a class="cta-btn" href="/recommended">查看 AI 专属纯净落地机实测清单 →</a>
    <a class="cta-btn-secondary" href="/templates/">下载已调优的脱敏配置模板</a>
  </div>
</div>
