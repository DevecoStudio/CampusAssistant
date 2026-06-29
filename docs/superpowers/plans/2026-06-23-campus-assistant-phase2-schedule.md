# 校园助手 Phase 2 课程表 — 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现课程表功能 — RelationalStore 持久化存储，周视图表格，支持添加/编辑/删除课程，可配置天数节次。

**Architecture:** MVVM — ScheduleViewModel 封装 RelationalStore 操作，SchedulePage 负责 UI 渲染和交互，ScheduleSettings 独立页面配置参数。课程数据通过 @State 驱动 UI 刷新。

**Tech Stack:** HarmonyOS API 12, ArkTS strict mode, @ohos.data.relationalStore, CustomDialog

---

## 文件结构

| 操作 | 文件 | 职责 |
|------|------|------|
| **新建** | `viewmodel/ScheduleViewModel.ets` | 数据库建表、配置读写、课程 CRUD |
| **新建** | `pages/SchedulePage.ets` | 周视图表格、添加/编辑弹窗、空状态 |
| **新建** | `pages/ScheduleSettings.ets` | 天数/节次配置页 |
| **修改** | `pages/MainPage.ets` | Tab 2 替换为 SchedulePage |
| **修改** | `resources/base/profile/main_pages.json` | 添加 ScheduleSettings 路由 |

---

### Task 1: ScheduleViewModel — 数据库 + CRUD

**Files:**
- Create: `entry/src/main/ets/viewmodel/ScheduleViewModel.ets`

- [ ] **Step 1: 创建 ScheduleViewModel**

