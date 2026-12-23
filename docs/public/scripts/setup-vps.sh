#!/usr/bin/env bash
# ==============================================================================
# AI Infra Notes — Ubuntu/Debian 双协议高可用服务端一键初始化脚本
# ------------------------------------------------------------------------------
# 架构说明：
#   1. 内核拥塞控制调优：BBR + FQ
#   2. 官方 Xray (XTLS/Xray-install)：
#      - TCP 443 : VLESS + REALITY + Vision (供手机/家宽直连，强制 IPv4 优先)
#      - TCP/UDP 80 : SS-2022 (2022-blake3-aes-128-gcm，仅用于海外前置链式落地)
#   3. 官方 Hysteria 2 (apernet/hysteria)：
#      - UDP 443 + iptables 20000-40000 端口跳跃 (持久化)
#      - 显式启用 Brutal 带宽控制、maxIdleTimeout 20s、关闭 PMTUD 黑洞、IPv4 优先
#   4. 全部调用上游 GitHub 官方安装器，无任何第三方黑盒二进制；
#      部署完成后输出与博客 4 份客户端 YAML 模板 1:1 对应的占位符参数。
#
# 用法：
#   sudo bash setup-vps.sh
#   # 可选自定义 Hysteria2 带宽上限（单位 Mbps，默认上下行 100）：
#   sudo HY2_UP_MBPS=100 HY2_DOWN_MBPS=100 bash setup-vps.sh
#
# 配套文档与多端脱敏模板：https://chm1021.github.io/posts/vps-server-setup-guide
# ==============================================================================

set -euo pipefail

HY2_UP_MBPS="${HY2_UP_MBPS:-100}"
HY2_DOWN_MBPS="${HY2_DOWN_MBPS:-100}"
REALITY_DEST="${REALITY_DEST:-addons.mozilla.org}"
HY2_MASQ_DOMAIN="${HY2_MASQ_DOMAIN:-www.bing.com}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

if [[ "${EUID}" -ne 0 ]]; then
  error "请使用 root 权限运行：sudo bash $0"
fi

if ! command -v apt-get >/dev/null 2>&1; then
  error "当前脚本仅适配 Ubuntu / Debian (apt-get) 系统。"
fi

# ------------------------------------------------------------------------------
# 1. 基础依赖与网卡/公网 IP 探测
# ------------------------------------------------------------------------------
info "1/6 安装基础依赖（curl / openssl / iptables-persistent）..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl openssl iptables iproute2 ca-certificates iptables-persistent

DEFAULT_IFACE="$(ip -4 route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
if [[ -z "${DEFAULT_IFACE}" ]]; then
  error "未能自动识别默认 IPv4 出站网卡，请检查网络配置。"
fi

PUBLIC_IP="$(curl -4 -fsSL --max-time 6 https://api.ipify.org 2>/dev/null || curl -4 -fsSL --max-time 6 https://ifconfig.me 2>/dev/null || echo 'YOUR_VPS_IP')"
info "检测到主网卡：${DEFAULT_IFACE} | 公网 IPv4：${PUBLIC_IP}"

# ------------------------------------------------------------------------------
# 2. 开启 BBR + FQ
# ------------------------------------------------------------------------------
info "2/6 开启 Linux 内核 BBR + FQ 拥塞控制..."
cat >/etc/sysctl.d/99-bbr-fq.conf <<'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl --system >/dev/null 2>&1 || true
CURRENT_CC="$(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || echo unknown)"
info "当前拥塞控制算法：${CURRENT_CC}"

# ------------------------------------------------------------------------------
# 3. 安装并配置官方 Xray (TCP 443 REALITY + TCP/UDP 80 SS-2022)
# ------------------------------------------------------------------------------
info "3/6 通过 XTLS 官方脚本安装 Xray..."
bash -c "$(curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

