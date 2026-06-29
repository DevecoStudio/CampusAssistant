import { WeatherPage } from './WeatherPage'
import { SchedulePage } from './SchedulePage'
import { MemoPage } from './MemoPage'
import { TimerPage } from './TimerPage'
import { ProfilePage } from './ProfilePage'

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0
  private tabsController: TabsController = new TabsController()

  @Builder TabIcon(icon: string, label: string, index: number) {
    Column() {
      Text(icon)
        .fontSize(22)
        .fontColor(this.currentIndex === index ? '#66BB6A' : '#BDBDBD')
      Text(label)
        .fontSize(10)
        .fontColor(this.currentIndex === index ? '#66BB6A' : '#BDBDBD')
        .margin({ top: 2 })
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .width('100%')
  }

  build() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
      TabContent() {
        WeatherPage()
      }
      .tabBar(this.TabIcon('☁️', '天气', 0))

      TabContent() {
        SchedulePage()
      }
      .tabBar(this.TabIcon('📅', '课表', 1))

      TabContent() {
        MemoPage()
      }
      .tabBar(this.TabIcon('📝', '备忘', 2))

      TabContent() {
        TimerPage()
      }
      .tabBar(this.TabIcon('⏱️', '计时', 3))

      TabContent() {
        ProfilePage()
      }
      .tabBar(this.TabIcon('👤', '我的', 4))
    }
    .barWidth('100%')
    .barHeight(56)
    .scrollable(false)
    .onChange((index: number) => {
      this.currentIndex = index
    })
  }
}
