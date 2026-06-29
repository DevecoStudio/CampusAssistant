import scheduleViewModel from '../viewmodel/ScheduleViewModel';
import memoViewModel from '../viewmodel/MemoViewModel';
import timerViewModel from '../viewmodel/TimerViewModel';
import authViewModel from '../viewmodel/AuthViewModel';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Component
export struct ProfilePage {
  @State courseCount: number = 0;
  @State memoCount: number = 0;
  @State timerCount: number = 0;
  @State isLoading: boolean = true;
  // 修改密码弹窗
  @State showPasswordDialog: boolean = false;
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmNewPassword: string = '';
  @State passwordMsg: string = '';
  @State passwordMsgType: string = '';

  async loadStats() {
    let context = getContext(this) as common.UIAbilityContext;
    await scheduleViewModel.initDatabase(context);
    await memoViewModel.initDatabase(context);
    await timerViewModel.initDatabase(context);
    let courses = await scheduleViewModel.loadCourses();
    this.courseCount = courses.length;
    let memos = await memoViewModel.loadAll();
    this.memoCount = memos.length;
    let timers = await timerViewModel.loadRecent(100);
    this.timerCount = timers.length;
    this.isLoading = false;
  }

  aboutToAppear() { this.loadStats(); }
  onPageShow() { this.loadStats(); }

