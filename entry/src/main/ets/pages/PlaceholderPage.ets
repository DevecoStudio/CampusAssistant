// entry/src/main/ets/pages/PlaceholderPage.ets
@Component
export struct PlaceholderPage {
  @Prop icon: string = '📅'
  @Prop title: string = ''
  @Prop subtitle: string = '敬请期待'

  build() {
    Column() {
      Text(this.icon)
        .fontSize(64)
        .margin({ bottom: 16 })

      Text(this.title)
        .fontSize(22)
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)

      Text(this.subtitle)
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F5F5')
  }
}