```typescript
// entry/src/main/ets/viewmodel/ScheduleViewModel.ets
import { relationalStore } from '@kit.ArkData';
import { ValuesBucket } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const COLORS: string[] = [
  '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4',
  '#FFEAA7', '#DDA0DD', '#FF8C69', '#87CEEB'
];

/**
 * 课程数据模型
 */
export class Course {
  id: number = 0;
  name: string = '';
  location: string = '';
  teacher: string = '';
  startPeriod: number = 1;
  endPeriod: number = 2;
  dayOfWeek: number = 1;
  color: string = '';
}

/**
 * 课程表配置
 */
export class ScheduleConfig {
  daysPerWeek: number = 5;
  periodsPerDay: number = 10;

  // 节次合并显示（两节一组），返回组数
  getPeriodGroups(): number {
    return Math.ceil(this.periodsPerDay / 2);
  }
}

class ScheduleViewModel {
  private store: relationalStore.RdbStore | null = null;
  private nextColorIndex: number = 0;

  /**
   * 初始化数据库，创建表
   */
  async initDatabase(context: common.UIAbilityContext): Promise<void> {
    let storeConfig: relationalStore.StoreConfig = {
      name: 'Schedule.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(context, storeConfig);

    let createCourseSQL = `
      CREATE TABLE IF NOT EXISTS courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT DEFAULT '',
        teacher TEXT DEFAULT '',
        startPeriod INTEGER DEFAULT 1,
        endPeriod INTEGER DEFAULT 2,
        dayOfWeek INTEGER DEFAULT 1,
        color TEXT DEFAULT '#4ECDC4'
      )
    `;
    await this.store.executeSql(createCourseSQL);

    let createConfigSQL = `
      CREATE TABLE IF NOT EXISTS schedule_config (
        configKey TEXT PRIMARY KEY,
        configValue INTEGER DEFAULT 0
      )
    `;
    await this.store.executeSql(createConfigSQL);

    // 初始化默认配置
    await this.store.executeSql(
      `INSERT OR IGNORE INTO schedule_config (configKey, configValue) VALUES ('daysPerWeek', 5)`
    );
    await this.store.executeSql(
      `INSERT OR IGNORE INTO schedule_config (configKey, configValue) VALUES ('periodsPerDay', 10)`
    );
  }

  /**
   * 读取配置
   */
  async loadConfig(): Promise<ScheduleConfig> {
    let config = new ScheduleConfig();
    if (!this.store) return config;

    let predicates = new relationalStore.RdbPredicates('schedule_config');
    let resultSet = await this.store.query(predicates);
    while (resultSet.goToNextRow()) {
      let key: string = resultSet.getString(resultSet.getColumnIndex('configKey'));
      let value: number = resultSet.getLong(resultSet.getColumnIndex('configValue'));
      if (key === 'daysPerWeek') {
        config.daysPerWeek = value;
      } else if (key === 'periodsPerDay') {
        config.periodsPerDay = value;
      }
    }
    resultSet.close();
    return config;
  }

  /**
   * 更新配置
   */
  async updateConfig(config: ScheduleConfig): Promise<void> {
    if (!this.store) return;

    let valuesBucket: ValuesBucket = {};
    valuesBucket['configValue' as keyof ValuesBucket] = config.daysPerWeek;
    let predicatesDay = new relationalStore.RdbPredicates('schedule_config');
    predicatesDay.equalTo('configKey', 'daysPerWeek');
    await this.store.update(valuesBucket, predicatesDay);

    let valuesBucket2: ValuesBucket = {};
    valuesBucket2['configValue' as keyof ValuesBucket] = config.periodsPerDay;
    let predicatesPeriod = new relationalStore.RdbPredicates('schedule_config');
    predicatesPeriod.equalTo('configKey', 'periodsPerDay');
    await this.store.update(valuesBucket2, predicatesPeriod);
  }

  /**
   * 加载所有课程
   */
  async loadCourses(): Promise<Course[]> {
    let courses: Course[] = [];
    if (!this.store) return courses;

    let predicates = new relationalStore.RdbPredicates('courses');
    let resultSet = await this.store.query(predicates);
    this.nextColorIndex = 0;
    while (resultSet.goToNextRow()) {
      let course = new Course();
      course.id = resultSet.getLong(resultSet.getColumnIndex('id'));
      course.name = resultSet.getString(resultSet.getColumnIndex('name'));
      course.location = resultSet.getString(resultSet.getColumnIndex('location'));
      course.teacher = resultSet.getString(resultSet.getColumnIndex('teacher'));
      course.startPeriod = resultSet.getLong(resultSet.getColumnIndex('startPeriod'));
      course.endPeriod = resultSet.getLong(resultSet.getColumnIndex('endPeriod'));
      course.dayOfWeek = resultSet.getLong(resultSet.getColumnIndex('dayOfWeek'));
      course.color = resultSet.getString(resultSet.getColumnIndex('color'));
      courses.push(course);
    }
    resultSet.close();
    // 计算下一个颜色索引
    this.nextColorIndex = courses.length % COLORS.length;
    return courses;
  }

  /**
   * 插入课程
   */
  async insertCourse(course: Course): Promise<void> {
    if (!this.store) return;
    let color = this.getNextColor();
    let valuesBucket: ValuesBucket = {};
    valuesBucket['name' as keyof ValuesBucket] = course.name;
    valuesBucket['location' as keyof ValuesBucket] = course.location;
    valuesBucket['teacher' as keyof ValuesBucket] = course.teacher;
    valuesBucket['startPeriod' as keyof ValuesBucket] = course.startPeriod;
    valuesBucket['endPeriod' as keyof ValuesBucket] = course.endPeriod;
    valuesBucket['dayOfWeek' as keyof ValuesBucket] = course.dayOfWeek;
    valuesBucket['color' as keyof ValuesBucket] = color;
    await this.store.insert('courses', valuesBucket);
  }

  /**
   * 更新课程
   */
  async updateCourse(course: Course): Promise<void> {
    if (!this.store) return;
    let valuesBucket: ValuesBucket = {};
    valuesBucket['name' as keyof ValuesBucket] = course.name;
    valuesBucket['location' as keyof ValuesBucket] = course.location;
    valuesBucket['teacher' as keyof ValuesBucket] = course.teacher;
    valuesBucket['startPeriod' as keyof ValuesBucket] = course.startPeriod;
    valuesBucket['endPeriod' as keyof ValuesBucket] = course.endPeriod;
    valuesBucket['dayOfWeek' as keyof ValuesBucket] = course.dayOfWeek;
    let predicates = new relationalStore.RdbPredicates('courses');
    predicates.equalTo('id', course.id);
    await this.store.update(valuesBucket, predicates);
  }

  /**
   * 删除课程
   */
  async deleteCourse(id: number): Promise<void> {
    if (!this.store) return;
    let predicates = new relationalStore.RdbPredicates('courses');
    predicates.equalTo('id', id);
    await this.store.delete(predicates);
  }

  /**
   * 获取下一个颜色（8色循环）
   */
  private getNextColor(): string {
    let color = COLORS[this.nextColorIndex % COLORS.length];
    this.nextColorIndex = (this.nextColorIndex + 1) % COLORS.length;
    return color;
  }

  /**
   * 获取星期中文名
   */
  getDayName(dayOfWeek: number): string {
    let names: string[] = ['', '周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    if (dayOfWeek >= 1 && dayOfWeek <= 7) {
      return names[dayOfWeek];
    }
    return '';
  }
}

export default new ScheduleViewModel();
```