XRAY_BIN="$(command -v xray || echo /usr/local/bin/xray)"
[[ -x "${XRAY_BIN}" ]] || error "Xray 安装失败，未找到可执行文件。"

REALITY_UUID="$("${XRAY_BIN}" uuid)"
X25519_OUT="$("${XRAY_BIN}" x25519)"

# 兼容 Xray 旧版 (Private key / Public key) 与新版 v25+/v26+ (PrivateKey / Password) 输出格式
REALITY_PRIV_KEY="$(echo "${X25519_OUT}" | awk -F': ' '/Private[[:space:]]*[Kk]ey/ {print $2; exit}' | tr -d '\r ')"
REALITY_PUB_KEY="$(echo "${X25519_OUT}" | awk -F': ' '/Public[[:space:]]*[Kk]ey|Password/ {print $2; exit}' | tr -d '\r ')"

if [[ -z "${REALITY_PRIV_KEY}" || -z "${REALITY_PUB_KEY}" ]]; then
  error "解析 xray x25519 密钥失败，原始输出如下：\n${X25519_OUT}"
fi

REALITY_SHORT_ID="$(openssl rand -hex 8)"
SS2022_KEY="$(openssl rand -base64 16)"

mkdir -p /usr/local/etc/xray
cat >/usr/local/etc/xray/config.json <<EOF
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "tag": "vless-reality-443",
      "listen": "0.0.0.0",
      "port": 443,
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${REALITY_UUID}",
            "flow": "xtls-rprx-vision"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "${REALITY_DEST}:443",
          "xver": 0,
          "serverNames": [
            "${REALITY_DEST}"
          ],
          "privateKey": "${REALITY_PRIV_KEY}",
          "shortIds": [
            "${REALITY_SHORT_ID}"
          ]
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"]
      }
    },
    {
      "tag": "ss2022-chain-80",
      "listen": "0.0.0.0",
      "port": 80,
      "protocol": "shadowsocks",
      "settings": {
        "method": "2022-blake3-aes-128-gcm",
        "password": "${SS2022_KEY}",
        "network": "tcp,udp"
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"]
      }
    }
  ],
  "outbounds": [
    {
      "tag": "direct",
      "protocol": "freedom",
      "settings": {
        "domainStrategy": "UseIPv4v6"
      }
    },
    {
      "tag": "block",
      "protocol": "blackhole"
    }
  ]
}
EOF

"${XRAY_BIN}" run -test -config /usr/local/etc/xray/config.json
systemctl enable xray.service
systemctl restart xray.service

