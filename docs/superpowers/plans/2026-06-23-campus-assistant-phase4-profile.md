# 校园助手 Phase 4 个人中心 — 实现计划

**Goal:** 实现个人中心（统计卡片+快捷入口）和关于页面。

**Architecture:** ProfilePage 从三个 ViewModel 加载统计数据，AboutPage 为独立 @Entry 页面。

**Tech Stack:** ArkTS strict mode

---

### Task 1: ProfilePage

**Files:** Create `entry/src/main/ets/pages/ProfilePage.ets`

完整代码：头像区 + 统计卡片(课程/备忘/计时) + 菜单项(课程表设置→ScheduleSettings, 关于→AboutPage)

### Task 2: AboutPage

**Files:** Create `entry/src/main/ets/pages/AboutPage.ets`

完整代码：返回按钮 + 版本信息 + 技术栈说明 + 开发者署名(黄超)

### Task 3: 更新 MainPage + 路由

- MainPage: Tab 5 替换为 ProfilePage
- main_pages.json: 添加 AboutPage

---

## 自审

| 检查项 | 状态 |
|--------|------|
| Spec 覆盖: 头像 ✓ 统计卡片 ✓ 设置入口 ✓ 关于页 ✓ | ✅ |
| 开发者: 黄超 | ✅ |
| 路由: AboutPage | ✅ |
