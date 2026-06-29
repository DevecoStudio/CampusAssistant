import { router } from '@kit.ArkUI';

@Entry
@Component
struct AboutPage {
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

        Text('关于校园助手')
          .fontSize(20)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank().width(56)
      }
      .width('100%')
      .padding(16)

      Column() {
        // Logo + 版本
        Text('🎓')
          .fontSize(64)
          .margin({ bottom: 12 })

        Text('校园助手 v1.0.0')
          .fontSize(20)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 6 })

        Text('专为大学生打造的一站式校园工具')
          .fontSize(14)
          .fontColor('#999999')
      }
      .width('100%')
      .padding({ top: 40, bottom: 32 })
      .alignItems(HorizontalAlign.Center)

      // 技术栈
      Column() {
        Row() {
          Text('📱').fontSize(16).margin({ right: 10 })
          Text('基于 HarmonyOS API 12')
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })

        Row() {
          Text('🛠️').fontSize(16).margin({ right: 10 })
          Text('使用 ArkTS + RelationalStore')
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })

        Row() {
          Text('🌤️').fontSize(16).margin({ right: 10 })
          Text('天气数据来自 高德开放平台')
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })
      }
      .width('85%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .padding(20)
      .margin({ bottom: 24 })

      // 开发者
      Column() {
        Text('开发者：黄超')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 6 })
        Text('感谢所有用户的支持 ❤️')
          .fontSize(13)
          .fontColor('#CCCCCC')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