# ------------------------------------------------------------------------------
# 4. 安装并配置官方 Hysteria 2 (UDP 443 + Brutal + 抗 PMTUD 黑洞 + IPv4 优先)
# ------------------------------------------------------------------------------
info "4/6 通过 apernet 官方脚本安装 Hysteria 2..."
bash <(curl -fsSL https://get.hy2.sh/)

HY2_PASS="$(openssl rand -hex 12)"
mkdir -p /etc/hysteria
openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -keyout /etc/hysteria/server.key \
  -out /etc/hysteria/server.crt \
  -subj "/CN=${HY2_MASQ_DOMAIN}" \
  -days 3650 >/dev/null 2>&1

cat >/etc/hysteria/config.yaml <<EOF
listen: :443

tls:
  cert: /etc/hysteria/server.crt
  key: /etc/hysteria/server.key

auth:
  type: password
  password: ${HY2_PASS}

masquerade:
  type: proxy
  proxy:
    url: https://${HY2_MASQ_DOMAIN}/
    rewriteHost: true

bandwidth:
  up: ${HY2_UP_MBPS} mbps
  down: ${HY2_DOWN_MBPS} mbps

quic:
  initStreamReceiveWindow: 8388608
  maxStreamReceiveWindow: 8388608
  initConnReceiveWindow: 20971520
  maxConnReceiveWindow: 20971520
  maxIdleTimeout: 20s
  maxIncomingStreams: 1024
  disablePathMTUDiscovery: true

outbounds:
  - name: direct
    type: direct
    direct:
      mode: 46
EOF

if id -u hysteria >/dev/null 2>&1; then
  chown -R hysteria:hysteria /etc/hysteria
fi
chmod 600 /etc/hysteria/server.key /etc/hysteria/config.yaml

systemctl enable hysteria-server.service
systemctl restart hysteria-server.service

# ------------------------------------------------------------------------------
# 5. 配置 iptables UDP 20000-40000 -> 443 端口跳跃并持久化
# ------------------------------------------------------------------------------
info "5/6 配置 iptables UDP 20000-40000 -> 443 端口跳跃..."
if ! iptables -t nat -C PREROUTING -i "${DEFAULT_IFACE}" -p udp --dport 20000:40000 -j DNAT --to-destination :443 2>/dev/null; then
  iptables -t nat -A PREROUTING -i "${DEFAULT_IFACE}" -p udp --dport 20000:40000 -j DNAT --to-destination :443
fi
netfilter-persistent save >/dev/null 2>&1 || true

# 如系统开启了 UFW，自动放行所需端口
if command -v ufw >/dev/null 2>&1 && ufw status | grep -qi "Status: active"; then
  info "检测到 UFW 防火墙已启用，自动放行 80/tcp, 443/tcp, 443/udp, 20000:40000/udp..."
  ufw allow 80/tcp >/dev/null
  ufw allow 443/tcp >/dev/null
  ufw allow 443/udp >/dev/null
  ufw allow 20000:40000/udp >/dev/null
fi

# ------------------------------------------------------------------------------
# 6. 验证服务并输出客户端模板占位符对照表
# ------------------------------------------------------------------------------
info "6/6 检查服务运行状态..."
systemctl is-active --quiet xray.service || error "xray.service 启动失败，请执行 journalctl -u xray.service -n 30 排查。"
systemctl is-active --quiet hysteria-server.service || error "hysteria-server.service 启动失败，请执行 journalctl -u hysteria-server.service -n 30 排查。"

PARAMS_FILE="/root/vps-client-params.txt"
cat >"${PARAMS_FILE}" <<EOF
========================================================================
部署成功！以下参数与 AI Infra Notes 脱敏客户端 YAML 模板 1:1 对应：
模板下载地址：https://chm1021.github.io/templates/
========================================================================

YOUR_VPS_IP / YOUR_US_ISP_VPS_IP  = ${PUBLIC_IP}
YOUR_REALITY_UUID                 = ${REALITY_UUID}
YOUR_REALITY_PUBLIC_KEY           = ${REALITY_PUB_KEY}
YOUR_SHORT_ID                     = ${REALITY_SHORT_ID}
YOUR_SS2022_BASE64_KEY            = ${SS2022_KEY}
YOUR_HYSTERIA2_PASSWORD           = ${HY2_PASS}

[附加说明]
- REALITY SNI / servername        : ${REALITY_DEST}
- Hysteria2 SNI                   : ${HY2_MASQ_DOMAIN}
- Hysteria2 端口跳跃范围           : 20000-40000 (UDP -> 443, 网卡 ${DEFAULT_IFACE})
- 服务端出站策略                   : IPv4 优先 (Xray UseIPv4v6 / Hysteria2 mode 46)

[安全与防火墙提醒]
1. 若使用 AWS Lightsail / 阿里云等带外部安全组的厂商，请务必在控制台放行：
   TCP 80、TCP 443、UDP 443、UDP 20000-40000。
2. 80 端口 SS-2022 仅用于海外前置链式落地，切勿在国内直接裸连！
3. 本参数副本已保存在本机 ${PARAMS_FILE}（仅 root 可读），请勿公开分享。
========================================================================
EOF
chmod 600 "${PARAMS_FILE}"

echo ""
cat "${PARAMS_FILE}"