- [ ] **Step 2: 验证编译（文件创建后应在 IDE 中无红色错误）**

在 DevEco Studio 中检查 `ScheduleViewModel.ets` 无编译错误。

---

### Task 2: ScheduleSettings — 配置页面

**Files:**
- Create: `entry/src/main/ets/pages/ScheduleSettings.ets`

- [ ] **Step 1: 创建 ScheduleSettings 页面**

```typescript
// entry/src/main/ets/pages/ScheduleSettings.ets
import { router } from '@kit.ArkUI';
import scheduleViewModel, { ScheduleConfig } from '../viewmodel/ScheduleViewModel';

@Entry
@Component
struct ScheduleSettings {
  @State daysPerWeek: number = 5;
  @State periodsPerDay: number = 10;

  aboutToAppear() {
    this.loadConfigData();
  }

  async loadConfigData() {
    let config: ScheduleConfig = await scheduleViewModel.loadConfig();
    this.daysPerWeek = config.daysPerWeek;
    this.periodsPerDay = config.periodsPerDay;
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Button('返回')
          .fontSize(16)
          .backgroundColor('transparent')
          .fontColor('#333333')
          .onClick(() => {
            router.back();
          })
        Text('课程表设置')
          .fontSize(20)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('保存')
          .fontSize(16)
          .backgroundColor('#66BB6A')
          .fontColor(Color.White)
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            let config = new ScheduleConfig();
            config.daysPerWeek = this.daysPerWeek;
            config.periodsPerDay = this.periodsPerDay;
            scheduleViewModel.updateConfig(config);
            router.back();
          })
      }
      .width('100%')
      .padding(16)

      // 天数设置
      Column() {
        Text('每周上课天数')
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 12 })
          .alignSelf(ItemAlign.Start)

        Row() {
          ForEach([5, 6, 7], (day: number) => {
            Button(`${day} 天`)
              .fontSize(14)
              .backgroundColor(this.daysPerWeek === day ? '#66BB6A' : '#F5F5F5')
              .fontColor(this.daysPerWeek === day ? Color.White : '#999999')
              .borderRadius(8)
              .margin({ right: 12 })
              .onClick(() => {
                this.daysPerWeek = day;
              })
          })
        }
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .padding(20)
      .margin({ top: 16 })

      // 节次设置
      Column() {
        Text('每天上课节数')
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 12 })
          .alignSelf(ItemAlign.Start)

        Row() {
          ForEach([8, 10, 12], (period: number) => {
            Button(`${period} 节`)
              .fontSize(14)
              .backgroundColor(this.periodsPerDay === period ? '#66BB6A' : '#F5F5F5')
              .fontColor(this.periodsPerDay === period ? Color.White : '#999999')
              .borderRadius(8)
              .margin({ right: 12 })
              .onClick(() => {
                this.periodsPerDay = period;
              })
          })
        }
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .padding(20)
      .margin({ top: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
```