  async handleChangePassword() {
    if (this.newPassword.length < 6) {
      this.passwordMsg = '新密码至少 6 位'; this.passwordMsgType = 'error'; return;
    }
    if (this.newPassword !== this.confirmNewPassword) {
      this.passwordMsg = '两次密码不一致'; this.passwordMsgType = 'error'; return;
    }
    let r = await authViewModel.changePassword(this.oldPassword, this.newPassword);
    if (r.valid) {
      this.passwordMsg = '密码修改成功'; this.passwordMsgType = 'success';
      setTimeout(() => { this.showPasswordDialog = false; }, 800);
    } else {
      this.passwordMsg = r.message; this.passwordMsgType = 'error';
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Text('👤 我的').fontSize(22).fontColor('#FFFFFF').fontWeight(FontWeight.Medium)
        }
        .width('100%').padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .linearGradient({ direction: GradientDirection.Bottom,
          colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]] })

        Scroll() {
          Column() {
            // 头像区
            Column() {
              Column().width(80).height(80).borderRadius(40).backgroundColor('#66BB6A33')
                .justifyContent(FlexAlign.Center).margin({ bottom: 12 })
              Text('🧑').fontSize(36).position({ x: '50%', y: 56 }).translate({ x: '-50%', y: 0 })
              Text(authViewModel.userInfo.email.length > 0 ? authViewModel.userInfo.email : '校园助手用户')
                .fontSize(16).fontColor('#333333').fontWeight(FontWeight.Medium)
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%').padding({ top: 32, bottom: 24 })

            // 统计卡片
            Row() {
              Column() {
                Text(this.courseCount.toString()).fontSize(28).fontColor('#66BB6A').fontWeight(FontWeight.Bold)
                Text('课程').fontSize(13).fontColor('#999999').margin({ top: 4 })
              }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor(Color.White)
                .borderRadius(12).margin({ right: 8 })

              Column() {
                Text(this.memoCount.toString()).fontSize(28).fontColor('#66BB6A').fontWeight(FontWeight.Bold)
                Text('备忘').fontSize(13).fontColor('#999999').margin({ top: 4 })
              }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor(Color.White)
                .borderRadius(12).margin({ left: 4, right: 4 })

              Column() {
                Text(this.timerCount.toString()).fontSize(28).fontColor('#66BB6A').fontWeight(FontWeight.Bold)
                Text('计时').fontSize(13).fontColor('#999999').margin({ top: 4 })
              }.layoutWeight(1).padding({ top: 16, bottom: 16 }).backgroundColor(Color.White)
                .borderRadius(12).margin({ left: 8 })
            }
            .width('90%').margin({ top: 8, bottom: 24 })

            // 菜单
            Column() {
              Row() {
                Text('🔒').fontSize(18).margin({ right: 12 })
                Text('修改密码').fontSize(15).fontColor('#333333').layoutWeight(1)
                Text('›').fontSize(18).fontColor('#CCCCCC')
              }.width('100%').padding(16)
              .onClick(() => {
                this.oldPassword = ''; this.newPassword = ''; this.confirmNewPassword = '';
                this.passwordMsg = ''; this.showPasswordDialog = true;
              })

              Divider().strokeWidth(0.5).color('#EEEEEE').width('90%')

              Row() {
                Text('⚙️').fontSize(18).margin({ right: 12 })
                Text('课程表设置').fontSize(15).fontColor('#333333').layoutWeight(1)
                Text('›').fontSize(18).fontColor('#CCCCCC')
              }.width('100%').padding(16)
              .onClick(() => { router.pushUrl({ url: 'pages/ScheduleSettings' }); })

              Divider().strokeWidth(0.5).color('#EEEEEE').width('90%')

              Row() {
                Text('📋').fontSize(18).margin({ right: 12 })
                Text('关于校园助手').fontSize(15).fontColor('#333333').layoutWeight(1)
                Text('›').fontSize(18).fontColor('#CCCCCC')
              }.width('100%').padding(16)
              .onClick(() => { router.pushUrl({ url: 'pages/AboutPage' }); })

              Divider().strokeWidth(0.5).color('#EEEEEE').width('90%')

              Row() {
                Text('🚪').fontSize(18).margin({ right: 12 })
                Text('退出登录').fontSize(15).fontColor('#FF5252').layoutWeight(1)
                Text('›').fontSize(18).fontColor('#CCCCCC')
              }.width('100%').padding(16)
              .onClick(() => {
                AlertDialog.show({
                  title: '退出登录', message: '确定要退出登录吗？',
                  primaryButton: { value: '确定', action: async () => {
                    await authViewModel.logout(); router.replaceUrl({ url: 'pages/AuthPage' });
                  }},
                  secondaryButton: { value: '取消', action: () => {} }
                })
              })
            }
            .width('90%').backgroundColor(Color.White).borderRadius(12)
          }
          .width('100%').alignItems(HorizontalAlign.Center)
        }
        .layoutWeight(1).scrollBar(BarState.Auto).backgroundColor('#F5F5F5')
      }
      .width('100%').height('100%')

      // === 修改密码弹窗 ===
      if (this.showPasswordDialog) {
        Column().width('100%').height('100%').backgroundColor('#000000').opacity(0.4)
          .onClick(() => { this.showPasswordDialog = false; })

        Column() {
          Text('修改密码').fontSize(18).fontColor('#333333').fontWeight(FontWeight.Bold).margin({ bottom: 16 })

          TextInput({ text: this.oldPassword, placeholder: '旧密码（未设置过则留空）' })
            .fontSize(14).width('100%').type(InputType.Password).margin({ bottom: 10 })
            .onChange((v: string) => { this.oldPassword = v; })

          TextInput({ text: this.newPassword, placeholder: '新密码（至少6位）' })
            .fontSize(14).width('100%').type(InputType.Password).margin({ bottom: 10 })
            .onChange((v: string) => { this.newPassword = v; })

          TextInput({ text: this.confirmNewPassword, placeholder: '确认新密码' })
            .fontSize(14).width('100%').type(InputType.Password).margin({ bottom: 12 })
            .onChange((v: string) => { this.confirmNewPassword = v; })

          if (this.passwordMsg.length > 0) {
            Text(this.passwordMsg).fontSize(13)
              .fontColor(this.passwordMsgType === 'error' ? '#FF5252' : '#66BB6A')
              .margin({ bottom: 12 }).textAlign(TextAlign.Center)
          }

          Row() {
            Button('取消').fontSize(14).backgroundColor('#F5F5F5').fontColor('#666666')
              .borderRadius(8).padding({ left: 20, right: 20 }).margin({ right: 8 })
              .onClick(() => { this.showPasswordDialog = false; })
            Button('确认修改').fontSize(14).backgroundColor('#66BB6A').fontColor(Color.White)
              .borderRadius(8).padding({ left: 20, right: 20 })
              .onClick(() => { this.handleChangePassword(); })
          }.width('100%')
        }
        .width('85%').backgroundColor(Color.White).borderRadius(16).padding(20)
      }
    }
    .width('100%').height('100%')
  }
}
