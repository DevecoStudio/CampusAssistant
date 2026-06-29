# Implementation Plan: 修改应用名称与图标

**Input**: Feature specification from `spec/rename-app-icon/spec.md`

## Summary

将应用显示名称统一修改为"校园助手"，并将应用图标替换为用户自定义图片。核心工作是对分布在 AppScope 和 entry 两个层级的字符串资源和图标图片资源进行统一更新，同时确保自适应图标（layered-image）配置符合 HarmonyOS 图标规范（前景+背景分离，1024×1024px PNG格式）。

## Technical Context

**Language/Version**: ArkTS (HarmonyOS SDK 5.0.0(12))  
**Primary Dependencies**: HarmonyOS Stage Model, ArkUI 声明式框架  
**Storage**: 本地资源文件（string.json, PNG图片）  
**Testing**: 构建验证 + 设备桌面/启动页/设置页 UI 验证  
**Target Platform**: HarmonyOS (手机/平板)  
**Project Type**: 移动应用 (entry module)  
**Performance Goals**: N/A（资源配置修改，无性能影响）  
**Constraints**: 图标必须为 1024×1024px PNG；前景图需透明通道，背景图必须不透明；app.json5 与 module.json5 配置需同步  
**Scale/Scope**: 4个 string.json 文件 + 4个图标资源文件 + 2个配置文件

## Project Structure

### Documentation (this feature)

```text
spec/rename-app-icon/
├── spec.md              # 需求规格
├── plan.md              # 本文件 - 实施计划
└── tasks.md             # 任务分解（Phase 3 生成）
```

### Source Code (repository root)

```text
D:\MyApplication3\
├── AppScope/
│   ├── app.json5                              # 应用级配置（icon, label 引用）
│   └── resources/
│       └── base/
│           ├── element/
│           │   └── string.json                # [修改] app_name → "校园助手"（已正确）
│           └── media/
│               ├── app_icon.png               # [替换] 应用级图标
│               └── app_icon_backup.png         # 备份图标
├── entry/
│   ├── src/main/
│   │   ├── module.json5                       # [修改] Ability icon 引用方式
│   │   └── resources/
│   │       ├── base/
│   │       │   ├── element/
│   │       │   │   └── string.json            # [修改] EntryAbility_label, module_desc
│   │       │   └── media/
│   │       │       ├── foreground.png         # [替换] 自适应图标前景层
│   │       │       ├── background.png         # [替换] 自适应图标背景层
│   │       │       ├── startIcon.png          # [替换] 启动窗口图标
│   │       │       └── layered_image.json     # [保留] 自适应图标定义
│   │       ├── en_US/
│   │       │   └── element/
│   │       │       └── string.json            # [修改] 英文本地化字符串
│   │       └── zh_CN/
│   │           └── element/
│   │               └── string.json            # [修改] 中文本地化字符串
```

**Structure Decision**: 直接修改现有项目资源文件结构，不新增目录或文件（图标文件为替换操作）。

## Complexity Tracking

无 Constitution Check 违规，此表不适用。

## Research & Decisions

### Decision 1: 应用级图标引用方式
- **Decision**: 将 `app.json5` 中的 `icon` 从 `$media:app_icon` 改为 `$media:layered_image`，使用自适应图标
- **Rationale**: HarmonyOS 规范要求应用图标必须为分层资源（前景+背景），直接使用 `app_icon.png` 不符合自适应图标规范。参考知识库文档，标准配置应引用 `$media:layered_image`
- **Alternatives considered**: 保留 `$media:app_icon` 引用（不符合 HarmonyOS 分层图标规范）

### Decision 2: module.json5 图标引用同步
- **Decision**: 将 `module.json5` 中 EntryAbility 的 `icon` 从 `$media:layered_image` 保留不变，`startWindowIcon` 也引用 `$media:layered_image`
- **Rationale**: module.json5 已正确引用 `$media:layered_image`，但 `startWindowIcon` 当前引用 `$media:startIcon`，需统一为分层图标引用以保持一致性
- **Alternatives considered**: 启动窗口保留独立 startIcon（可能导致图标风格不一致）

### Decision 3: 英文本地化字符串处理
- **Decision**: en_US 的 `EntryAbility_label` 更新为 "Campus Assistant"，module_desc 更新为 "Campus Assistant - All-in-one Campus Tool"
- **Rationale**: 英文环境下显示英文名称更符合用户习惯
- **Alternatives considered**: 统一显示中文（英文用户可能无法理解）

### Decision 4: 图标替换策略（用户无法自动提供图片）
- **Decision**: 由于模型无法读取用户提供的图片，实施时将：1) 标记所有需替换的图标文件路径；2) 在代码中添加注释说明需替换的文件；3) 保留现有图标文件不删除，由用户手动替换
- **Rationale**: 无法生成或处理图片文件，必须由用户手动操作
- **Alternatives considered**: 无（技术限制）

### Decision 5: 自适应图标前景/背景处理
- **Decision**: 用户需要自行准备 1024×1024px 的前景图（PNG，透明通道）和背景图（PNG，不透明纯色）。在任务中明确告知用户要求
- **Rationale**: HarmonyOS 规范要求前景图核心区域保留、非核心区域100%透明；背景图必须不透明纯色，无透明像素、无圆角
- **Alternatives considered**: 使用同一张图片同时作为前景和背景（会导致显示异常）

## Data Model

### 字符串资源映射

| 资源层级 | 文件路径 | 资源名称 | 当前值 | 目标值 |
|---------|---------|---------|-------|-------|
| AppScope | `AppScope/resources/base/element/string.json` | app_name | "校园助手" | "校园助手" ✅（已正确） |
| entry/base | `entry/src/main/resources/base/element/string.json` | EntryAbility_label | "校园助手" | "校园助手" ✅（已正确） |
| entry/base | `entry/src/main/resources/base/element/string.json` | module_desc | "校园助手 - 一站式校园工具" | "校园助手 - 一站式校园工具" ✅（已正确） |
| entry/en_US | `entry/src/main/resources/en_US/element/string.json` | EntryAbility_label | "label" | "Campus Assistant" ❌ |
| entry/en_US | `entry/src/main/resources/en_US/element/string.json` | module_desc | "module description" | "Campus Assistant - All-in-one Campus Tool" ❌ |
| entry/zh_CN | `entry/src/main/resources/zh_CN/element/string.json` | EntryAbility_label | "label" | "校园助手" ❌ |
| entry/zh_CN | `entry/src/main/resources/zh_CN/element/string.json` | module_desc | "模块描述" | "校园助手 - 一站式校园工具" ❌ |

### 图标资源映射

| 资源层级 | 文件路径 | 用途 | 需替换 |
|---------|---------|------|-------|
| AppScope | `AppScope/resources/base/media/app_icon.png` | 应用级图标 | ✅ 用户手动替换 |
| entry | `entry/src/main/resources/base/media/foreground.png` | 自适应图标前景层 | ✅ 用户手动替换 |
| entry | `entry/src/main/resources/base/media/background.png` | 自适应图标背景层 | ✅ 用户手动替换 |
| entry | `entry/src/main/resources/base/media/startIcon.png` | 启动窗口图标 | ✅ 用户手动替换 |

### 配置文件修改映射

| 文件路径 | 字段 | 当前值 | 目标值 |
|---------|------|-------|-------|
| `AppScope/app.json5` | app.icon | "$media:app_icon" | "$media:layered_image" |
| `entry/src/main/module.json5` | abilities[0].startWindowIcon | "$media:startIcon" | "$media:layered_image" |

## Contracts & Interfaces

此特性为纯资源文件修改，无新增接口或API变更，本节不适用。
