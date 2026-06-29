# Feature Specification: 修改应用名称与图标

**Created**: 2026-06-24  
**Status**: Draft  
**Input**: User description: "修改项目应用名称为校园助手，应用图标用自定义图片替换"

## Overview

将 HarmonyOS 应用的显示名称修改为"校园助手"，并将应用图标替换为用户提供的自定义图片。涉及应用级（AppScope）和模块级（entry）的多处资源配置统一更新，确保应用在桌面、启动页、设置页等所有场景下显示一致的名称和图标。

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 应用桌面显示正确名称和图标 (Priority: P1)

用户在设备桌面查看应用图标时，看到图标为用户提供的自定义图片，图标下方显示名称"校园助手"。

**Why this priority**: 这是应用身份的最基本展示，是用户接触应用的第一印象，必须首先保证正确。

**Independent Test**: 可通过在桌面上查找应用图标，确认图标图片和名称文字来独立验证。

**Acceptance Scenarios**:

1. **Given** 应用已安装到设备, **When** 用户在桌面查看应用图标, **Then** 图标为用户提供的自定义图片，下方文字显示"校园助手"
2. **Given** 应用已安装到设备, **When** 用户长按应用图标查看应用信息, **Then** 应用名称显示为"校园助手"

---

### User Story 2 - 应用启动页显示正确图标 (Priority: P2)

用户点击应用图标启动应用时，启动窗口（splash screen）显示正确的自定义图标。

**Why this priority**: 启动页是用户进入应用的第一屏体验，图标不一致会造成困惑。

**Independent Test**: 可通过冷启动应用，观察启动窗口图标来独立验证。

**Acceptance Scenarios**:

1. **Given** 应用未运行, **When** 用户点击应用图标启动应用, **Then** 启动窗口显示自定义图标（而非默认HarmonyOS图标）

---

### User Story 3 - 系统设置中显示正确名称 (Priority: P3)

用户在系统设置 > 应用管理中查看该应用时，应用名称显示为"校园助手"。

**Why this priority**: 系统设置中的名称需要与应用保持一致，保证完整的品牌统一性。

**Independent Test**: 可通过进入系统设置 > 应用管理中查找该应用来独立验证。

**Acceptance Scenarios**:

1. **Given** 应用已安装, **When** 用户进入系统设置 > 应用管理查看该应用, **Then** 应用列表和应用详情页均显示名称"校园助手"

---

### Edge Cases

- 当用户未提供图标文件时，应保留原有默认图标，仅修改名称。
- 中英文本地化环境下，应用名称是否统一显示为"校园助手"还是需要英文翻译？

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 应用级（AppScope）的应用名称 MUST 更新为"校园助手"
- **FR-002**: 模块级（entry）的 EntryAbility 标签 MUST 更新为"校园助手"
- **FR-003**: 中文本地化（zh_CN）的应用名称 MUST 更新为"校园助手"
- **FR-004**: 英文本地化（en_US）的应用名称 MUST 更新为"Campus Assistant"或统一为"校园助手" [NEEDS CLARIFICATION: 英文环境下是否需要翻译为Campus Assistant，还是统一显示中文？]
- **FR-005**: 应用级图标文件（AppScope/resources/base/media/app_icon.png）MUST 替换为用户提供的自定义图片
- **FR-006**: 模块级自适应图标前景层（entry/resources/base/media/foreground.png）MUST 替换为与用户图标一致的前景图
- **FR-007**: 模块级自适应图标背景层（entry/resources/base/media/background.png）MUST 替换为与用户图标匹配的背景色/图
- **FR-008**: 启动窗口图标（startIcon.png）MUST 更新为与自定义图标一致的图片
- **FR-009**: 模块描述（module_desc）MUST 更新为与"校园助手"一致的描述文案

### Key Entities

- **应用名称字符串资源**: 分布在 AppScope 和 entry 两个层级的 string.json 中，需统一修改
- **图标图片资源**: 包括 app_icon.png（应用级）、foreground.png + background.png（自适应图标）、startIcon.png（启动页图标）

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 应用安装后，在桌面图标下方显示的文字为"校园助手"
- **SC-002**: 应用安装后，桌面图标为用户提供的自定义图片
- **SC-003**: 应用冷启动时，启动窗口图标为自定义图标
- **SC-004**: 系统设置 > 应用管理中，应用名称显示为"校园助手"
- **SC-005**: 所有本地化环境下，应用名称一致无矛盾

## Assumptions

- 用户会自行准备好图标文件并放到指定路径（因为模型无法读取图片内容）
- 自适应图标的前景和背景图需要用户根据原图自行裁切适配
- 应用名称在所有语言环境下统一显示为"校园助手"（中文）
- 模块描述更新为"校园助手 - 一站式校园工具"（保持现有风格）

## Open Questions

- 英文本地化环境下，应用名称是显示"Campus Assistant"还是统一显示"校园助手"？
- 用户提供的图标是否需要适配自适应图标格式（前景+背景分离），还是直接使用同一张图片？
- 启动窗口图标是否需要与桌面图标使用相同图片？