- [ ] **Step 2: 验证编译**

在 DevEco Studio 中确认 `ScheduleSettings.ets` 无错误。

---

### Task 3: SchedulePage — 课程表主页面

**Files:**
- Create: `entry/src/main/ets/pages/SchedulePage.ets`

SchedulePage 包含三个核心部分：周视图表格、添加/编辑课程弹窗、空状态。

- [ ] **Step 1: 创建 SchedulePage 组件**

```typescript
// entry/src/main/ets/pages/SchedulePage.ets
import scheduleViewModel, { Course, ScheduleConfig } from '../viewmodel/ScheduleViewModel';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Component
export struct SchedulePage {
  @State courses: Course[] = [];
  @State config: ScheduleConfig = new ScheduleConfig();
  @State isLoading: boolean = true;
  // 弹窗控制
  @State showDialog: boolean = false;
  @State dialogMode: string = 'add'; // 'add' | 'edit'
  @State editingCourse: Course = new Course();
  // 表单临时数据
  @State formName: string = '';
  @State formLocation: string = '';
  @State formTeacher: string = '';
  @State formStartPeriod: number = 1;
  @State formEndPeriod: number = 2;
  @State formDayOfWeek: number = 1;

  async loadData() {
    let context = getContext(this) as common.UIAbilityContext;
    await scheduleViewModel.initDatabase(context);
    this.config = await scheduleViewModel.loadConfig();
    this.courses = await scheduleViewModel.loadCourses();
    this.isLoading = false;
  }

  aboutToAppear() {
    this.loadData();
  }

  onPageShow() {
    this.loadData();
  }

  /**
   * 获取指定位置 (dayOfWeek, periodGroup) 的课程
   */
  getCourseAt(dayOfWeek: number, periodStart: number): Course | null {
    for (let i = 0; i < this.courses.length; i++) {
      let c = this.courses[i];
      if (c.dayOfWeek === dayOfWeek && c.startPeriod <= periodStart && c.endPeriod >= periodStart) {
        return c;
      }
    }
    return null;
  }

  /**
   * 判断课程是否在此格显示（只在起始节次显示，避免跨节次重复）
   */
  isCourseStart(course: Course, periodStart: number): boolean {
    return course.startPeriod <= periodStart && course.endPeriod >= periodStart
      && course.startPeriod <= periodStart + 1 && course.endPeriod >= periodStart;
  }

  /**
   * 检查某位置是否被课程占据（用于判断空白格是否可点）
   */
  isOccupied(dayOfWeek: number, periodStart: number): boolean {
    return this.getCourseAt(dayOfWeek, periodStart) !== null;
  }

  /**
   * 打开添加弹窗
   */
  openAddDialog(dayOfWeek: number, periodStart: number) {
    this.dialogMode = 'add';
    this.formName = '';
    this.formLocation = '';
    this.formTeacher = '';
    this.formStartPeriod = periodStart;
    this.formEndPeriod = periodStart + 1;
    this.formDayOfWeek = dayOfWeek;
    this.showDialog = true;
  }

  /**
   * 打开编辑弹窗
   */
  openEditDialog(course: Course) {
    this.dialogMode = 'edit';
    this.editingCourse = course;
    this.formName = course.name;
    this.formLocation = course.location;
    this.formTeacher = course.teacher;
    this.formStartPeriod = course.startPeriod;
    this.formEndPeriod = course.endPeriod;
    this.formDayOfWeek = course.dayOfWeek;
    this.showDialog = true;
  }

  /**
   * 保存课程（添加或更新）
   */
  async saveCourse() {
    if (this.formName.trim().length === 0) return;

    if (this.dialogMode === 'add') {
      let course = new Course();
      course.name = this.formName;
      course.location = this.formLocation;
      course.teacher = this.formTeacher;
      course.startPeriod = this.formStartPeriod;
      course.endPeriod = this.formEndPeriod;
      course.dayOfWeek = this.formDayOfWeek;
      await scheduleViewModel.insertCourse(course);
    } else {
      this.editingCourse.name = this.formName;
      this.editingCourse.location = this.formLocation;
      this.editingCourse.teacher = this.formTeacher;
      this.editingCourse.startPeriod = this.formStartPeriod;
      this.editingCourse.endPeriod = this.formEndPeriod;
      this.editingCourse.dayOfWeek = this.formDayOfWeek;
      await scheduleViewModel.updateCourse(this.editingCourse);
    }
    this.showDialog = false;
    this.courses = await scheduleViewModel.loadCourses();
  }

  /**
   * 删除课程
   */
  async deleteCourse() {
    this.showDialog = false;
    await scheduleViewModel.deleteCourse(this.editingCourse.id);
    this.courses = await scheduleViewModel.loadCourses();
  }

  /**
   * 获取课程块颜色（亮色版用于背景）
   */
  getCourseBgColor(color: string): string {
    return color + '33'; // 20% 透明度
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('📅 课程表')
          .fontSize(22)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)

        Blank()

        Button('⚙️')
          .fontSize(20)
          .backgroundColor('transparent')
          .fontColor(Color.White)
          .onClick(() => {
            router.pushUrl({ url: 'pages/ScheduleSettings' });
          })

        Button('＋')
          .fontSize(20)
          .backgroundColor('transparent')
          .fontColor(Color.White)
          .margin({ left: 8 })
          .onClick(() => {
            this.openAddDialog(1, 1);
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]]
      })

      // 内容区域
      if (this.isLoading) {
        Column() {
          LoadingProgress().width(40).height(40).color('#66BB6A')
          Text('加载课程数据...').fontSize(14).fontColor('#999999').margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.courses.length === 0) {
        // 空状态
        Column() {
          Text('📅')
            .fontSize(64)
            .margin({ bottom: 12 })
          Text('还没有课程')
            .fontSize(18)
            .fontColor('#999999')
          Text('点击空白格子添加课程吧~')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 6 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F5F5F5')
      } else {
        // 周视图表格
        Scroll() {
          Column() {
            // 表头：星期
            Row() {
              Blank().width(48) // 角落空白
              ForEach(
                Array.from({ length: this.config.daysPerWeek }, (v: undefined, k: number) => k + 1),
                (day: number) => {
                  Text(scheduleViewModel.getDayName(day))
                    .fontSize(13)
                    .fontColor('#666666')
                    .fontWeight(FontWeight.Medium)
                    .width('1fr')
                    .textAlign(TextAlign.Center)
                    .padding({ top: 8, bottom: 8 })
                }
              )
            }
            .width('100%')
            .backgroundColor('#FAFAFA')
            .border({ width: { bottom: 1 }, color: '#EEEEEE' })

            // 节次行
            ForEach(
              Array.from({ length: this.config.getPeriodGroups() }, (v: undefined, k: number) => k),
              (groupIndex: number) => {
                let periodStart: number = groupIndex * 2 + 1;
                let periodEnd: number = Math.min(periodStart + 1, this.config.periodsPerDay);

                Row() {
                  // 节次标签
                  Column() {
                    Text(`${periodStart}`)
                      .fontSize(11)
                      .fontColor('#999999')
                    Text(`${periodEnd}`)
                      .fontSize(11)
                      .fontColor('#999999')
                  }
                  .width(48)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .height(72)
                  .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })

                  // 每天一格
                  ForEach(
                    Array.from({ length: this.config.daysPerWeek }, (v: undefined, k: number) => k + 1),
                    (day: number) => {
                      let course: Course | null = this.getCourseAt(day, periodStart);
                      if (course !== null) {
                        // 有课程
                        Column() {
                          Text(course.name)
                            .fontSize(11)
                            .fontColor('#333333')
                            .fontWeight(FontWeight.Medium)
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                          Text(course.location)
                            .fontSize(9)
                            .fontColor('#666666')
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                            .margin({ top: 2 })
                        }
                        .width('1fr')
                        .height(72)
                        .justifyContent(FlexAlign.Center)
                        .alignItems(HorizontalAlign.Center)
                        .backgroundColor(this.getCourseBgColor(course.color))
                        .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })
                        .onClick(() => {
                          this.openEditDialog(course);
                        })
                      } else {
                        // 空白格
                        Column()
                          .width('1fr')
                          .height(72)
                          .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })
                          .onClick(() => {
                            this.openAddDialog(day, periodStart);
                          })
                      }
                    }
                  )
                }
                .width('100%')
              }
            )
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.None)
      }
    }
    .width('100%')
    .height('100%')

    // === 添加/编辑弹窗 ===
    if (this.showDialog) {
      // 半透明遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#000000')
        .opacity(0.5)
        .position({ x: 0, y: 0 })
        .onClick(() => {
          this.showDialog = false;
        })

      // 弹窗内容
      Column() {
        Text(this.dialogMode === 'add' ? '添加课程' : '编辑课程')
          .fontSize(18)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 16 })

        // 课程名
        Row() {
          Text('课程名').fontSize(14).fontColor('#666666').width(70)
          TextInput({ text: this.formName, placeholder: '如：高等数学' })
            .fontSize(14)
            .layoutWeight(1)
            .onChange((value: string) => { this.formName = value; })
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 地点
        Row() {
          Text('地点').fontSize(14).fontColor('#666666').width(70)
          TextInput({ text: this.formLocation, placeholder: '如：教三楼301' })
            .fontSize(14)
            .layoutWeight(1)
            .onChange((value: string) => { this.formLocation = value; })
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 教师
        Row() {
          Text('教师').fontSize(14).fontColor('#666666').width(70)
          TextInput({ text: this.formTeacher, placeholder: '如：张老师' })
            .fontSize(14)
            .layoutWeight(1)
            .onChange((value: string) => { this.formTeacher = value; })
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 星期
        Row() {
          Text('星期').fontSize(14).fontColor('#666666').width(70)
          ForEach(
            Array.from({ length: this.config.daysPerWeek }, (v: undefined, k: number) => k + 1),
            (day: number) => {
              Button(scheduleViewModel.getDayName(day))
                .fontSize(11)
                .height(32)
                .backgroundColor(this.formDayOfWeek === day ? '#66BB6A' : '#F5F5F5')
                .fontColor(this.formDayOfWeek === day ? Color.White : '#999999')
                .borderRadius(4)
                .margin({ right: 4 })
                .onClick(() => { this.formDayOfWeek = day; })
            }
          )
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 节次选择
        Row() {
          Text('节次').fontSize(14).fontColor('#666666').width(70)
          Text(`${this.formStartPeriod}-${this.formEndPeriod} 节`)
            .fontSize(14)
            .fontColor('#333333')
        }
        .width('100%')
        .margin({ bottom: 12 })

        // 按钮行
        Row() {
          if (this.dialogMode === 'edit') {
            Button('删除')
              .fontSize(14)
              .backgroundColor('#FF5252')
              .fontColor(Color.White)
              .borderRadius(8)
              .padding({ left: 20, right: 20 })
              .onClick(() => {
                AlertDialog.show({
                  title: '确认删除',
                  message: `确定要删除"${this.formName}"吗？`,
                  primaryButton: {
                    value: '确定',
                    action: () => { this.deleteCourse(); }
                  },
                  secondaryButton: {
                    value: '取消',
                    action: () => {}
                  }
                })
              })
          }

          Blank()

          Button('取消')
            .fontSize(14)
            .backgroundColor('#F5F5F5')
            .fontColor('#666666')
            .borderRadius(8)
            .padding({ left: 20, right: 20 })
            .margin({ right: 8 })
            .onClick(() => { this.showDialog = false; })

          Button('保存')
            .fontSize(14)
            .backgroundColor('#66BB6A')
            .fontColor(Color.White)
            .borderRadius(8)
            .padding({ left: 20, right: 20 })
            .onClick(() => { this.saveCourse(); })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(16)
      .padding(20)
      .position({ x: '5%', y: '15%' })
    }
  }
}
```

