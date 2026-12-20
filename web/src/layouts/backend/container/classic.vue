<template>
    <!-- 原型壳层 1:1 移植：.layout / #sidebar / .topbar 结构与 preview 完全一致 -->
    <div class="layout layout-container">
        <PrototypeAside />
        <div id="shade" v-show="shell.mobileOpen" @click="closeMobile()"></div>
        <main>
            <PrototypeHeader />
            <Main />
        </main>
        <CloseFullScreen v-if="navTabs.state.tabFullScreen" />
    </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import PrototypeAside from '/@/layouts/backend/components/prototype-aside.vue'
import PrototypeHeader from '/@/layouts/backend/components/prototype-header.vue'
import CloseFullScreen from '/@/layouts/backend/components/closeFullScreen.vue'
import Main from '/@/layouts/backend/router-view/main.vue'
import { useNavTabs } from '/@/stores/navTabs'
import { prototypeShell as shell, closeMobile } from '/@/layouts/backend/components/prototypeShell'
import { initNftTheme, watchThemeSync } from '/@/utils/nft-theme'
import { initAdminStyle } from '/@/utils/admin-style'

defineOptions({
    name: 'layout/container/classic',
})

const navTabs = useNavTabs()

onMounted(() => {
    // 整套风格：缓存秒生效（服务端值由配色引擎的 theme 拉取一并校正）
    initAdminStyle()
    // C 端主题色引擎：缓存秒生效 + 服务端值异步校正（后台全站颜色跟随 C 端主色）
    watchThemeSync()
    initNftTheme()
})
</script>
