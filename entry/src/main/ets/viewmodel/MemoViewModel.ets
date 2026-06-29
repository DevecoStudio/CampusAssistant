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
    let vb: ValuesBucket = {
      title: memo.title,
      content: memo.content,
      createdAt: memo.createdAt
    };
    await this.store.insert('memos', vb);
  }

  async update(memo: Memo): Promise<void> {
    if (!this.store) return;
    let vb: ValuesBucket = {
      title: memo.title,
      content: memo.content
    };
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
