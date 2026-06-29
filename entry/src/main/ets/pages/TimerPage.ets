import timerViewModel, { TimerRecord } from '../viewmodel/TimerViewModel';
import { common } from '@kit.AbilityKit';

@Component
export struct TimerPage {
  @State timerMode: string = 'countdown';    // 'countdown' | 'stopwatch'
  @State timerState: string = 'idle';        // 'idle' | 'running' | 'paused'
  @State displaySeconds: number = 1500;       // 25min default for countdown
  @State elapsedSeconds: number = 0;          // stopwatch elapsed
  @State records: TimerRecord[] = [];
  @State isLoading: boolean = true;
  private timerId: number = -1;

  quickDurations: number[] = [25, 30, 45, 60]; // minutes

  async loadData() {
    let context = getContext(this) as common.UIAbilityContext;
    await timerViewModel.initDatabase(context);
    this.records = await timerViewModel.loadRecent(10);
    this.isLoading = false;
  }

  aboutToAppear() {
    this.loadData();
  }

  aboutToDisappear() {
    this.stopTimer();
  }

  // === 计时器核心逻辑 ===

  startTimer() {
    if (this.timerState === 'running') return;

    this.timerState = 'running';
    this.timerId = setInterval(() => {
      if (this.timerMode === 'countdown') {
        if (this.displaySeconds > 0) {
          this.displaySeconds--;
        }
        if (this.displaySeconds <= 0) {
          this.stopTimer();
          this.onCountdownEnd();
        }
      } else {
        this.elapsedSeconds++;
      }
    }, 1000);
  }

  stopTimer() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  pauseTimer() {
    this.stopTimer();
    this.timerState = 'paused';
  }

  resumeTimer() {
    this.startTimer();
  }

  resetTimer() {
    this.stopTimer();
    this.timerState = 'idle';
    if (this.timerMode === 'countdown') {
      this.displaySeconds = 1500; // 25min
    } else {
      this.elapsedSeconds = 0;
    }
  }

  async stopAndSave() {
    this.stopTimer();
    this.timerState = 'idle';
    let duration = this.timerMode === 'countdown'
      ? (1500 - this.displaySeconds)
      : this.elapsedSeconds;
    let record = new TimerRecord();
    record.mode = this.timerMode;
    record.duration = duration;
    await timerViewModel.insert(record);
    this.records = await timerViewModel.loadRecent(10);
    if (this.timerMode === 'countdown') {
      this.displaySeconds = 1500;
    } else {
      this.elapsedSeconds = 0;
    }
  }

  async onCountdownEnd() {
    this.timerState = 'idle';
    let record = new TimerRecord();
    record.mode = 'countdown';
    record.duration = 1500; // full duration
    await timerViewModel.insert(record);
    this.records = await timerViewModel.loadRecent(10);
    this.displaySeconds = 1500;
    AlertDialog.show({
      title: '⏰ 时间到！',
      message: '恭喜完成一次专注学习！',
      primaryButton: { value: '好的', action: () => {} }
    });
  }

  // === 格式化 ===

  formatTime(totalSeconds: number): string {
    let mins = Math.floor(totalSeconds / 60);
    let secs = totalSeconds % 60;
    let minStr = mins < 10 ? '0' + mins : mins.toString();
    let secStr = secs < 10 ? '0' + secs : secs.toString();
    return minStr + ':' + secStr;
  }

  formatRecordDate(isoStr: string): string {
    if (isoStr.length < 16) return isoStr;
    return isoStr.substring(0, 10) + ' ' + isoStr.substring(11, 16);
  }

  setQuickDuration(minutes: number) {
    if (this.timerState !== 'idle') return;
    this.displaySeconds = minutes * 60;
  }

  getDisplaySeconds(): number {
    if (this.timerMode === 'countdown') {
      return this.displaySeconds;
    }
    return this.elapsedSeconds;
  }

  getModeLabel(): string {
    if (this.timerMode === 'countdown') {
      return '🎯 倒计时';
    }
    return '⏱️ 正计时';
  }

