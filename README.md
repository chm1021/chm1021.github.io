# AI Infra Notes — 零成本 GitHub Pages 博客部署指南

本目录是一个开箱即用的 **VitePress** 静态技术博客，已配置好 GitHub Actions 自动构建部署流程，可 **100% 免费**托管在 GitHub Pages（`https://<你的用户名>.github.io`）。

---

## 一、本地预览（可选）

```powershell
# 进入本目录
cd e:\gemini_work\vps-clash-configs\blog

# 本地实时预览（热更新）
npm.cmd run docs:dev

# 本地构建测试
npm.cmd run docs:build
```

---

## 二、5 分钟免费上线到 GitHub Pages

1. **新建 GitHub 仓库**：
   - 登录你的（独立技术昵称）GitHub 账号，新建一个 **Public** 仓库，仓库名设为：
     `<你的GitHub用户名>.github.io`
2. **替换站点里的个性化占位符**：
   - 打开 `docs/.vitepress/config.mts`：把 `YOUR_GITHUB_USERNAME` 替换为你的真实 GitHub 用户名；
   - 打开 `docs/recommended.md` 和 `docs/posts/us-dual-isp-vs-aws-tokyo.md`：搜索 `YOUR_AFF_LINK_ZGOCLOUD`，替换为你开通后的真实主机商 Affiliate 推广链接；
   - （可选）打开 `docs/.vitepress/theme/GiscusComment.vue`：上线后到 [giscus.app](https://giscus.app/zh-CN) 获取 ID 并将 `ENABLE_GISCUS` 改为 `true`，即可零成本开启评论区。
3. **推送代码**：
   ```powershell
   cd e:\gemini_work\vps-clash-configs\blog
   git init
   git branch -M main
   git add .
   git commit -m "init: launch AI Infra Notes blog"
   git remote add origin https://github.com/<你的GitHub用户名>/<你的GitHub用户名>.github.io.git
   git push -u origin main
   ```
4. **开启 GitHub Pages（仅需操作一次）**：
   - 进入仓库 → **Settings** → **Pages** → **Build and deployment** → Source 选择 **`GitHub Actions`**；
   - 等待 1~2 分钟 Actions 跑完，访问 `https://<你的GitHub用户名>.github.io` 即可看到上线博客！

---

## 三、上线后必做的 2 件免费增效事

1. **提交 Google Search Console**：
   - 访问 [Google Search Console](https://search.google.com/search-console) 添加你的 `https://<你的GitHub用户名>.github.io`；
   - 在左侧 Sitemaps 中提交 `sitemap.xml`，加速文章被 Google 收录。
2. **接入免费访问统计**：
   - 注册 **Cloudflare Web Analytics** 或 **Umami Cloud（免费版）**，将统计 `<script>` 标签添加到 `docs/.vitepress/config.mts` 的 `head` 数组中即可。
