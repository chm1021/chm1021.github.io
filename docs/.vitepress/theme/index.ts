import { h } from 'vue'
import DefaultTheme from 'vitepress/theme'
import PageStats from './PageStats.vue'
import GiscusComment from './GiscusComment.vue'
import './custom.css'

export default {
  extends: DefaultTheme,
  Layout() {
    return h(DefaultTheme.Layout, null, {
      'doc-before': () => h(PageStats),
      'doc-after': () => h(GiscusComment)
    })
  }
}
