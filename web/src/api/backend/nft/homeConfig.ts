/**
 * 平台品牌配置（公开接口，登录页/后台侧边栏共用）
 * 数据源与 C 端一致：setting 表 brand 组
 */
import createAxios from '/@/utils/axios'

export const homeConfigUrl = '/api/NftHome/config'

/**
 * 获取品牌 Logo（完整 URL，未配置时为空串）
 */
export function getBrandLogo(): Promise<string> {
    return createAxios({ url: homeConfigUrl, method: 'get' }).then((res) => res.data.brand?.logo || '')
}
