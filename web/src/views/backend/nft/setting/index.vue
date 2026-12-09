<template>
    <div class="nft-page">
        <!-- 页头 -->
        <div class="page-head rise" :style="{ '--i': 0 }">
            <h2>运营参数</h2>
            <span class="en">SETTINGS</span>
        </div>

        <!-- 平台品牌 -->
        <div class="glass rise" :style="{ '--i': 1 }" style="margin-bottom: 16px">
            <div class="card-head">
                <h3>平台品牌</h3>
                <span class="en">BRAND</span>
            </div>
            <div class="brand-body">
                <img v-if="brand.site_logo" :src="brand.site_logo" class="brand-logo" />
                <div class="brand-logo-empty" v-else>Logo</div>
                <div class="brand-form">
                    <div class="form-row">
                        <label>平台 Logo</label>
                        <BaInput v-model="brand.site_logo" type="image" />
                    </div>
                    <div class="form-row">
                        <label>平台名称</label>
                        <input v-model="brand.site_name" class="input" placeholder="请输入平台名称" />
                    </div>
                    <div class="brand-tip">平台名称修改后全站生效（含浏览器标题）</div>
                </div>
                <div class="brand-save">
                    <button v-if="auth('save')" class="btn btn-primary" :disabled="savingBrand" @click="saveBrand">
                        {{ savingBrand ? '保存中…' : '保存品牌' }}
                    </button>
                    <span v-else class="cell-sub">仅超级管理员可保存</span>
                </div>
            </div>
        </div>

        <!-- 后台配色 -->
        <div class="glass rise" :style="{ '--i': 2 }" style="margin-bottom: 16px">
            <div class="card-head">
                <h3>后台配色</h3>
                <span class="en">ADMIN THEME</span>
            </div>
            <div class="theme-body">
                <div class="form-row">
                    <label>配色模式（随时切换，保存后对全部登录管理员生效）</label>
                    <div class="mode-seg">
                        <button class="mode-btn" :class="{ active: brand.admin_theme_mode === 'sync_c' }" @click="switchMode('sync_c')">
                            <b>同步 C 端</b>
                            <span>后台颜色跟随 C 端主题色</span>
                        </button>
                        <button class="mode-btn" :class="{ active: brand.admin_theme_mode === 'custom' }" @click="switchMode('custom')">
                            <b>自主配色</b>
                            <span>页面与侧边栏颜色独立选择</span>
                        </button>
                    </div>
                </div>

                <!-- 同步 C 端模式 -->
                <div v-if="brand.admin_theme_mode === 'sync_c'" class="form-row">
                    <div class="brand-tip">后台颜色跟随下方「C 端配色」卡中的 C 端主题色：在 C 端配色卡修改主色后，后台的主色 / 渐变 / 光晕 / 阴影一并同步变化</div>
                </div>

                <!-- 自主配色模式 -->
                <template v-else>
                    <div class="form-row">
                        <label>页面颜色（主色 / 渐变 / 光晕 / 阴影一并切换；点色块即时预览）</label>
                        <div class="theme-dots">
                            <button
                                v-for="[c, n] in THEME_PRESETS"
                                :key="c"
                                class="theme-dot"
                                :class="{ active: brand.admin_theme_color.toLowerCase() === c }"
                                :style="{ background: c }"
                                :title="n"
                                @click="previewPage(c)"
                            ></button>
                            <input v-model="brand.admin_theme_color" class="input theme-input" placeholder="#4a8ff7" maxlength="7" @input="previewPage(brand.admin_theme_color)" />
                        </div>
                    </div>
                    <div class="form-row">
                        <label>侧边栏颜色（点「跟随页面」或留空则与页面颜色一致）</label>
                        <div class="theme-dots">
                            <button class="side-follow" :class="{ active: !brand.admin_sidebar_color }" @click="previewSide('')">跟随页面</button>
                            <button
                                v-for="[c, n] in THEME_PRESETS"
                                :key="c"
                                class="theme-dot"
                                :class="{ active: brand.admin_sidebar_color.toLowerCase() === c }"
                                :style="{ background: c }"
                                :title="n"
                                @click="previewSide(c)"
                            ></button>
                            <input v-model="brand.admin_sidebar_color" class="input theme-input" placeholder="留空跟随页面" maxlength="7" @input="previewSide(brand.admin_sidebar_color)" />
                        </div>
                    </div>
                </template>

                <div class="group-foot" style="border-top: none; padding-top: 0">
                    <span class="cell-sub">仅影响后台界面，与 C 端配色互不干扰</span>
                    <button v-if="auth('save')" class="btn btn-primary btn-sm" :disabled="savingAdmin" @click="saveAdminTheme">
                        {{ savingAdmin ? '保存中…' : '保存后台配色' }}
                    </button>
                    <span v-else class="cell-sub">仅超级管理员可保存</span>
                </div>
            </div>
        </div>

        <!-- C 端配色 -->
        <div class="glass rise" :style="{ '--i': 3 }" style="margin-bottom: 16px">
            <div class="card-head">
                <h3>C 端配色</h3>
                <span class="en">CLIENT THEME</span>
            </div>
            <div class="theme-body">
                <div class="form-row">
                    <label>C 端主题色（C 端主色，通过配置接口下发；点色块即时预览，保存后持久生效）</label>
                    <div class="theme-dots">
                        <button
                            v-for="[c, n] in THEME_PRESETS"
                            :key="c"
                            class="theme-dot"
                            :class="{ active: brand.site_theme.toLowerCase() === c }"
                            :style="{ background: c }"
                            :title="n"
                            @click="previewCTheme(c)"
                        ></button>
                        <input v-model="brand.site_theme" class="input theme-input" placeholder="#4a8ff7" maxlength="7" @input="previewCTheme(brand.site_theme)" />
                    </div>
                    <div class="brand-tip">自定义任意色值；低饱和色（白/灰主题）自动将光晕与背景中性化；后台配色为「同步 C 端」模式时，后台颜色随之联动</div>
                </div>

                <!-- C 端配色扩展 -->
                <div class="form-row">
                    <label>C 端背景模式（C 端下次拉取配置生效）</label>
                    <div class="theme-dots" style="gap: 8px">
                        <button class="side-follow" :class="{ active: brand.site_bg_mode === 'light' }" @click="brand.site_bg_mode = 'light'">亮色</button>
                        <button class="side-follow" :class="{ active: brand.site_bg_mode === 'dark' }" @click="brand.site_bg_mode = 'dark'">暗色</button>
                        <button class="side-follow" :class="{ active: brand.site_bg_mode === 'system' }" @click="brand.site_bg_mode = 'system'">跟随系统</button>
                    </div>
                </div>
                <div class="form-row">
                    <label>C 端辅色（按钮渐变第二色，留空 = 主色自动派生）</label>
                    <div class="theme-dots">
                        <button class="side-follow" :class="{ active: !brand.site_accent }" @click="brand.site_accent = ''">主色派生</button>
                        <button
                            v-for="[c, n] in THEME_PRESETS"
                            :key="'ac' + c"
                            class="theme-dot"
                            :class="{ active: brand.site_accent.toLowerCase() === c }"
                            :style="{ background: c }"
                            :title="n"
                            @click="brand.site_accent = c"
                        ></button>
                        <input v-model="brand.site_accent" class="input theme-input" placeholder="留空=主色派生" maxlength="7" />
                    </div>
                </div>
                <div class="form-row">
                    <label>金刚区图标样式（C 端渲染底板形状；入口清单在「金刚区管理」页维护）</label>
                    <div class="theme-dots" style="gap: 8px">
                        <button class="side-follow" :class="{ active: brand.kk_icon_shape === 'circle' }" @click="brand.kk_icon_shape = 'circle'">圆形底板</button>
                        <button class="side-follow" :class="{ active: brand.kk_icon_shape === 'squircle' }" @click="brand.kk_icon_shape = 'squircle'">圆角方形</button>
                        <button class="side-follow" :class="{ active: brand.kk_icon_shape === 'plain' }" @click="brand.kk_icon_shape = 'plain'">无底板</button>
                    </div>
                </div>

                <div class="group-foot" style="border-top: none; padding-top: 0">
                    <span class="cell-sub">以上配置仅影响 C 端展示，后台界面不受影响</span>
                    <button v-if="auth('save')" class="btn btn-primary btn-sm" :disabled="savingClient" @click="saveClientTheme">
                        {{ savingClient ? '保存中…' : '保存 C 端配色' }}
                    </button>
                    <span v-else class="cell-sub">仅超级管理员可保存</span>
                </div>
            </div>
        </div>

        <!-- 参数分组 -->
        <div v-for="(group, gi) in groups" :key="group.name" class="glass rise" :style="{ '--i': gi + 4 }" style="margin-bottom: 16px">
            <div class="card-head">
                <h3>{{ group.title }}</h3>
                <span class="en">{{ group.name }}</span>
            </div>
            <div class="group-body">
                <div v-for="item in group.items" :key="item.name" class="form-row">
                    <label>{{ item.title }}（{{ item.name }}）</label>
                    <input v-model="item.value" class="input" />
                </div>
                <div v-if="!group.items.length" class="empty" style="padding: 20px 0">
                    <svg class="glyph" viewBox="0 0 24 24" width="30" height="30" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="14" rx="2.5" stroke-dasharray="3.2 3.2"/><path d="M9.5 12h5"/></svg>
                    该分组暂无参数
                </div>
            </div>
            <div class="group-foot">
                <span class="cell-sub">参数值一律以字符串存储</span>
                <button v-if="auth('save')" class="btn btn-primary btn-sm" :disabled="savingGroup === group.name" @click="saveGroup(group)">
                    {{ savingGroup === group.name ? '保存中…' : '保存本组' }}
                </button>
                <span v-else class="cell-sub">仅超级管理员可保存</span>
            </div>
        </div>
    </div>
