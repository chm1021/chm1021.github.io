<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useData, useRoute } from 'vitepress'

/**
 * Giscus 免费评论区（基于 GitHub Discussions，完全零成本）
 * 上线后启用步骤：
 * 1. 到你的 GitHub 仓库 Settings -> Features 开启 Discussions；
 * 2. 访问 https://giscus.app/zh-CN 获取 repo / repoId / categoryId；
 * 3. 把下方 ENABLE_GISCUS 改为 true 并填入对应 ID 即可生效。
 */
const ENABLE_GISCUS = false
const GISCUS_CONFIG = {
  repo: 'chm1021/chm1021.github.io',
  repoId: 'YOUR_REPO_ID',
  category: 'Announcements',
  categoryId: 'YOUR_CATEGORY_ID'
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
    <div ref="container" />
  </div>
</template>

<style scoped>
.giscus-wrapper {
  margin-top: 2.5rem;
  padding-top: 1.5rem;
  border-top: 1px solid var(--vp-c-divider);
}
</style>
