# 校园助手 APP — Phase 4 个人中心 设计文档

> 日期: 2026-06-23 | 状态: 待审批

## 概述

将 Tab 5「我的」从占位页替换为个人中心。展示头像昵称、各模块数据统计、快捷设置入口和关于页面。

## 技术环境

- **平台:** HarmonyOS API 12 (5.0.0)
- **语言:** ArkTS (strict mode)
- **数据源:** ScheduleViewModel / MemoViewModel / TimerViewModel 提供统计数据

---

## 一、页面架构

```
MainPage
 └─ Tab 5: ProfilePage (替代 PlaceholderPage)
      ├─ 头像 + 昵称
      ├─ 数据统计卡片（课程数/备忘数/计时次数）
      ├─ 快捷入口 → ScheduleSettings / AboutPage
      └─ 关于入口 → router → AboutPage
```

### 路由

```
main_pages.json: [MainPage, ProvinceChoice, AddCity, ScheduleSettings, AboutPage]
```

---

## 二、UI 设计

### ProfilePage

```
┌──────────────────────────────────┐
│  👤 我的                          │
├──────────────────────────────────┤
│      ┌────┐                       │
│      │ 🧑 │  校园助手用户           │  ← 头像占位 + 昵称
│      └────┘                       │
├──────────────────────────────────┤
│  ┌────────┬────────┬────────┐    │
│  │  📅    │  📝    │  ⏱️    │    │  ← 统计卡片
│  │  3门   │  5条   │ 12次   │    │
│  │ 课程   │ 备忘   │ 计时   │    │
│  └────────┴────────┴────────┘    │
├──────────────────────────────────┤
│  ⚙️  课程表设置                    │  → ScheduleSettings
│  📋  关于校园助手                  │  → AboutPage
├──────────────────────────────────┤
│  ☁️ 📅 📝 ⏱️ 👤                    │
└──────────────────────────────────┘
```

- 头像圆形占位（80vp，浅绿背景 + emoji）
- 统计卡片白色圆角，三列等宽
- 菜单项：左图标 + 文字 + 右箭头

### AboutPage

```
┌──────────────────────────────────┐
│  ← 返回    关于校园助手            │
├──────────────────────────────────┤
│          🎓                       │
│      校园助手 v1.0.0              │
│  专为大学生打造的一站式校园工具     │
├──────────────────────────────────┤
│  📱 基于 HarmonyOS API 12         │
│  🛠️ 使用 ArkTS + RelationalStore  │
│  🌤️ 天气数据来自 高德开放平台      │
├──────────────────────────────────┤
│  开发者：黄超                      │
│  感谢所有用户的支持 ❤️             │
└──────────────────────────────────┘
```

---

## 三、数据统计

从各 ViewModel 加载实时统计数据：

```typescript
@State courseCount: number = 0;
@State memoCount: number = 0;
@State timerCount: number = 0;

async loadStats() {
  let courses = await scheduleViewModel.loadCourses();
  this.courseCount = courses.length;
  let memos = await memoViewModel.loadAll();
  this.memoCount = memos.length;
  let timers = await timerViewModel.loadRecent(100);
  this.timerCount = timers.length;
}
```

---

## 四、文件清单

| 操作 | 文件 | 职责 |
|------|------|------|
| **新建** | `pages/ProfilePage.ets` | 个人中心主页 |
| **新建** | `pages/AboutPage.ets` | 关于页面 |
| **修改** | `pages/MainPage.ets` | Tab 5 替换为 ProfilePage |
| **修改** | `resources/base/profile/main_pages.json` | 添加 AboutPage 路由 |

---

## Spec 自审

- [x] 无 TBD/TODO
- [x] 开发者姓名确认：黄超
- [x] 路由表更新涵盖 AboutPage
- [x] 统计数据来源明确
- [x] ArkTS strict: build() 无 let 赋值
