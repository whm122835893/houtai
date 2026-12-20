import { ref } from 'vue'

/**
 * 数字藏品后台 · 整套风格引擎
 *
 * 与配色引擎（nft-theme.ts）正交：
 *   - 本引擎管「结构」：页面底色、卡片材质、圆角、侧边栏底色、字体气质、阴影
 *   - 配色引擎管「主色」：--blue / --acc-* / --side-*（按钮、激活态、光晕）
 *
 * 三套风格：
 *   default    科技蓝毛玻璃（现状，保持原样）
 *   buildadmin 照搬 BuildAdmin 官方 v2：#eef1f8 浅灰蓝底 / 白侧边栏 / 实心悬浮卡片 / 无毛玻璃
 *   minimal    极简现代：#fbfbfa 暖白 / 细线条 / 大留白 / 低饱和墨色
 *
 * 落地方式：在 <html> 上写 data-admin-style + 一组 --style-* 变量；
 * 结构 CSS（nft-theme.scss）按 data 属性 + 变量渲染，业务页面零改动。
 */

export type AdminStyle = 'default' | 'buildadmin' | 'minimal'

export const ADMIN_STYLES: AdminStyle[] = ['default', 'buildadmin', 'minimal']

export const STYLE_LABELS: Record<AdminStyle, string> = {
    default: '科技蓝（默认）',
    buildadmin: 'BuildAdmin',
    minimal: '极简现代',
}

interface StyleTokens {
    /** 页面主背景（body 的 fixed 底，允许渐变） */
    pageBg: string
    /** 卡片背景：毛玻璃渐变 或 纯色 */
    cardBg: string
    /** 卡片边框 */
    cardBorder: string
    /** 卡片阴影 */
    cardShadow: string
    /** 卡片顶部高光层（毛玻璃有，实心无） */
    cardSheen: string
    /** 圆角 大/中/小 */
    radiusLg: string
    radiusMd: string
    radiusSm: string
    /** 侧边栏背景 */
    sidebarBg: string
    /** 侧边栏品牌分隔线 */
    brandBorder: string
    /** 侧边栏普通文字 */
    navText: string
    /** 侧边栏底部用户条背景 */
    userChipBg: string
    /** 顶栏背景 */
    topbarBg: string
    /** 输入框背景/边框 */
    inputBg: string
    inputBorder: string
    /** 主色是否用于激活态（false=用风格自带的强调色，如墨色/官方蓝） */
    useAccentForActive: boolean
    /** 激活项强调色（undefined=跟随主色 --blue） */
    activeColor?: string
    /** 激活项底色（淡色底，如 buildadmin 的 #ecf5ff / minimal 的 #e9e9e5） */
    activeBg?: string
    /** 字体族覆盖（极简用系统无衬线，去装饰） */
    fontFamily?: string
}

