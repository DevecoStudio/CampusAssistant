# Tasks: 修改应用名称与图标

**Input**: Design documents from `spec/rename-app-icon/`
**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: 未请求测试任务，不包含。

**Organization**: 任务按用户故事分组，确保每个故事可独立实施和测试。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 可并行执行（不同文件，无依赖）
- **[Story]**: 任务所属用户故事（US1, US2, US3）
- 描述中包含确切文件路径

## Path Conventions

- 项目根目录: `D:\MyApplication3\`
- AppScope: `AppScope/`
- Entry模块: `entry/src/main/`

---

## Phase 1: Setup (共享基础设施)

**Purpose**: 确认项目现状，验证现有配置文件内容

- [X] T001 读取并确认 AppScope/app.json5 当前配置内容，验证 icon 和 label 引用
- [X] T002 [P] 读取并确认 entry/src/main/module.json5 当前配置内容，验证 ability icon 和 startWindowIcon 引用
- [X] T003 [P] 读取并确认所有 string.json 文件当前内容（base/en_US/zh_CN 三个层级）

---

## Phase 2: Foundational (阻塞性前置条件)

**Purpose**: 修改应用级和模块级配置文件中的图标引用方式，确保引用正确的自适应图标资源

**⚠️ 关键**: 此阶段必须在任何用户故事实施前完成，因为配置文件的正确引用是后续修改生效的前提

- [X] T004 修改 AppScope/app.json5 中 icon 字段从 "$media:app_icon" 改为 "$media:layered_image" in `AppScope/app.json5`
- [X] T005 修改 entry/src/main/module.json5 中 EntryAbility 的 startWindowIcon 字段从 "$media:startIcon" 改为 "$media:layered_image" in `entry/src/main/module.json5`

**Checkpoint**: 配置文件引用方式已统一为自适应图标，后续字符串和图片修改才能正确生效

---

## Phase 3: User Story 1 - 应用桌面显示正确名称和图标 (Priority: P1) 🎯 MVP

**Goal**: 用户在设备桌面看到自定义图标，图标下方显示"校园助手"

**Independent Test**: 在桌面查找应用图标，确认图标图片和名称文字

### Implementation for User Story 1

- [X] T006 [P] [US1] 更新 en_US 本地化字符串: EntryAbility_label 改为 "Campus Assistant", module_desc 改为 "Campus Assistant - All-in-one Campus Tool" in `entry/src/main/resources/en_US/element/string.json`
- [X] T007 [P] [US1] 更新 zh_CN 本地化字符串: EntryAbility_label 改为 "校园助手", module_desc 改为 "校园助手 - 一站式校园工具" in `entry/src/main/resources/zh_CN/element/string.json`
- [ ] T008 [US1] 在 AppScope/resources/base/media/ 目录下放置用户自定义的 app_icon.png 图标文件（需用户手动操作：将 1024×1024px PNG 图片替换到 `AppScope/resources/base/media/app_icon.png`）
- [ ] T009 [US1] 在 entry/src/main/resources/base/media/ 目录下放置自适应图标前景层 foreground.png（需用户手动操作：将 1024×1024px PNG 透明通道前景图替换到 `entry/src/main/resources/base/media/foreground.png`）
- [ ] T010 [P] [US1] 在 entry/src/main/resources/base/media/ 目录下放置自适应图标背景层 background.png（需用户手动操作：将 1024×1024px PNG 不透明纯色背景图替换到 `entry/src/main/resources/base/media/background.png`）

**Checkpoint**: 桌面应显示自定义图标和"校园助手"名称

---

## Phase 4: User Story 2 - 应用启动页显示正确图标 (Priority: P2)

**Goal**: 应用冷启动时，启动窗口显示自定义图标

**Independent Test**: 冷启动应用，观察启动窗口图标

### Implementation for User Story 2

- [ ] T011 [US2] 更新启动窗口图标 startIcon.png（需用户手动操作：将 1024×1024px PNG 图片替换到 `entry/src/main/resources/base/media/startIcon.png`）

**Checkpoint**: 冷启动应用时启动窗口应显示自定义图标

---

## Phase 5: User Story 3 - 系统设置中显示正确名称 (Priority: P3)

**Goal**: 系统设置 > 应用管理中显示"校园助手"

**Independent Test**: 进入系统设置 > 应用管理查看应用名称

### Implementation for User Story 3

- [X] T012 [US3] 确认 AppScope/resources/base/element/string.json 中 app_name 值为"校园助手"（验证无需修改）in `AppScope/resources/base/element/string.json`

**Checkpoint**: 系统设置中应用名称应为"校园助手"

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: 跨故事的改进和一致性检查

- [X] T013 [P] 确认 entry/src/main/resources/base/element/string.json 中所有字符串值与"校园助手"品牌一致 in `entry/src/main/resources/base/element/string.json`
- [X] T014 [P] 确认 layered_image.json 自适应图标定义正确引用 foreground 和 background in `entry/src/main/resources/base/media/layered_image.json`
- [ ] T015 确认所有4个图标文件路径存在且用户已替换（提醒用户检查: app_icon.png, foreground.png, background.png, startIcon.png）

---

## Phase 7: Verification

<!-- verification_scope: build-only -->

**Purpose**: 构建并部署应用，验证编译通过和应用可安装运行

- [X] T016 构建项目并修复任何编译错误（调用 build_project；迭代修复→构建直到成功）
- [X] T017 部署应用到设备/模拟器（调用 start_app）

---

## 📊 Dependency Graph

```mermaid
graph TD
    T001 --> T004
    T002 --> T005
    T003 --> T006
    T003 --> T007
    T004 --> T008
    T004 --> T009
    T004 --> T010
    T005 --> T011
    T006 --> T013
    T007 --> T013
    T008 --> T015
    T009 --> T014
    T009 --> T015
    T010 --> T014
    T010 --> T015
    T011 --> T015
    T012 --> T013
    T013 --> T016
    T014 --> T016
    T015 --> T016
    T016 --> T017
