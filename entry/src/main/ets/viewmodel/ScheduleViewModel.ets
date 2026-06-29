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

    let valuesDay: ValuesBucket = { configValue: config.daysPerWeek };
    let predicateDays = new relationalStore.RdbPredicates('schedule_config');
    predicateDays.equalTo('configKey', 'daysPerWeek');
    await this.store.update(valuesDay, predicateDays);

    let valuesPeriod: ValuesBucket = { configValue: config.periodsPerDay };
    let predicatePeriods = new relationalStore.RdbPredicates('schedule_config');
    predicatePeriods.equalTo('configKey', 'periodsPerDay');
    await this.store.update(valuesPeriod, predicatePeriods);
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
    this.nextColorIndex = courses.length % COLORS.length;
    return courses;
  }

  /**
   * 插入课程
   */
  async insertCourse(course: Course): Promise<void> {
    if (!this.store) return;
    let color = this.getNextColor();
    let valuesBucket: ValuesBucket = {
      name: course.name,
      location: course.location,
      teacher: course.teacher,
      startPeriod: course.startPeriod,
      endPeriod: course.endPeriod,
      dayOfWeek: course.dayOfWeek,
      color: color
    };
    await this.store.insert('courses', valuesBucket);
  }

  /**
   * 更新课程
   */
  async updateCourse(course: Course): Promise<void> {
    if (!this.store) return;
    let valuesBucket: ValuesBucket = {
      name: course.name,
      location: course.location,
      teacher: course.teacher,
      startPeriod: course.startPeriod,
      endPeriod: course.endPeriod,
      dayOfWeek: course.dayOfWeek
    };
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
