<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useData, useRoute } from 'vitepress'

/**
 * Giscus 免费评论区（基于 GitHub Discussions，完全零成本）
 * 已自动绑定至 chm1021/chm1021.github.io 的 Announcements 分类。
 * 如首次未显示，请在浏览器打开 https://github.com/apps/giscus 为该仓库点一次 Install 即可。
 */
const ENABLE_GISCUS = true
const GISCUS_CONFIG = {
  repo: 'chm1021/chm1021.github.io',
  repoId: 'R_kgDOWeGqOQ',
  category: 'Announcements',
  categoryId: 'DIC_kwDOWeGqOc4DOJKd'
}

const route = useRoute()
const { isDark } = useData()
const container = ref<HTMLElement | null>(null)

function loadGiscus() {
  if (!ENABLE_GISCUS || !container.value) return
  container.value.innerHTML = ''
  const script = document.createElement('script')
  script.src = 'https://giscus.app/client.js'
  script.async = true
  script.crossOrigin = 'anonymous'
  script.setAttribute('data-repo', GISCUS_CONFIG.repo)
  script.setAttribute('data-repo-id', GISCUS_CONFIG.repoId)
  script.setAttribute('data-category', GISCUS_CONFIG.category)
  script.setAttribute('data-category-id', GISCUS_CONFIG.categoryId)
  script.setAttribute('data-mapping', 'pathname')
  script.setAttribute('data-strict', '0')
  script.setAttribute('data-reactions-enabled', '1')
  script.setAttribute('data-emit-metadata', '0')
  script.setAttribute('data-input-position', 'top')
  script.setAttribute('data-theme', isDark.value ? 'dark' : 'light')
  script.setAttribute('data-lang', 'zh-CN')
  container.value.appendChild(script)
}

onMounted(loadGiscus)
watch([() => route.path, isDark], loadGiscus)
</script>

<template>
  <div v-if="ENABLE_GISCUS" class="giscus-wrapper">
    <h3 class="giscus-title">💬 讨论与留言</h3>
    <div ref="container" />
  </div>
</template>

<style scoped>
.giscus-wrapper {
  margin-top: 2.5rem;
  padding-top: 1.5rem;
  border-top: 1px solid var(--vp-c-divider);
}

.giscus-title {
  margin: 0 0 1rem 0;
  font-size: 1.05rem;
  font-weight: 600;
  color: var(--vp-c-text-1);
}
</style>
