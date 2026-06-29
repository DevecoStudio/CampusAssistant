import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import http from '@ohos.net.http';

const SERVER_URL = 'http://10.0.2.2:3000';

class ApiResponse {
  success: boolean = false;
  token: string = '';
  message: string = '';
  hasPassword: boolean = false;
}

class ValidateResult {
  valid: boolean = false;
  message: string = '';
}

export class UserInfo {
  email: string = '';
  token: string = '';
  isLoggedIn: boolean = false;
}

class AuthViewModel {
  private store: relationalStore.RdbStore | null = null;
  userInfo: UserInfo = new UserInfo();

  async initDatabase(context: common.UIAbilityContext): Promise<void> {
    let storeConfig: relationalStore.StoreConfig = {
      name: 'Schedule.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(context, storeConfig);
    await this.store.executeSql(`
      CREATE TABLE IF NOT EXISTS user_session (
        key TEXT PRIMARY KEY,
        value TEXT DEFAULT ''
      )
    `);
    await this.loadSession();
  }

  async loadSession(): Promise<void> {
    if (!this.store) return;
    let p1 = new relationalStore.RdbPredicates('user_session');
    p1.equalTo('key', 'email');
    let rs = await this.store.query(p1);
    if (rs.goToNextRow()) this.userInfo.email = rs.getString(rs.getColumnIndex('value'));
    rs.close();

    let p2 = new relationalStore.RdbPredicates('user_session');
    p2.equalTo('key', 'token');
    rs = await this.store.query(p2);
    if (rs.goToNextRow()) this.userInfo.token = rs.getString(rs.getColumnIndex('value'));
    rs.close();

    this.userInfo.isLoggedIn = this.userInfo.token.length > 0;
  }

  async saveSession(): Promise<void> {
    if (!this.store) return;
    await this.store.executeSql(
      `INSERT OR REPLACE INTO user_session (key, value) VALUES ('email', '${this.userInfo.email}')`
    );
    await this.store.executeSql(
      `INSERT OR REPLACE INTO user_session (key, value) VALUES ('token', '${this.userInfo.token}')`
    );
  }

  private async post(url: string, bodyStr: string): Promise<ApiResponse> {
    let request = http.createHttp();
    let response = await request.request(url, {
      method: http.RequestMethod.POST,
      header: { 'Content-Type': 'application/json' },
      extraData: bodyStr
    });
    if (response.responseCode === 200) {
      return JSON.parse(response.result.toString()) as ApiResponse;
    }
    let err = new ApiResponse();
    err.message = '网络错误';
    return err;
  }

  async validateEmail(email: string): Promise<ValidateResult> {
    let request = http.createHttp();
    let response = await request.request(
      `${SERVER_URL}/api/validate-email?email=${encodeURIComponent(email)}`
    );
    if (response.responseCode === 200) {
      return JSON.parse(response.result.toString()) as ValidateResult;
    }
    let err = new ValidateResult();
    err.valid = false; err.message = '网络错误';
    return err;
  }

  async sendCode(email: string): Promise<ValidateResult> {
    let r = await this.post(`${SERVER_URL}/api/send-code`,
      JSON.stringify({ email: email }));
    let result = new ValidateResult();
    result.valid = r.success; result.message = r.message;
    return result;
  }

  async verifyCode(email: string, code: string): Promise<ValidateResult> {
    let r = await this.post(`${SERVER_URL}/api/verify-code`,
      JSON.stringify({ email: email, code: code }));
    let result = new ValidateResult();
    result.valid = r.success; result.message = r.message;
    return result;
  }

  async loginByCode(email: string, code: string): Promise<ApiResponse> {
    let r = await this.post(`${SERVER_URL}/api/login-by-code`,
      JSON.stringify({ email: email, code: code }));
    if (r.success) { this.onLoginSuccess(email, r.token); }
    return r;
  }

  async loginByPassword(email: string, password: string): Promise<ApiResponse> {
    let r = await this.post(`${SERVER_URL}/api/login`,
      JSON.stringify({ email: email, password: password }));
    if (r.success) { this.onLoginSuccess(email, r.token); }
    return r;
  }

  async register(email: string, code: string, password: string): Promise<ApiResponse> {
    let r = await this.post(`${SERVER_URL}/api/register`,
      JSON.stringify({ email: email, code: code, password: password }));
    if (r.success) { this.onLoginSuccess(email, r.token); }
    return r;
  }

  async changePassword(oldPassword: string, newPassword: string): Promise<ValidateResult> {
    let r = await this.post(`${SERVER_URL}/api/change-password`,
      JSON.stringify({ email: this.userInfo.email, oldPassword: oldPassword, newPassword: newPassword }));
    let result = new ValidateResult();
    result.valid = r.success; result.message = r.message;
    return result;
  }

  private async onLoginSuccess(email: string, token: string): Promise<void> {
    this.userInfo.email = email;
    this.userInfo.token = token;
    this.userInfo.isLoggedIn = true;
    await this.saveSession();
  }

  async logout(): Promise<void> {
    this.userInfo = new UserInfo();
    if (this.store) {
      await this.store.executeSql("DELETE FROM user_session WHERE key='email'");
      await this.store.executeSql("DELETE FROM user_session WHERE key='token'");
    }
  }

  isLoggedIn(): boolean {
    return this.userInfo.isLoggedIn;
  }
}

export default new AuthViewModel();