</template>

<script setup lang="ts">
import { reactive, ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { auth } from '/@/utils/common'
import BaInput from '/@/components/baInput/index.vue'
import * as api from '/@/api/backend/nft/setting'
import { THEME_PRESETS, applyScheme, applyNftTheme, applyNftSidebar, applyServerScheme, DEFAULT_THEME, DEFAULT_MODE } from '/@/utils/nft-theme'

defineOptions({ name: 'nft/setting' })

const brand = reactive<{ site_logo: string; site_name: string; site_theme: string; site_bg_mode: string; site_accent: string; kk_icon_shape: string; admin_theme_mode: string; admin_theme_color: string; admin_sidebar_color: string }>({
    site_logo: '',
    site_name: '',
    site_theme: DEFAULT_THEME,
    site_bg_mode: 'light',
    site_accent: '',
    kk_icon_shape: 'squircle',
    admin_theme_mode: DEFAULT_MODE,
    admin_theme_color: DEFAULT_THEME,
    admin_sidebar_color: '',
})
const groups = ref<any[]>([])
const savingBrand = ref(false)
const savingAdmin = ref(false)
const savingClient = ref(false)
const savingGroup = ref('')

const load = async () => {
    const res = await api.index()
    brand.site_logo = res.data.brand.site_logo || ''
    brand.site_name = res.data.brand.site_name || ''
    brand.site_theme = res.data.brand.site_theme || DEFAULT_THEME
    brand.site_bg_mode = res.data.brand.site_bg_mode || 'light'
    brand.site_accent = res.data.brand.site_accent || ''
    brand.kk_icon_shape = res.data.brand.kk_icon_shape || 'squircle'
    brand.admin_theme_mode = res.data.brand.admin_theme_mode || DEFAULT_MODE
    brand.admin_theme_color = res.data.brand.admin_theme_color || DEFAULT_THEME
    brand.admin_sidebar_color = res.data.brand.admin_sidebar_color || ''
    groups.value = res.data.groups || []
    applyScheme(brand.admin_theme_mode, brand.admin_theme_color, brand.admin_sidebar_color, brand.site_theme)
}

/** 切换配色模式：即时预览（不落库），保存后持久生效 */
const switchMode = (mode: string) => {
    brand.admin_theme_mode = mode
    if (mode === 'sync_c') {
        applyScheme('sync_c', '', '', brand.site_theme)
    } else {
        applyScheme('custom', brand.admin_theme_color, brand.admin_sidebar_color, brand.site_theme)
    }
}

/** C 端主题色预览：只改 C 端主色；后台为「同步 C 端」模式时联动预览后台 */
const previewCTheme = (hex: string) => {
    if (/^#[0-9a-fA-F]{6}$/.test(hex)) {
        if (brand.admin_theme_mode === 'sync_c') {
            applyNftTheme(hex)
        }
    }
}
/** 自主配色：页面颜色预览 */
const previewPage = (hex: string) => {
    if (/^#[0-9a-fA-F]{6}$/.test(hex)) {
        applyNftTheme(hex)
    }
}
/** 自主配色：侧边栏颜色预览（空 = 跟随页面） */
const previewSide = (hex: string) => {
    brand.admin_sidebar_color = hex
    if (hex === '' || /^#[0-9a-fA-F]{6}$/.test(hex)) {
        applyNftSidebar(hex)
    }
}

const saveBrand = async () => {
    savingBrand.value = true
    try {
        const res = await api.save({
            data: {
                site_logo: brand.site_logo,
                site_name: brand.site_name,
            },
        })
        if (res.data.site_name) {
            document.title = res.data.site_name
        }
        ElMessage.success('品牌信息已保存')
    } finally {
        savingBrand.value = false
    }
}

/** 保存后台配色：只提交后台三项（模式/页面色/侧边栏色），不影响 C 端 */
const saveAdminTheme = async () => {
    savingAdmin.value = true
    try {
        const res = await api.save({
            data: {
                admin_theme_mode: brand.admin_theme_mode,
                admin_theme_color: brand.admin_theme_color,
                admin_sidebar_color: brand.admin_sidebar_color,
            },
        })
        // 以服务端回写值为准校正本地缓存与 CSS，避免刷新后回退到旧配色
        if (res.data && res.data.admin_theme_mode) {
            applyServerScheme(res.data)
        } else {
            applyScheme(brand.admin_theme_mode, brand.admin_theme_color, brand.admin_sidebar_color, brand.site_theme)
        }
        ElMessage.success('后台配色已保存，仅后台界面生效')
    } finally {
        savingAdmin.value = false
    }
}

/** 保存 C 端配色：只提交 C 端四项，通过配置接口下发给 C 端 */
const saveClientTheme = async () => {
    savingClient.value = true
    try {
        await api.save({
            data: {
                site_theme: brand.site_theme,
                site_bg_mode: brand.site_bg_mode,
                site_accent: brand.site_accent,
                kk_icon_shape: brand.kk_icon_shape,
            },
        })
        // 同步 C 端模式下后台跟随主色：以服务端真值校正缓存，刷新不回退
        if (brand.admin_theme_mode === 'sync_c') {
            const { nftApi } = await import('/@/utils/nft')
            nftApi('nft.Setting', 'theme')
                .then((res) => applyServerScheme(res.data || {}))
                .catch(() => applyScheme('sync_c', '', '', brand.site_theme))
        }
        ElMessage.success('C 端配色已保存，C 端下次拉取配置时生效')
    } finally {
        savingClient.value = false
    }
}

const saveGroup = async (group: any) => {
    const data: Record<string, string> = {}
    for (const item of group.items) {
        data[item.name] = String(item.value ?? '')
    }
    savingGroup.value = group.name
    try {
        await api.save({ data })
        ElMessage.success(`「${group.title}」已保存`)
    } finally {
        savingGroup.value = ''
    }
}

onMounted(() => load())
</script>

<style scoped>
.brand-body {
    display: flex;
    gap: 20px;
    padding: 16px 20px 20px;
    flex-wrap: wrap;
    align-items: flex-start;
}
.brand-logo {
    width: 84px;
    height: 84px;
    border-radius: 16px;
    object-fit: cover;
    border: 1px solid rgba(255, 255, 255, 0.7);
    background: rgba(74, 143, 247, 0.1);
}
.brand-logo-empty {
    width: 84px;
    height: 84px;
    border-radius: 16px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 12px;
    color: var(--ink-muted);
    border: 1px dashed rgba(126, 139, 155, 0.4);
    background: rgba(74, 143, 247, 0.06);
}
.brand-form {
    flex: 1;
    min-width: 220px;
}
.brand-tip {
    font-size: 12px;
    color: var(--ink-muted);
}
.brand-save {
    align-self: flex-end;
}
.theme-body {
    padding: 6px 20px 14px;
}
.theme-dots {
    display: flex;
    gap: 10px;
    align-items: center;
    flex-wrap: wrap;
}
.theme-dot {
    width: 26px;
    height: 26px;
    border-radius: 50%;
    border: 2px solid rgba(255, 255, 255, 0.85);
    box-shadow: 0 2px 8px rgba(31, 59, 104, 0.18);
    cursor: pointer;
    transition: all 0.2s ease;
    padding: 0;
}
.theme-dot:hover {
    transform: scale(1.12);
}
.theme-dot.active {
    border-color: var(--ink);
    transform: scale(1.12);
    box-shadow: 0 2px 10px rgba(31, 59, 104, 0.3);
}
.theme-input {
    width: 120px;
    margin-left: 6px;
    font-family: 'Source Serif Pro', Georgia, serif;
}
.mode-seg {
    display: inline-flex;
    gap: 8px;
    flex-wrap: wrap;
}
.mode-btn {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: 2px;
    padding: 10px 16px;
    border-radius: 12px;
    border: 1.5px solid rgba(126, 139, 155, 0.3);
    background: rgba(255, 255, 255, 0.65);
    cursor: pointer;
    transition: all 0.2s ease;
    text-align: left;
}
.mode-btn b {
    font-size: 13px;
    color: var(--ink);
}
.mode-btn span {
    font-size: 11px;
    color: var(--ink-muted);
}
.mode-btn:hover {
    border-color: rgba(var(--acc-rgb), 0.5);
}
.mode-btn.active {
    border-color: var(--blue);
    background: rgba(var(--acc-rgb), 0.1);
    box-shadow: 0 0 0 3px rgba(var(--acc-rgb), 0.12);
}
.side-follow {
    height: 26px;
    padding: 0 12px;
    border-radius: 999px;
    border: 2px solid rgba(255, 255, 255, 0.85);
    box-shadow: 0 2px 8px rgba(31, 59, 104, 0.18);
    background: linear-gradient(135deg, #d5dbe4, #aeb7c5);
    color: var(--ink-2);
    font-size: 12px;
    cursor: pointer;
    transition: all 0.2s ease;
}
.side-follow:hover {
    transform: scale(1.06);
}
.side-follow.active {
    border-color: var(--ink);
    box-shadow: 0 2px 10px rgba(31, 59, 104, 0.3);
}
.group-body {
    padding: 14px 20px 0;
}
.group-foot {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 10px;
    padding: 12px 20px 18px;
}
</style>
