import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'zh-CN',
  title: 'AI Infra Notes',
  description: 'AI 时代开发者的海外网络架构、双 ISP 线路实测与多端分流工程笔记',
  cleanUrls: true,
  lastUpdated: true,

  // 如果后续部署到子路径（如 https://username.github.io/repo-name/），取消下方注释并改成 '/repo-name/'
  // base: '/repo-name/',

  sitemap: {
    hostname: 'https://chm1021.github.io'
  },

  head: [
    ['meta', { name: 'google-site-verification', content: 'W8A49ddJUFYK2jIJxIMvugXqU5Ykgg2HjNZkGXzEuKc' }],
    ['meta', { name: 'theme-color', content: '#3b82f6' }],
    ['meta', { name: 'keywords', content: 'AI防降智,双ISP,Mihomo,Clash分流,Codex重连,iOS低内存,鸿蒙感叹号,海外VPS实测' }],
    ['meta', { property: 'og:type', content: 'website' }],
    ['meta', { property: 'og:site_name', content: 'AI Infra Notes' }],
    ['meta', { property: 'og:title', content: 'AI Infra Notes — 开发者的海外网络架构与云基建实战' }],
    ['meta', { property: 'og:description', content: '解决 AI 工具降智封号、Codex WebSocket 频繁重连、iOS 50MB 内存与鸿蒙感叹号避坑，附自费双 ISP 实测与脱敏多端模板。' }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }]
  ],

  themeConfig: {
    siteTitle: 'AI Infra Notes',

    nav: [
      { text: '架构实战', link: '/posts/ai-hybrid-routing-architecture' },
      { text: '排障实录', link: '/posts/codex-websocket-and-muse-fix' },
      { text: '线路实测', link: '/posts/us-dual-isp-vs-aws-tokyo' },
      { text: '实测清单', link: '/recommended' },
      { text: '脱敏模板', link: '/templates/' }
    ],

    sidebar: [
      {
        text: '零基础入门（从 0 到 1）',
        items: [
          { text: '⭐ 小白 15 分钟保姆级通关', link: '/posts/beginner-quickstart' },
          { text: '新买 VPS 5 分钟一键服务端部署', link: '/posts/vps-server-setup-guide' }
        ]
      },
      {
        text: '进阶架构与多端调优',
        items: [
          { text: 'AI 防降智三层链式分流架构', link: '/posts/ai-hybrid-routing-architecture' },
          { text: 'iOS 50MB 防杀后台与鸿蒙防感叹号', link: '/posts/ios-harmonyos-optimization' },
          { text: 'Mihomo 深度体检：从安全到省流量', link: '/posts/mihomo-deep-optimization' }
        ]
      },
      {
        text: '真实踩坑排障实录',
        items: [
          { text: 'Codex 频繁重连与 AI 流量劈叉根治', link: '/posts/codex-websocket-and-muse-fix' }
        ]
      },
      {
        text: '海外云主机实测与选型',
        items: [
          { text: '美西双 ISP vs AWS 东京：AI 落地横评', link: '/posts/us-dual-isp-vs-aws-tokyo' },
          { text: '⭐ 自费实测海外基建清单', link: '/recommended' }
        ]
      },
      {
        text: '开源脱敏配置模板',
        items: [
          { text: '多端脱敏模板总览与下载', link: '/templates/' }
        ]
      },
      {
        text: '站点说明',
        items: [
          { text: '关于本站与返佣披露声明', link: '/about' }
        ]
      }
    ],

    search: {
      provider: 'local',
      options: {
        translations: {
          button: { buttonText: '搜索文章与排障笔记' },
          modal: {
            noResultsText: '未找到相关内容',
            resetButtonTitle: '清除搜索词',
            footer: { selectText: '选择', navigateText: '切换' }
          }
        }
      }
    },

    outline: {
      level: [2, 3],
      label: '本页目录'
    },

    docFooter: {
      prev: '上一篇',
      next: '下一篇'
    },

    lastUpdated: {
      text: '最后更新于'
    },

    socialLinks: [
      { icon: 'github', link: 'https://github.com/chm1021' }
    ],

    footer: {
      message: '本站仅分享开源网络配置语法、云主机性能测试与开发者研发环境优化经验，不提供任何代理节点或代搭服务。',
      copyright: 'Copyright © 2026 AI Infra Notes'
    }
  }
})