- [ ] **Step 2: 验证编译**

在 DevEco Studio 中确认 `SchedulePage.ets` 无错误。

---

### Task 4: 更新 MainPage — Tab 2 替换

**Files:**
- Modify: `entry/src/main/ets/pages/MainPage.ets`

- [ ] **Step 1: 导入 SchedulePage 并替换 PlaceholderPage**

在 `MainPage.ets` 中：
- 添加 `import { SchedulePage } from './SchedulePage'`
- 将第二个 TabContent 中的 `PlaceholderPage({ icon: '📅', title: '课程表', subtitle: '敬请期待' })` 替换为 `SchedulePage()`

定位到 MainPage.ets，将：

```typescript
import { WeatherPage } from './WeatherPage'
import { PlaceholderPage } from './PlaceholderPage'
```

改为：

```typescript
import { WeatherPage } from './WeatherPage'
import { SchedulePage } from './SchedulePage'
import { PlaceholderPage } from './PlaceholderPage'
```

将第二个 TabContent：

```typescript
      TabContent() {
        PlaceholderPage({ icon: '📅', title: '课程表', subtitle: '敬请期待' })
      }
      .tabBar(this.TabIcon('📅', '课表', 1))
```

替换为：

```typescript
      TabContent() {
        SchedulePage()
      }
      .tabBar(this.TabIcon('📅', '课表', 1))
```

