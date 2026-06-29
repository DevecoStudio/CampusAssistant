import { cityView } from '../view/cityView'
import getweatherUtil from '../viewmodel/getWeatherUtil'
import { WeatherModel } from '../viewmodel/WeatherModel'
import locationUtil from '../viewmodel/LocationUtil'
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Component
export struct WeatherPage {
  @State cityCodeList: number[] = [441200, 120000]
  @State cityNameList: string[] = []
  @State cityWeatherList: Array<WeatherModel> = []
  @State cityIndex: number = 0
  @State currentCity: string = '肇庆市'
  @State locationGranted: boolean = false
  @State showLocationBanner: boolean = false
  @State isLoading: boolean = true
  tabController: TabsController = new TabsController()

  @Builder tabBulid(index: number) {
    Circle({ width: 8, height: 8 })
      .fill(this.cityIndex === index ? '#66BB6A' : Color.Gray)
      .opacity(0.5)
  }

  // === 定位逻辑 ===
  async checkLocationAndLoadWeather() {
    let hasPermission = await locationUtil.checkPermission()
    if (hasPermission) {
      this.locationGranted = true
      try {
        let location = await locationUtil.getCurrentLocation()
        let geoInfo = await locationUtil.reverseGeocode(location.latitude, location.longitude)
        if (geoInfo.cityName && geoInfo.adcode) {
          this.currentCity = geoInfo.cityName
          let adcodeNum = parseInt(geoInfo.adcode)
          if (!isNaN(adcodeNum) && !this.cityCodeList.includes(adcodeNum)) {
            this.cityCodeList = [adcodeNum, ...this.cityCodeList]
          }
        }
      } catch (err) {
        console.log(`Location failed: ${err}`)
      }
    } else {
      // 尝试请求权限
      let context = getContext(this) as common.UIAbilityContext
      let granted = await locationUtil.requestPermission(context)
      if (granted) {
        this.locationGranted = true
        try {
          let location = await locationUtil.getCurrentLocation()
          let geoInfo = await locationUtil.reverseGeocode(location.latitude, location.longitude)
          if (geoInfo.cityName && geoInfo.adcode) {
            this.currentCity = geoInfo.cityName
            let adcodeNum = parseInt(geoInfo.adcode)
            if (!isNaN(adcodeNum) && !this.cityCodeList.includes(adcodeNum)) {
              this.cityCodeList = [adcodeNum, ...this.cityCodeList]
            }
          }
        } catch (err) {
          console.log(`Location failed after grant: ${err}`)
        }
      } else {
        this.showLocationBanner = true
      }
    }
    this.initDate()
  }

  aboutToAppear() {
    this.checkLocationAndLoadWeather()
  }

  onPageShow() {
    // 检查从 AddCity 返回的城市数据（通过 AppStorage 传递）
    let codes = AppStorage.get<number[]>('updatedCodes')
    let names = AppStorage.get<string[]>('updatedNames')
    if (codes && names) {
      this.cityCodeList = codes
      this.cityNameList = names
      this.cityWeatherList = []
      this.cityIndex = 0
      AppStorage.delete('updatedCodes')
      AppStorage.delete('updatedNames')
      this.initDate()
    }
  }

  async initDate() {
    this.isLoading = true
    let result: Array<WeatherModel> = await getweatherUtil.getWeathers(this.cityCodeList)
    this.cityWeatherList = []
    this.cityNameList = []
    for (let i = 0; i < result.length; i++) {
      this.cityWeatherList.push(result[i])
      let cityName = result[i].forecasts[0].city
      this.cityNameList.push(cityName)
    }
    if (this.cityNameList.length > 0 && this.cityIndex < this.cityNameList.length) {
      this.currentCity = this.cityNameList[this.cityIndex]
    }
    this.isLoading = false
  }