/** 三套结构 token。default 全部留空字符串 = 沿用 nft-theme.scss :root 原值，做到零回归。 */
const TOKENS: Record<AdminStyle, StyleTokens> = {
    default: {
        pageBg: '',
        cardBg: '',
        cardBorder: '',
        cardShadow: '',
        cardSheen: '',
        radiusLg: '',
        radiusMd: '',
        radiusSm: '',
        sidebarBg: '',
        brandBorder: '',
        navText: '',
        userChipBg: '',
        topbarBg: '',
        inputBg: '',
        inputBorder: '',
        useAccentForActive: true,
    },
    buildadmin: {
        pageBg: '#eef1f8',
        cardBg: '#ffffff',
        cardBorder: '1px solid rgba(17,24,39,.06)',
        cardShadow: '0 2px 12px rgba(15,23,42,.06)',
        cardSheen: 'none',
        radiusLg: '8px',
        radiusMd: '6px',
        radiusSm: '4px',
        sidebarBg: '#ffffff',
        brandBorder: '1px solid #f0f2f5',
        navText: '#303133',
        userChipBg: '#f7f9fc',
        topbarBg: '#ffffff',
        inputBg: '#ffffff',
        inputBorder: '1px solid #dcdfe6',
        useAccentForActive: true,
        activeColor: '#3f6ad8',
        activeBg: '#ecf5ff',
        fontFamily: "-apple-system,'PingFang SC','Microsoft YaHei',sans-serif",
    },
    minimal: {
        pageBg: '#fbfbfa',
        cardBg: '#ffffff',
        cardBorder: '1px solid #e8e8e4',
        cardShadow: 'none',
        cardSheen: 'none',
        radiusLg: '6px',
        radiusMd: '5px',
        radiusSm: '4px',
        sidebarBg: '#f4f4f2',
        brandBorder: '1px solid #e4e4e0',
        navText: '#6b6b66',
        userChipBg: '#ecece8',
        topbarBg: '#fbfbfa',
        inputBg: '#ffffff',
        inputBorder: '1px solid #e4e4e0',
        useAccentForActive: false,
        activeColor: '#2f2f2c',
        activeBg: '#e9e9e5',
        fontFamily: "-apple-system,'PingFang SC','Microsoft YaHei',sans-serif",
    },
}

const CACHE_KEY = 'nft-admin-style'

/** 响应式当前风格：侧栏等组件据此切换渲染分支（极简=胶囊 HUD）。响应式由 Vue ref 保证即时切换。 */
export const currentStyle = ref<AdminStyle>((localStorage.getItem(CACHE_KEY) as AdminStyle) || 'default')

export const getCachedStyle = (): AdminStyle => {
    const v = localStorage.getItem(CACHE_KEY) as AdminStyle
    return ADMIN_STYLES.includes(v) ? v : 'default'
}

const setCachedStyle = (s: AdminStyle) => localStorage.setItem(CACHE_KEY, s)

/**
 * 应用整套风格到 documentElement（即时生效，无需刷新）
 * @param style 风格名
 * @param persist 是否写入本地缓存（预览时传 false，保存/启动时传 true）
 */
export function applyAdminStyle(style: AdminStyle, persist = true) {
    const t = TOKENS[style] || TOKENS.default
    const root = document.documentElement
    root.setAttribute('data-admin-style', style)
    currentStyle.value = style

    const V = root.style
    const set = (k: string, v: string) => (v ? V.setProperty(k, v) : V.removeProperty(k))

    set('--style-page-bg', t.pageBg)
    set('--style-card-bg', t.cardBg)
    set('--style-card-border', t.cardBorder)
    set('--style-card-shadow', t.cardShadow)
    set('--style-card-sheen', t.cardSheen)
    set('--style-radius-lg', t.radiusLg)
    set('--style-radius-md', t.radiusMd)
    set('--style-radius-sm', t.radiusSm)
    set('--style-sidebar-bg', t.sidebarBg)
    set('--style-brand-border', t.brandBorder)
    set('--style-nav-text', t.navText)
    set('--style-user-chip-bg', t.userChipBg)
    set('--style-topbar-bg', t.topbarBg)
    set('--style-input-bg', t.inputBg)
    set('--style-input-border', t.inputBorder)
    set('--style-font', t.fontFamily || '')
    set('--style-active-color', t.activeColor || '')
    set('--style-active-bg', t.activeBg || '')

    if (persist) setCachedStyle(style)
}

/** 服务端真值校正：把接口返回的 admin_style 落本地并应用（非法值回退 default） */
export function applyServerStyle(style: string) {
    const s = (ADMIN_STYLES.includes(style as AdminStyle) ? style : 'default') as AdminStyle
    applyAdminStyle(s, true)
    return s
}

/** 启动初始化：先套缓存风格秒开，再由服务端值校正（与配色引擎 initNftTheme 并行调用） */
export function initAdminStyle() {
    applyAdminStyle(getCachedStyle(), false)
}
