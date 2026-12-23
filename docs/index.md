---
layout: home

hero:
  name: "AI Infra Notes"
  text: "开发者的海外网络架构与云基建实战"
  tagline: 解决 AI 工具降智封号、WebSocket 频繁重连、多端内存与感叹号避坑——全部基于真实自费主机与线上抓包排障沉淀。
  actions:
    - theme: brand
      text: 新手 15 分钟保姆级通关 →
      link: /posts/beginner-quickstart
    - theme: alt
      text: 自费实测主机清单
      link: /recommended
    - theme: alt
      text: 下载脱敏多端模板
      link: /templates/

features:
  - icon: 🧠
    title: AI 防降智 + 省流量分流架构
    details: 用 Mihomo 三层分层 + 链式纯净落地，让 Claude / ChatGPT / Cursor / Codex 稳定走双 ISP 原生 IP，大流量视频与开发下载走常规主线。
    link: /posts/ai-hybrid-routing-architecture
    linkText: 查看完整架构图
  - icon: 🔧
    title: 真实抓包与排障实录
    details: 从 Codex WebSocket 连续 149 次重连，到桌面端 AI 工具跨区 IP「劈叉」报错，每一篇都有日志、根因与一行级修复方案。
    link: /posts/codex-websocket-and-muse-fix
    linkText: 查看排障案例
  - icon: 📱
    title: PC / iOS / 鸿蒙全端工程适配
    details: 针对 iOS 50MB Network Extension 内存红线、鸿蒙网络感叹号、QUIC 冲突与 DNS 污染提供开箱即用的脱敏模板。
    link: /posts/ios-harmonyos-optimization
    linkText: 查看多端优化
  - icon: 📊
    title: 自费海外云主机真实测评
    details: 拒绝云评测。基于真实在用的美西双 ISP 优化线路机与 AWS Lightsail 东京，对比晚高峰延迟、丢包、IP 纯净度与年付成本。
    link: /posts/us-dual-isp-vs-aws-tokyo
    linkText: 查看横向实测
---

## 本站精选阅读路线

如果你是第一次来到这里，推荐按以下顺序阅读：

1. **零基础从这里开始**：[小白 15 分钟保姆级通关：从买 VPS 到电脑/手机稳用 AI](/posts/beginner-quickstart)
2. **选对纯净落地机**：[美西双 ISP 线路机 vs AWS Lightsail 东京横评](/posts/us-dual-isp-vs-aws-tokyo) & [⭐ 自费实测海外基建清单](/recommended)
3. **进阶架构与服务端**：[AI 防降智三层链式分流架构](/posts/ai-hybrid-routing-architecture) & [5 分钟服务端一键部署脚本](/posts/vps-server-setup-guide)
4. **多端深度避坑**：[iOS 50MB 防杀后台与鸿蒙防感叹号](/posts/ios-harmonyos-optimization) & [多端脱敏配置模板下载](/templates/)
5. **避开长连接深坑**：[Codex 连续重连 149 次与桌面 AI 流量「劈叉」排查实录](/posts/codex-websocket-and-muse-fix)
