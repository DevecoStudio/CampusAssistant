# 校园助手 APP — Phase 2 课程表设计文档

> 日期: 2026-06-23 | 状态: 待审批

## 概述

在 Phase 1 主框架基础上，将 Tab 2 "课表" 从占位页替换为完整的课程表功能。支持周视图表格展示、添加/编辑/删除课程、自定义天数和节次。

## 技术环境

- **平台:** HarmonyOS API 12 (5.0.0)
- **语言:** ArkTS (strict mode)
- **存储:** RelationalStore (SQLite)
- **架构:** MVVM — ViewModel 层封装数据操作

---

## 一、数据模型

### 课程表 (courses)

| 字段 | 类型 | 说明 |
|------|------|------|
| id | number (PK, AUTO) | 自增主键 |
| name | string | 课程名称 |
| location | string | 上课地点 |
| teacher | string | 授课教师 |
| startPeriod | number | 开始节次 (1-based) |
| endPeriod | number | 结束节次 |
| dayOfWeek | number | 周几 (1=周一 ~ 7=周日) |
| color | string | 课程标签色 (8色循环) |

### 配置 (schedule_config)

| 字段 | 类型 | 默认值 |
|------|------|--------|
| configKey | string (PK) | 配置键 |
| configValue | number | 配置值 |

默认配置:
- `daysPerWeek` = 5 (周一~周五)
- `periodsPerDay` = 10

### 预设颜色

```
#FF6B6B (红) #4ECDC4 (青) #45B7D1 (蓝) #96CEB4 (绿)
#FFEAA7 (黄) #DDA0DD (紫) #FF8C69 (橙) #87CEEB (天蓝)
```

新建课程时按顺序循环分配下一个颜色。

---

## 二、页面架构

```
MainPage
 └─ Tab 2: SchedulePage (替代 PlaceholderPage)
      ├─ 周视图表格（主视图，点击课程/空白格操作）
      ├─ 添加/编辑弹窗 (CustomDialog)
      └─ 设置入口 → router → ScheduleSettings 页面
```

### 路由

```
main_pages.json: [MainPage, ProvinceChoice, AddCity, ScheduleSettings]
```

### 新增文件

| 操作 | 文件 | 职责 |
|------|------|------|
| 新建 | `pages/SchedulePage.ets` | 课程表主页，周视图表格渲染 |
| 新建 | `pages/ScheduleSettings.ets` | 天数/节次配置页面 |
| 新建 | `viewmodel/ScheduleViewModel.ets` | RelationalStore 管理 + 课程 CRUD |

### 修改文件

| 操作 | 文件 | 说明 |
|------|------|------|
| 修改 | `pages/MainPage.ets` | Tab 2 从 PlaceholderPage 改为 SchedulePage |
| 修改 | `resources/base/profile/main_pages.json` | 添加 ScheduleSettings 路由 |

---

## 三、周视图布局

```
┌──────────────────────────────────────────────┐
│  📅 课程表          [配置] [+添加]            │
├──────┬────────┬────────┬────────┬────────┬───┤
│      │  周一  │  周二  │  ...   │  周五  │    │  ← 滚动表头
├──────┼────────┼────────┼────────┼────────┼───┤
│ 1-2  │ 高数   │ 大物   │        │ 高数   │    │  ← 每行=两节
├──────┼────────┼────────┼────────┼────────┼───┤
│ 3-4  │        │ 英语   │ 线代   │        │    │
├──────┼────────┼────────┼────────┼────────┼───┤
│ ...  │        │        │        │        │    │
```

- 节次按2节一组显示（1-2, 3-4, 5-6, ...）
- 课程块为彩色圆角矩形，含课程名+地点
- 点击课程块 → CustomDialog 弹出编辑/删除
- 点击空白格 → CustomDialog 弹出添加
- 内容可上下滚动（总节数 > 屏幕高度时）

---

## 四、交互流程

### 添加课程

```
点击空白格
  → CustomDialog 弹出
    → 课程名 (TextInput)
    → 上课地点 (TextInput)
    → 授课教师 (TextInput)
    → 开始节次 (选择器, 1~periodsPerDay)
    → 结束节次 (选择器, startPeriod~periodsPerDay)
    → 选择星期 (Toggle 按钮组, 周一~周五)
    → [确定] → ViewModel.insertCourse() → 刷新表格
    → [取消] → 关闭弹窗
```

### 编辑课程

```
点击课程块
  → CustomDialog 弹出（带已有数据）
    → 修改字段
    → [保存] → ViewModel.updateCourse()
    → [删除] → AlertDialog 确认 → ViewModel.deleteCourse()
```

### 设置（ScheduleSettings 页面）

```
天数选择: 5天/6天/7天 (RadioGroup)
节数选择: 8节/10节/12节 (RadioGroup)
[保存] → ViewModel.updateConfig() → 返回 → 刷新表格
```

---

## 五、数据流

```
SchedulePage
  ├─ aboutToAppear
  │    ├─ ViewModel.initDatabase()     // 建表
  │    ├─ ViewModel.loadConfig()       // 读取配置
  │    ├─ ViewModel.loadCourses()      // 读取所有课程
  │    └─ @State courses: Course[]      // 绑定渲染
  │
  ├─ 添加/编辑弹窗
  │    └─ ViewModel.insert/update/delete → loadCourses()
  │
  └─ 设置页面
       └─ ViewModel.updateConfig → 返回后 loadConfig() + 刷新
```

### ViewModel 方法签名

```typescript
class ScheduleViewModel {
  initDatabase(): Promise<void>
  loadConfig(): Promise<ScheduleConfig>
  updateConfig(config: ScheduleConfig): Promise<void>
  loadCourses(): Promise<Course[]>
  insertCourse(course: Course): Promise<void>
  updateCourse(course: Course): Promise<void>
  deleteCourse(id: number): Promise<void>
  getNextColor(): string
}
```

---

## 六、错误处理

- **数据库初始化失败:** 重试按钮 + 错误提示
- **课程数据为空:** 显示空状态 "📅 还没有课程，点击空白格添加吧~"
- **节次冲突:** 不强制检测冲突，允许同一时间槽添加多门课（如单双周）
- **设置变更:** 减小天数/节数时，超出范围的课程保留但隐藏（不删除）

---

## Spec 自审

- [x] 无 TBD/TODO
- [x] 数据模型字段与 UI 交互一致
- [x] 路由表更新涵盖 ScheduleSettings
- [x] 数据持久化方案明确（RelationalStore）
- [x] 交互流程覆盖增/删/改/查四种操作
- [x] 降级行为明确（空状态、配置变更、冲突处理）
