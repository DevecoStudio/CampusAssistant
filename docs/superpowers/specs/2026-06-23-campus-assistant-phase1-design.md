# 校园助手 APP — Phase 1 设计文档

> 日期: 2026-06-23 | 状态: 待审批

## 概述

将现有天气应用重构为「校园助手」APP 的第一阶段。建立底部 Tab 主框架，实现定位天气模块，其余模块预留占位。

## 技术环境

- **平台:** HarmonyOS API 12 (5.0.0)
- **语言:** ArkTS (strict mode)
- **架构:** 单 HAP，Stage 模型
- **现有基础:** 天气 API 调用、城市选择页面

---

## 一、页面架构

```
MainPage (新建 — 底部 Tab 宿主)
 ├─ Tab 1: WeatherPage (重构自 Index)
 │    ├─ 定位天气主视图
 │    └─ 跳转 → ProvinceChoice → AddCity (复用现有)
 ├─ Tab 2: SchedulePage (占位 — "课程表，敬请期待")
 ├─ Tab 3: MemoPage (占位 — "备忘录，敬请期待")
 ├─ Tab 4: TimerPage (占位 — "自习计时，敬请期待")
 └─ Tab 5: ProfilePage (占位 — "个人中心，敬请期待")
```

**路由注册 (main_pages.json):**
```
pages/MainPage           ← 新入口
pages/ProvinceChoice     ← 保留
pages/AddCity            ← 保留
```

**入口变更:** `EntryAbility` 将 `loadContent` 从 `pages/Index` 改为 `pages/MainPage`。`Index.ets` 重构后删除。

---

## 二、定位权限流程

```
进入天气 Tab
  → 检查 ohos.permission.LOCATION / APPROXIMATELY_LOCATION
    ├─ 已授权 → getCurrentLocation() → 逆地理编码 → 天气 API → 渲染
    ├─ 已拒绝(非首次) → 默认城市天气 + 顶部横幅"无法获取位置，请手动选择城市"
    └─ 未询问 → 系统弹窗
          ├─ 允许 → 同上
          └─ 拒绝 → 默认城市天气 + 横幅
```

- 使用 `@ohos.geoLocationManager` 获取定位
- 使用高德逆地理编码获取城市名和 adcode
- 权限拒绝后用户可点击城市名进入 `ProvinceChoice` 手动选城
- 默认城市：肇庆市 (441200)

**所需权限 (module.json5 新增):**
```json5
"requestPermissions": [
  { "name": "ohos.permission.INTERNET" },           // 已有
  { "name": "ohos.permission.APPROXIMATELY_LOCATION" },
  { "name": "ohos.permission.LOCATION" }
]
```

---

## 三、UI 设计

### 主色调
- 主题色: `#66BB6A` (浅绿)
- 主题色深: `#4CAF50`
- 背景: `#F5F5F5`
- 卡片: `#FFFFFF` 圆角 16vp
- 文字主色: `#333333`
- 文字辅色: `#999999`
- Tab 未选中: `#BDBDBD`

### Tab 图标
| Tab | 图标 | 标签 |
|-----|------|------|
| 天气 | ☁️ | 天气 |
| 课表 | 📅 | 课表 |
| 备忘 | 📝 | 备忘 |
| 计时 | ⏱️ | 计时 |
| 我的 | 👤 | 我的 |

选中态主题色，未选中态灰色。

### 天气页布局

```
┌──────────────────────────┐
│  📍 [城市名 ▼]   (点击进选择) │  ← 顶部栏
├──────────────────────────┤
│                          │
│      ☀️  32°C           │  ← 大天气图标 + 温度
│    晴  东风3级           │  ← 天气描述
│                          │
│  ┌────────────────────┐  │
│  │ 06/23 06/24 06/25  │  │  ← 横向近期预报
│  │  ☀️    ⛅    🌧️   │  │
│  │ 32/25 30/24 28/22  │  │
│  └────────────────────┘  │
│                          │
│  ┌────────────────────┐  │
│  │ 🕐 当前时间  14:30  │  │  ← 信息卡片
│  │ 💧 湿度      65%   │  │
│  │ 🌬️ 风力      3级   │  │
│  └────────────────────┘  │
│                          │
├──────────────────────────┤
│ ☁️天气 📅课表 📝备忘 ⏱️计时 👤我的│  ← 底部 Tab
└──────────────────────────┘
```

### 占位页
占位 Tab 显示居中的图标 + "XXX，敬请期待" 文字，风格统一。

---

## 四、数据流

```
WeatherPage
  ├─ onPageShow / aboutToAppear
  │    ├─ checkLocationPermission()
  │    ├─ 有权限 → getLocation() → reverseGeocode() → getWeather()
  │    └─ 无权限 → getWeather(defaultCity)
  │
  ├─ @State weatherData: WeatherDisplayModel
  ├─ @State currentCity: string
  └─ @State locationGranted: boolean
```

### 新增 Model

```typescript
class WeatherDisplayModel {
  city: string
  temperature: number
  weather: string        // 天气描述如 "晴"
  windDirection: string
  windPower: string
  humidity: number
  reportTime: string
  dailyForecasts: DailyCast[]
}

class DailyCast {
  date: string
  dayWeather: string
  nightWeather: string
  dayTemp: number
  nightTemp: number
}
```

---

## 五、文件清单

| 操作 | 文件 | 说明 |
|------|------|------|
| **新建** | `pages/MainPage.ets` | 底部 Tab 宿主 |
| **新建** | `pages/WeatherPage.ets` | 天气 Tab 内容 |
| **新建** | `pages/PlaceholderPage.ets` | 占位页通用组件 |
| **新建** | `viewmodel/LocationUtil.ets` | 定位+逆地理编码 |
| **新建** | `viewmodel/WeatherDisplayModel.ets` | 展示层数据模型 |
| **修改** | `module.json5` | 新增定位权限 |
| **修改** | `main_pages.json` | 更新路由 |
| **修改** | `EntryAbility.ets` | 入口改为 MainPage |
| **修改** | `getWeatherUtil.ets` | 新增逆地理→天气方法 |
| **保留** | `pages/ProvinceChoice.ets` | 省份选择 |
| **保留** | `pages/AddCity.ets` | 城市选择 |
| **保留** | `view/cityView.ets` | 天气详情视图 |
| **删除** | `pages/Index.ets` | 被 WeatherPage 替代 |

---

## 六、非功能性

- **权限被拒后不可用:** 功能降级而非崩溃，显示默认城市并提供手动切换入口
- **网络失败:** 显示错误提示 + 重试按钮
- **定位超时:** 5 秒超时后回退到默认城市
- **现有城市选择流程复用:** ProvinceChoice → AddCity 逻辑不变

---

## Spec 自审

- [x] 无 TBD / TODO 残留
- [x] 路由注册与文件操作一致
- [x] 权限流程覆盖同意/拒绝/已拒绝三种状态
- [x] 降级行为已明确（默认城市、占位页）
- [x] 文件清单无遗漏
