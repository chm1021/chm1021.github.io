<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRoute } from 'vitepress'

const route = useRoute()
const pagePv = ref<number | null>(null)
const sitePv = ref<number | null>(null)
const siteUv = ref<number | null>(null)
const isLocal = ref(false)

function getCookie(name: string): string | null {
  const found = document.cookie.split('; ').find((row) => row.startsWith(`${name}=`))
  return found ? found.substring(name.length + 1) : null
}

async function fetchStats() {
  if (typeof window === 'undefined') return
  const host = window.location.hostname
  if (host === 'localhost' || host === '127.0.0.1') {
    isLocal.value = true
    return
  }
  isLocal.value = false

  const cookieKey = `vercount_uv_${host.replace(/[^a-zA-Z0-9_-]/g, '_')}`
  const isNewUv = getCookie(cookieKey) !== '1'
  if (isNewUv) {
    document.cookie = `${cookieKey}=1; path=/; max-age=31536000; samesite=lax`
  }

  const controller = new AbortController()
  const timer = window.setTimeout(() => controller.abort(), 5000)
  try {
    const cleanUrl = `${window.location.origin}${window.location.pathname}`
    const res = await fetch('https://events.vercount.one/api/v2/log', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ url: cleanUrl, isNewUv }),
      signal: controller.signal
    })
    if (!res.ok) return
    const json = await res.json()
    const data = json?.data ?? json
    if (data) {
      pagePv.value = Number(data.page_pv ?? 0)
      sitePv.value = Number(data.site_pv ?? 0)
      siteUv.value = Number(data.site_uv ?? 0)
    }
  } catch {
    // 静默忽略网络超时，不影响正文阅读
  } finally {
    window.clearTimeout(timer)
  }
}

onMounted(fetchStats)
watch(() => route.path, fetchStats)
</script>

<template>
  <div v-if="pagePv !== null || isLocal" class="page-stats-bar">
    <template v-if="isLocal">
      <span>📊 本地预览模式（线上访问时自动统计本文阅读量与全站访客数）</span>
    </template>
    <template v-else>
      <span>👁️ 本文阅读 <strong>{{ pagePv }}</strong></span>
      <span class="sep">·</span>
      <span>🌐 全站总访问 <strong>{{ sitePv }}</strong></span>
      <span class="sep">·</span>
      <span>👤 独立访客 <strong>{{ siteUv }}</strong></span>
    </template>
  </div>
</template>

<style scoped>
.page-stats-bar {
  display: inline-flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.45rem;
  margin-bottom: 1rem;
  padding: 0.32rem 0.75rem;
  border-radius: 999px;
  font-size: 0.82rem;
  color: var(--vp-c-text-2);
  background: var(--vp-c-bg-soft);
  border: 1px solid var(--vp-c-divider);
}

.page-stats-bar strong {
  color: var(--vp-c-text-1);
  font-weight: 600;
}

.page-stats-bar .sep {
  opacity: 0.5;
}
</style>
