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
    let vb: ValuesBucket = {
      mode: record.mode,
      duration: record.duration,
      createdAt: record.createdAt
    };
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
