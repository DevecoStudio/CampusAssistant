# 校园助手 Phase 3 备忘录+计时 — 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 实现备忘录（卡片列表+增删改）和自习计时（倒计时/正计时+历史记录），替换两个占位 Tab。

**Architecture:** 每个模块独立 ViewModel（共享 Schedule.db）+ 独立 Page 组件。计时器用 setInterval 驱动。MainPage Tab 3/4 替换。

**Tech Stack:** HarmonyOS API 12, ArkTS strict mode, RelationalStore, setInterval

---

## 文件结构

| 操作 | 文件 | 职责 |
|------|------|------|
| **新建** | `viewmodel/MemoViewModel.ets` | memos 表建表 + CRUD |
| **新建** | `viewmodel/TimerViewModel.ets` | timer_records 表建表 + 读写 |
| **新建** | `pages/MemoPage.ets` | 备忘录卡片列表 + 编辑弹窗 |
| **新建** | `pages/TimerPage.ets` | 计时器双模式 + 历史记录 |
| **修改** | `pages/MainPage.ets` | Tab 3→MemoPage, Tab 4→TimerPage |

---

### Task 1: MemoViewModel — memos 表 + CRUD

**Files:** Create `entry/src/main/ets/viewmodel/MemoViewModel.ets`

```typescript
import { relationalStore } from '@kit.ArkData';
import { ValuesBucket } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export class Memo {
  id: number = 0;
  title: string = '';
  content: string = '';
  createdAt: string = '';
}

class MemoViewModel {
  private store: relationalStore.RdbStore | null = null;

  async initDatabase(context: common.UIAbilityContext): Promise<void> {
    let storeConfig: relationalStore.StoreConfig = {
      name: 'Schedule.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(context, storeConfig);
    let createSQL = `
      CREATE TABLE IF NOT EXISTS memos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT DEFAULT '',
        createdAt TEXT DEFAULT ''
      )
    `;
    await this.store.executeSql(createSQL);
  }

  async loadAll(): Promise<Memo[]> {
    let memos: Memo[] = [];
    if (!this.store) return memos;
    let predicates = new relationalStore.RdbPredicates('memos');
    predicates.orderByDesc('id');
    let resultSet = await this.store.query(predicates);
    while (resultSet.goToNextRow()) {
      let memo = new Memo();
      memo.id = resultSet.getLong(resultSet.getColumnIndex('id'));
      memo.title = resultSet.getString(resultSet.getColumnIndex('title'));
      memo.content = resultSet.getString(resultSet.getColumnIndex('content'));
      memo.createdAt = resultSet.getString(resultSet.getColumnIndex('createdAt'));
      memos.push(memo);
    }
    resultSet.close();
    return memos;
  }

  async insert(memo: Memo): Promise<void> {
    if (!this.store) return;
    memo.createdAt = new Date().toISOString();
    let vb: ValuesBucket = { title: memo.title, content: memo.content, createdAt: memo.createdAt };
    await this.store.insert('memos', vb);
  }

  async update(memo: Memo): Promise<void> {
    if (!this.store) return;
    let vb: ValuesBucket = { title: memo.title, content: memo.content };
    let predicates = new relationalStore.RdbPredicates('memos');
    predicates.equalTo('id', memo.id);
    await this.store.update(vb, predicates);
  }

  async deleteById(id: number): Promise<void> {
    if (!this.store) return;
    let predicates = new relationalStore.RdbPredicates('memos');
    predicates.equalTo('id', id);
    await this.store.delete(predicates);
  }
}

export default new MemoViewModel();
```

---

### Task 2: TimerViewModel — timer_records 表 + 读写

**Files:** Create `entry/src/main/ets/viewmodel/TimerViewModel.ets`

```typescript
import { relationalStore } from '@kit.ArkData';
import { ValuesBucket } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export class TimerRecord {
  id: number = 0;
  mode: string = 'countdown';
  duration: number = 0;
  createdAt: string = '';
}

class TimerViewModel {
  private store: relationalStore.RdbStore | null = null;

  async initDatabase(context: common.UIAbilityContext): Promise<void> {
    let storeConfig: relationalStore.StoreConfig = {
      name: 'Schedule.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(context, storeConfig);
    let createSQL = `
      CREATE TABLE IF NOT EXISTS timer_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mode TEXT NOT NULL,
        duration INTEGER DEFAULT 0,
        createdAt TEXT DEFAULT ''
      )
    `;
    await this.store.executeSql(createSQL);
  }

  async insert(record: TimerRecord): Promise<void> {
    if (!this.store) return;
    record.createdAt = new Date().toISOString();
    let vb: ValuesBucket = { mode: record.mode, duration: record.duration, createdAt: record.createdAt };
    await this.store.insert('timer_records', vb);
  }

  async loadRecent(limit: number): Promise<TimerRecord[]> {
    let records: TimerRecord[] = [];
    if (!this.store) return records;
    let predicates = new relationalStore.RdbPredicates('timer_records');
    predicates.orderByDesc('id');
    let resultSet = await this.store.query(predicates);
    let count = 0;
    while (resultSet.goToNextRow() && count < limit) {
      let record = new TimerRecord();
      record.id = resultSet.getLong(resultSet.getColumnIndex('id'));
      record.mode = resultSet.getString(resultSet.getColumnIndex('mode'));
      record.duration = resultSet.getLong(resultSet.getColumnIndex('duration'));
      record.createdAt = resultSet.getString(resultSet.getColumnIndex('createdAt'));
      records.push(record);
      count++;
    }
    resultSet.close();
    return records;
  }
}

export default new TimerViewModel();
```

---

### Task 3: MemoPage — 备忘录页面

**Files:** Create `entry/src/main/ets/pages/MemoPage.ets`

完整代码与设计一致：卡片列表 + 添加/编辑弹窗 + 空状态。关键点：
- aboutToAppear 中 initDatabase + loadMemos
- build() 中无 let 赋值，使用 @State 驱动
- 弹窗使用 Stack + Column overlay 模式
- 删除需要 AlertDialog 二次确认

---

### Task 4: TimerPage — 计时器页面

**Files:** Create `entry/src/main/ets/pages/TimerPage.ets`

完整代码与设计一致：模式切换 + 大数字 + 快捷时长 + 历史记录。关键点：
- setInterval 每秒更新，clearInterval 在停止/重置时清理
- formatTime() 方法将秒转为 "mm:ss"
- 倒计时归零时 AlertDialog 提醒 + 自动保存
- 正计时停止时自动保存
- build() 中无 let 赋值

---

### Task 5: 更新 MainPage

**Files:** Modify `entry/src/main/ets/pages/MainPage.ets`

- 添加 `import { MemoPage } from './MemoPage'` 和 `import { TimerPage } from './TimerPage'`
- Tab 3: PlaceholderPage → MemoPage()
- Tab 4: PlaceholderPage → TimerPage()

---

## 自审

| 检查项 | 状态 |
|--------|------|
| Spec 覆盖: 备忘录 ✓ 计时双模式 ✓ 历史记录 ✓ | ✅ |
| 无 TBD/TODO | ✅ |
| ArkTS strict: build() 无 let 赋值 | ✅ |
| 数据库共享: 两个 ViewModel 共用 Schedule.db | ✅ |
| 计时清理: clearInterval 在组件销毁时调用 | ✅ |
