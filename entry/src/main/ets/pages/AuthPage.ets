import authViewModel from '../viewmodel/AuthViewModel';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct AuthPage {
  @State currentTab: number = 0;
  @State email: string = '';
  @State code: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isCodeSent: boolean = false;
  @State isLoading: boolean = false;
  @State message: string = '';
  @State messageType: string = '';
  @State countdown: number = 0;
  private timerId: number = -1;

  aboutToAppear() {
    let context = getContext(this) as common.UIAbilityContext;
    authViewModel.initDatabase(context);
    if (authViewModel.isLoggedIn()) {
      router.replaceUrl({ url: 'pages/MainPage' });
    }
  }

  aboutToDisappear() { this.stopCountdown(); }

  stopCountdown() { if (this.timerId !== -1) { clearInterval(this.timerId); this.timerId = -1; } }

  startCountdown() {
    this.countdown = 60; this.stopCountdown();
    this.timerId = setInterval(() => { this.countdown--; if (this.countdown <= 0) this.stopCountdown(); }, 1000);
  }

  showMessage(msg: string, type: string) { this.message = msg; this.messageType = type; }

  resetForm() {
    this.email = ''; this.code = ''; this.password = ''; this.confirmPassword = '';
    this.isCodeSent = false; this.message = ''; this.stopCountdown(); this.countdown = 0;
  }

  switchTab(index: number) { this.currentTab = index; this.resetForm(); }

  async handleSendCode() {
    if (this.email.trim().length === 0) { this.showMessage('请输入邮箱地址', 'error'); return; }
    this.isLoading = true;
    let v = await authViewModel.validateEmail(this.email.trim());
    if (!v.valid) { this.showMessage(v.message, 'error'); this.isLoading = false; return; }
    let r = await authViewModel.sendCode(this.email.trim());
    this.isLoading = false;
    if (r.valid) { this.isCodeSent = true; this.showMessage('验证码已发送', 'success'); this.startCountdown(); }
    else { this.showMessage(r.message, 'error'); }
  }

  async handleCodeLogin() {
    if (this.email.trim().length === 0 || this.code.trim().length === 0) {
      this.showMessage('请填写完整', 'error'); return;
    }
    this.isLoading = true;
    let r = await authViewModel.loginByCode(this.email.trim(), this.code.trim());
    this.isLoading = false;
    if (r.success) { router.replaceUrl({ url: 'pages/MainPage' }); }
    else { this.showMessage(r.message, 'error'); }
  }

  async handlePasswordLogin() {
    if (this.email.trim().length === 0 || this.password.length === 0) {
      this.showMessage('请填写邮箱和密码', 'error'); return;
    }
    this.isLoading = true;
    let r = await authViewModel.loginByPassword(this.email.trim(), this.password);
    this.isLoading = false;
    if (r.success) { router.replaceUrl({ url: 'pages/MainPage' }); }
    else { this.showMessage(r.message, 'error'); }
  }

  async handleRegister() {
    if (this.email.trim().length === 0 || this.code.trim().length === 0 || this.password.length === 0) {
      this.showMessage('请填写完整', 'error'); return;
    }
    if (this.password.length < 6) { this.showMessage('密码至少 6 位', 'error'); return; }
    if (this.password !== this.confirmPassword) { this.showMessage('两次密码不一致', 'error'); return; }
    this.isLoading = true;
    let r = await authViewModel.register(this.email.trim(), this.code.trim(), this.password);
    this.isLoading = false;
    if (r.success) { router.replaceUrl({ url: 'pages/MainPage' }); }
    else { this.showMessage(r.message, 'error'); }
  }

  getCodeButtonText(): string {
    if (!this.isCodeSent) return '发送验证码';
    if (this.countdown > 0) return `重新发送 (${this.countdown}s)`;
    return '重新发送验证码';
  }

  build() {
    Column() {
      Row() {
        Text('🎓 校园助手').fontSize(22).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
      }
      .width('100%').padding(16)
      .linearGradient({ direction: GradientDirection.Bottom,
        colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]] })

      Scroll() {
        Column() {
          Text('🎓').fontSize(56).margin({ top: 24, bottom: 8 })
          Text('校园助手').fontSize(18).fontColor('#333333').fontWeight(FontWeight.Medium)

          // Tab 切换
          Row() {
            Button('验证码登录')
              .fontSize(14).height(36).layoutWeight(1)
              .backgroundColor(this.currentTab === 0 ? '#66BB6A' : '#F5F5F5')
              .fontColor(this.currentTab === 0 ? Color.White : '#999999')
              .borderRadius(8).margin({ right: 4 })
              .onClick(() => { this.switchTab(0); })
            Button('密码登录')
              .fontSize(14).height(36).layoutWeight(1)
              .backgroundColor(this.currentTab === 1 ? '#66BB6A' : '#F5F5F5')
              .fontColor(this.currentTab === 1 ? Color.White : '#999999')
              .borderRadius(8).margin({ left: 2, right: 2 })
              .onClick(() => { this.switchTab(1); })
            Button('注册')
              .fontSize(14).height(36).layoutWeight(1)
              .backgroundColor(this.currentTab === 2 ? '#66BB6A' : '#F5F5F5')
              .fontColor(this.currentTab === 2 ? Color.White : '#999999')
              .borderRadius(8).margin({ left: 4 })
              .onClick(() => { this.switchTab(2); })
          }
          .width('100%').margin({ top: 20, bottom: 20 })

          // 邮箱输入
          Row() {
            Text('📧').fontSize(18).margin({ right: 10 })
            TextInput({ text: this.email, placeholder: '请输入邮箱地址' })
              .fontSize(15).layoutWeight(1).type(InputType.Email).maxLength(64)
              .onChange((v: string) => { this.email = v; })
          }
          .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 12 })

          // ===== Tab 0: 验证码登录 =====
          if (this.currentTab === 0) {
            if (this.isCodeSent) {
              Row() {
                Text('🔑').fontSize(18).margin({ right: 10 })
                TextInput({ text: this.code, placeholder: '请输入 6 位验证码' })
                  .fontSize(15).layoutWeight(1).type(InputType.Number).maxLength(6)
                  .onChange((v: string) => { this.code = v; })
              }
              .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 12 })

              Button('登 录')
                .fontSize(16).width('100%').height(48)
                .backgroundColor('#66BB6A').fontColor(Color.White).borderRadius(12)
                .onClick(() => { this.handleCodeLogin(); })

              Button(this.getCodeButtonText())
                .fontSize(13).width('100%').height(36)
                .backgroundColor('transparent')
                .fontColor(this.countdown > 0 ? '#CCCCCC' : '#66BB6A')
                .margin({ top: 8 })
                .enabled(this.countdown === 0)
                .onClick(() => { this.handleSendCode(); })
            } else {
              Button(this.getCodeButtonText())
                .fontSize(16).width('100%').height(48)
                .backgroundColor('#66BB6A').fontColor(Color.White).borderRadius(12)
                .onClick(() => { this.handleSendCode(); })
            }

            Text('未注册邮箱将自动创建账号').fontSize(11).fontColor('#CCCCCC').margin({ top: 12 })
          }

          // ===== Tab 1: 密码登录 =====
          if (this.currentTab === 1) {
            Row() {
              Text('🔒').fontSize(18).margin({ right: 10 })
              TextInput({ text: this.password, placeholder: '请输入密码' })
                .fontSize(15).layoutWeight(1).type(InputType.Password).maxLength(32)
                .onChange((v: string) => { this.password = v; })
            }
            .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 16 })

            Button('登 录')
              .fontSize(16).width('100%').height(48)
              .backgroundColor('#66BB6A').fontColor(Color.White).borderRadius(12)
              .onClick(() => { this.handlePasswordLogin(); })
          }

          // ===== Tab 2: 注册 =====
          if (this.currentTab === 2) {
            if (!this.isCodeSent) {
              Button('发送验证码')
                .fontSize(14).width('100%').height(40)
                .backgroundColor('#66BB6A').fontColor(Color.White).borderRadius(10)
                .onClick(() => { this.handleSendCode(); })
            }

            if (this.isCodeSent) {
              Row() {
                Text('🔑').fontSize(18).margin({ right: 10 })
                TextInput({ text: this.code, placeholder: '请输入验证码' })
                  .fontSize(15).layoutWeight(1).type(InputType.Number).maxLength(6)
                  .onChange((v: string) => { this.code = v; })
              }
              .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 12 })

              Row() {
                Text('🔒').fontSize(18).margin({ right: 10 })
                TextInput({ text: this.password, placeholder: '设置密码 (至少6位)' })
                  .fontSize(15).layoutWeight(1).type(InputType.Password).maxLength(32)
                  .onChange((v: string) => { this.password = v; })
              }
              .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 12 })

              Row() {
                Text('🔒').fontSize(18).margin({ right: 10 })
                TextInput({ text: this.confirmPassword, placeholder: '确认密码' })
                  .fontSize(15).layoutWeight(1).type(InputType.Password).maxLength(32)
                  .onChange((v: string) => { this.confirmPassword = v; })
              }
              .width('100%').backgroundColor('#F5F5F5').borderRadius(10).padding(14).margin({ bottom: 12 })

              Button('注 册')
                .fontSize(16).width('100%').height(48)
                .backgroundColor('#66BB6A').fontColor(Color.White).borderRadius(12)
                .onClick(() => { this.handleRegister(); })

              Button(this.getCodeButtonText())
                .fontSize(13).width('100%').height(36)
                .backgroundColor('transparent')
                .fontColor(this.countdown > 0 ? '#CCCCCC' : '#66BB6A')
                .margin({ top: 8 })
                .enabled(this.countdown === 0)
                .onClick(() => { this.handleSendCode(); })
            }
          }

          // 消息提示
          if (this.message.length > 0) {
            Text(this.message)
              .fontSize(13)
              .fontColor(this.messageType === 'error' ? '#FF5252' : this.messageType === 'success' ? '#66BB6A' : '#999999')
              .margin({ top: 12 }).textAlign(TextAlign.Center)
          }

          if (this.isLoading) LoadingProgress().width(28).height(28).color('#66BB6A').margin({ top: 16 })
        }
        .width('85%').alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1).scrollBar(BarState.Auto).backgroundColor('#FFFFFF')
    }
    .width('100%').height('100%').backgroundColor(Color.White)
  }
}