```

## ⚡ Parallel Execution Guide

| Phase | Tasks | Required Files | Execution Notes |
|-------|-------|---------------|----------------|
| Setup | T001, T002, T003 | app.json5, module.json5, string.json×3 | T001/T002/T003 可完全并行 |
| Foundational | T004, T005 | app.json5, module.json5 | T004/T005 可并行（不同文件） |
| US1 | T006, T007 | en_US/string.json, zh_CN/string.json | T006/T007 可并行（不同文件） |
| US1 | T009, T010 | foreground.png, background.png | T009/T010 可并行（不同文件，但都需用户操作） |
| Polish | T013, T014 | string.json, layered_image.json | T013/T014 可并行（不同文件） |

## Implementation Strategy

### MVP First (User Story 1 Only)

1. 完成 Phase 1: Setup（确认现有配置）
2. 完成 Phase 2: Foundational（修改图标引用方式）
3. 完成 Phase 3: User Story 1（字符串更新 + 图标替换）
4. **暂停验证**: 独立测试 User Story 1

### Incremental Delivery

1. Setup + Foundational → 配置就绪
2. User Story 1 → 独立测试 → 桌面显示正确（MVP!）
3. User Story 2 → 独立测试 → 启动页图标正确
4. User Story 3 → 独立测试 → 设置页名称正确
5. Polish → 一致性检查

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: 无依赖 - 立即开始
- **Foundational (Phase 2)**: 依赖 Setup 完成 - 阻塞所有用户故事
- **User Stories (Phase 3-5)**: 均依赖 Foundational 完成
  - US1/US2/US3 可按优先级顺序执行（P1 → P2 → P3）
- **Polish (Phase 6)**: 依赖所有用户故事完成
- **Verification (Phase 7)**: 依赖 Polish 完成

### User Story Dependencies

- **User Story 1 (P1)**: Foundational 完成后即可开始 - 无其他故事依赖
- **User Story 2 (P2)**: Foundational 完成后即可开始 - 与 US1 独立
- **User Story 3 (P3)**: 无代码修改依赖 - 可与 US1/US2 并行验证

### Within Each User Story

- 字符串修改先于图标替换（配置引用需先正确）
- 图标文件替换为用户手动操作，不影响其他任务

---

## Notes

- [P] 任务 = 不同文件，无依赖
- T008/T009/T010/T011 为用户手动操作任务，模型无法替换图片文件
- 图标文件要求: 1024×1024px PNG，前景图需透明通道，背景图不透明纯色
- 每个用户故事应可独立完成和测试
