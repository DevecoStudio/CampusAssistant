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
        Button('← 返回')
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