---

### Task 5: 更新路由表

**Files:**
- Modify: `entry/src/main/resources/base/profile/main_pages.json`

- [ ] **Step 1: 添加 ScheduleSettings 路由**

将 `main_pages.json` 更新为：

```json
{
  "src": [
    "pages/MainPage",
    "pages/ProvinceChoice",
    "pages/AddCity",
    "pages/ScheduleSettings"
  ]
}
```

---

### Task 6: 全量构建验证

- [ ] **Step 1: 在 DevEco Studio 中 Build → Build Hap(s)**

预期: BUILD SUCCESSFUL，无编译错误

- [ ] **Step 2: 部署到模拟器验证**

验证清单:
- [ ] 切换到「课表」Tab，看到课程表空状态
- [ ] 点击设置按钮，进入设置页，修改天数/节次，保存后返回
- [ ] 点击空白格 → 弹出添加弹窗 → 填写课程信息 → 保存
- [ ] 课程块正确显示在对应位置，颜色正确
- [ ] 点击已有课程块 → 弹出编辑弹窗 → 修改信息 → 保存
- [ ] 删除课程 → 确认弹窗 → 课程消失
- [ ] 切换 Tab 后回到课表 Tab，数据仍存在

---

## 自审

| 检查项 | 状态 |
|--------|------|
| Spec 覆盖: 数据模型 ✓ 周视图表格 ✓ 添加/编辑/删除 ✓ 配置页 ✓ 空状态 ✓ | ✅ |
| 无 TBD/TODO/placeholder | ✅ |
| ArkTS strict: 所有类型显式声明, 无 any/unknown | ✅ |
| 类型一致性: Course/ScheduleConfig 在 ViewModel 和 Page 中一致 | ✅ |
| MainPage import 路径正确 | ✅ |
| main_pages.json 路由包含 ScheduleSettings | ✅ |