  build() {
    Column() {
      // 定位提示横幅
      if (this.showLocationBanner) {
        Row() {
          Text('📍 无法获取位置，请手动选择城市')
            .fontSize(13)
            .fontColor('#FFFFFF')
        }
        .width('100%')
        .height(36)
        .backgroundColor('#FF9800')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          router.pushUrl({
            url: 'pages/ProvinceChoice',
            params: {
              codes: this.cityCodeList,
              names: this.cityNameList
            }
          })
        })
      }

      // 头部：城市名 + 按钮
      Row() {
        Row() {
          Text(this.currentCity)
            .fontSize(22)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)
          Text(' ▼')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .opacity(0.7)
        }
        .onClick(() => {
          router.pushUrl({
            url: 'pages/ProvinceChoice',
            params: {
              codes: this.cityCodeList,
              names: this.cityNameList
            }
          })
        })

        Blank()

        Button() {
          Image($r('app.media.back')).width(24).height(24)
        }
        .fontSize(25)
        .fontColor(Color.White)
        .backgroundColor('transparent')
        .margin({ bottom: 0 })
        .onClick(() => {
          router.back()
        })

        Button() {
          Image($r('app.media.open')).width(24).height(24)
        }
        .fontSize(25)
        .fontColor(Color.White)
        .backgroundColor('transparent')
        .bindMenu([
          {
            value: '添加天气',
            action: () => {
              router.pushUrl({
                url: 'pages/ProvinceChoice',
                params: {
                  codes: this.cityCodeList,
                  names: this.cityNameList
                }
              })
            }
          },
          {
            value: '删除天气',
            action: () => {
              if (this.cityNameList.length === 0) return
              AlertDialog.show({
                title: '删除',
                message: `你确定要删除${this.cityNameList[this.cityIndex]}吗`,
                primaryButton: {
                  value: '确定',
                  action: () => {
                    this.cityNameList = this.cityNameList.filter((item, index) => index !== this.cityIndex)
                    this.cityCodeList = this.cityCodeList.filter((item, index) => index !== this.cityIndex)
                    this.cityWeatherList = this.cityWeatherList.filter((item, index) => index !== this.cityIndex)
                    if (this.cityIndex >= this.cityWeatherList.length && this.cityIndex > 0) {
                      this.cityIndex = this.cityWeatherList.length - 1
                    }
                    if (this.cityWeatherList.length === 0) {
                      this.cityCodeList = [441200]
                      this.currentCity = '肇庆市'
                      this.initDate()
                    }
                  }
                },
                secondaryButton: {
                  value: '取消',
                  action: () => {}
                }
              })
            }
          }
        ])
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      // 加载中状态
      if (this.isLoading && this.cityWeatherList.length === 0) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#66BB6A')
          Text('加载天气数据中...')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .opacity(0.8)
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.cityWeatherList.length === 0) {
        // 空状态
        Column() {
          Text('☁️')
            .fontSize(64)
            .margin({ bottom: 12 })
          Text('暂无天气数据')
            .fontSize(18)
            .fontColor('#FFFFFF')
          Button('重试')
            .fontSize(14)
            .backgroundColor('#66BB6A')
            .fontColor(Color.White)
            .borderRadius(20)
            .padding({ left: 24, right: 24 })
            .margin({ top: 16 })
            .onClick(() => {
              this.initDate()
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 天气内容
        Tabs({ barPosition: BarPosition.Start, controller: this.tabController }) {
          ForEach(this.cityWeatherList, (cityWeather: WeatherModel) => {
            TabContent() {
              cityView({ casts: cityWeather.forecasts[0].casts })
            }
            .tabBar(this.tabBulid(this.cityWeatherList.findIndex((obj => obj === cityWeather))))
          })
        }
        .barWidth(30)
        .barHeight(40)
        .layoutWeight(1)
        .onChange((index: number) => {
          this.cityIndex = index
          if (index < this.cityNameList.length) {
            this.currentCity = this.cityNameList[index]
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#66BB6A', 0.0], ['#81C784', 0.3], ['#A5D6A7', 1.0]]
    })
  }
}