  getRecordEmoji(mode: string): string {
    if (mode === 'countdown') return '🎯';
    return '⏱️';
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('⏱️ 自习计时')
          .fontSize(22)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]]
      })

      Column() {
        // 模式切换
        Row() {
          Button('🎯 倒计时')
            .fontSize(14)
            .height(36)
            .backgroundColor(this.timerMode === 'countdown' ? '#66BB6A' : '#F5F5F5')
            .fontColor(this.timerMode === 'countdown' ? Color.White : '#999999')
            .borderRadius(8)
            .layoutWeight(1)
            .margin({ right: 8 })
            .onClick(() => {
              if (this.timerState === 'idle') {
                this.timerMode = 'countdown';
                this.displaySeconds = 1500;
                this.elapsedSeconds = 0;
              }
            })
          Button('⏱️ 正计时')
            .fontSize(14)
            .height(36)
            .backgroundColor(this.timerMode === 'stopwatch' ? '#66BB6A' : '#F5F5F5')
            .fontColor(this.timerMode === 'stopwatch' ? Color.White : '#999999')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              if (this.timerState === 'idle') {
                this.timerMode = 'stopwatch';
                this.displaySeconds = 1500;
                this.elapsedSeconds = 0;
              }
            })
        }
        .width('100%')
        .padding(16)

        // 大数字显示
        Column() {
          Text(this.formatTime(this.getDisplaySeconds()))
            .fontSize(56)
            .fontColor('#333333')
            .fontWeight(FontWeight.Bold)
            .fontFamily('monospace')
          Text(this.getModeLabel())
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
        .width('100%')
        .padding({ top: 20, bottom: 20 })

        // 快捷时长（仅倒计时）
        if (this.timerMode === 'countdown' && this.timerState === 'idle') {
          Row() {
            ForEach(this.quickDurations, (min: number) => {
              Button(`${min} min`)
                .fontSize(13)
                .height(32)
                .backgroundColor('#F5F5F5')
                .fontColor('#666666')
                .borderRadius(8)
                .margin({ left: 4, right: 4 })
                .onClick(() => { this.setQuickDuration(min); })
            }, (min: number) => min.toString())
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .padding({ bottom: 12 })
        }

        // 操作按钮
        Row() {
          if (this.timerState === 'idle') {
            Button('▶ 开始')
              .fontSize(16)
              .backgroundColor('#66BB6A')
              .fontColor(Color.White)
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .margin({ right: 8 })
              .onClick(() => { this.startTimer(); })
          } else if (this.timerState === 'running') {
            Button('⏸ 暂停')
              .fontSize(16)
              .backgroundColor('#FFB74D')
              .fontColor(Color.White)
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .margin({ right: 8 })
              .onClick(() => { this.pauseTimer(); })
            Button('⏹ 停止')
              .fontSize(16)
              .backgroundColor('#FF5252')
              .fontColor(Color.White)
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .margin({ left: 8 })
              .onClick(() => { this.stopAndSave(); })
          } else if (this.timerState === 'paused') {
            Button('▶ 继续')
              .fontSize(16)
              .backgroundColor('#66BB6A')
              .fontColor(Color.White)
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .margin({ right: 8 })
              .onClick(() => { this.resumeTimer(); })
            Button('🔄 重置')
              .fontSize(16)
              .backgroundColor('#FF5252')
              .fontColor(Color.White)
              .borderRadius(12)
              .height(48)
              .layoutWeight(1)
              .margin({ left: 8 })
              .onClick(() => { this.resetTimer(); })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)

      // 历史记录
      Column() {
        Text('── 历史记录 ──')
          .fontSize(13)
          .fontColor('#CCCCCC')
          .margin({ top: 8, bottom: 8 })
          .alignSelf(ItemAlign.Center)

        if (this.records.length === 0) {
          Text('暂无记录')
            .fontSize(13)
            .fontColor('#CCCCCC')
            .margin({ top: 20 })
        } else {
          Scroll() {
            Column() {
              ForEach(this.records, (record: TimerRecord) => {
                Row() {
                  Text(this.getRecordEmoji(record.mode))
                    .fontSize(16)
                    .margin({ right: 8 })
                  Text(record.mode === 'countdown' ? '倒计时' : '正计时')
                    .fontSize(13)
                    .fontColor('#666666')
                  Blank()
                  Text(this.formatTime(record.duration))
                    .fontSize(14)
                    .fontColor('#333333')
                    .fontWeight(FontWeight.Medium)
                    .fontFamily('monospace')
                    .margin({ right: 12 })
                  Text(this.formatRecordDate(record.createdAt))
                    .fontSize(11)
                    .fontColor('#CCCCCC')
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              }, (record: TimerRecord) => record.id.toString())
            }
            .width('100%')
          }
          .height(180)
          .scrollBar(BarState.Auto)
        }
      }
      .width('100%')
      .backgroundColor(Color.White)
      .border({ width: { top: 1 }, color: '#EEEEEE' })
      .padding({ bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
