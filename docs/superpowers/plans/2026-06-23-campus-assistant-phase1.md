# 校园助手 APP — Phase 1 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将天气应用重构为校园助手 APP 第一阶段：建立底部 5 Tab 主框架，实现定位天气模块，其余 Tab 占位。

**Architecture:** MainPage 作为 Tab 宿主嵌入 5 个子组件；WeatherPage 从 Index.ets 重构而来，增加定位权限检查和定位→逆地理→天气流程；占位 Tab 使用通用 PlaceholderPage；跨页面数据通过 AppStorage 传递。

**Tech Stack:** HarmonyOS API 12, ArkTS strict mode, @kit.LocationKit, @kit.AbilityKit, @ohos.net.http

---

## 文件结构

| 操作 | 文件 | 职责 |
|------|------|------|
| **新建** | `pages/MainPage.ets` | 底部 5 Tab 宿主，路由入口 |
| **新建** | `pages/WeatherPage.ets` | 天气 Tab：定位权限、天气展示、多城切换 |
| **新建** | `pages/PlaceholderPage.ets` | 占位页：图标 + 标题 + "敬请期待" |
| **新建** | `viewmodel/LocationUtil.ets` | 定位权限检查/请求、获取位置、逆地理编码 |
| **修改** | `pages/AddCity.ets` | 完成按钮改用 AppStorage 传数据 + router.back |
| **修改** | `module.json5` | 添加 LOCATION / APPROXIMATELY_LOCATION 权限 |
| **修改** | `main_pages.json` | Index → MainPage |
| **修改** | `EntryAbility.ets` | loadContent 入口改为 pages/MainPage |
| **删除** | `pages/Index.ets` | 功能已迁移至 WeatherPage + MainPage |

---

### Task 1: 新建 PlaceholderPage 通用占位组件

**Files:**
- Create: `entry/src/main/ets/pages/PlaceholderPage.ets`

- [ ] **Step 1: 创建 PlaceholderPage 组件**

```typescript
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
```

- [ ] **Step 2: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功（PlaceholderPage 无依赖错误）

---

### Task 2: 新建 LocationUtil 定位工具类

**Files:**
- Create: `entry/src/main/ets/viewmodel/LocationUtil.ets`

- [ ] **Step 1: 创建 LocationUtil**

```typescript
// entry/src/main/ets/viewmodel/LocationUtil.ets
import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, Permissions, bundleManager, common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import http from '@ohos.net.http';

const AMAP_KEY = 'f2a6bdd6853ce3a7112ba3b98e32649b';

class LocationUtil {
  /**
   * 检查是否已授予定位权限
   */
  async checkPermission(): Promise<boolean> {
    try {
      let atManager = abilityAccessCtrl.createAtManager();
      let bundleInfo = await bundleManager.getBundleInfoForSelf(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION
      );
      let tokenID = bundleInfo.appInfo.accessTokenId;
      let grantStatus = await atManager.checkAccessToken(
        tokenID,
        'ohos.permission.APPROXIMATELY_LOCATION'
      );
      return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (err) {
      console.log(`checkPermission error: ${err}`);
      return false;
    }
  }

  /**
   * 请求定位权限（弹出系统授权弹窗）
   */
  async requestPermission(context: common.UIAbilityContext): Promise<boolean> {
    try {
      let atManager = abilityAccessCtrl.createAtManager();
      let permissions: Array<Permissions> = [
        'ohos.permission.APPROXIMATELY_LOCATION',
        'ohos.permission.LOCATION'
      ];
      let result = await atManager.requestPermissionsFromUser(context, permissions);
      return result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (err) {
      console.log(`requestPermission error: ${err}`);
      return false;
    }
  }

  /**
   * 获取当前定位坐标，5 秒超时
   */
  async getCurrentLocation(): Promise<{ latitude: number; longitude: number }> {
    return new Promise((resolve, reject) => {
      let requestInfo: geoLocationManager.CurrentLocationRequest = {
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        maxAccuracy: 0,
        timeoutMs: 5000
      };
      geoLocationManager.getCurrentLocation(
        requestInfo,
        (err: BusinessError, location: geoLocationManager.Location) => {
          if (err) {
            reject(err);
          } else {
            resolve({
              latitude: location.latitude,
              longitude: location.longitude
            });
          }
        }
      );
    });
  }

  /**
   * 逆地理编码：坐标 → 城市名 + adcode
   */
  async reverseGeocode(latitude: number, longitude: number): Promise<{ cityName: string; adcode: string }> {
    let request = http.createHttp();
    let url = `https://restapi.amap.com/v3/geocode/regeo?location=${longitude},${latitude}&key=${AMAP_KEY}`;
    let response = await request.request(url);
    if (response.responseCode === 200) {
      let data = JSON.parse(response.result.toString());
      let regeocode = data.regeocode;
      if (regeocode && regeocode.addressComponent) {
        let component = regeocode.addressComponent;
        let city = component.city;
        if (!city || city.length === 0) {
          city = component.province;
        }
        let adcode = component.adcode;
        return { cityName: city, adcode: adcode };
      }
    }
    throw new Error('Reverse geocode failed');
  }
}

export default new LocationUtil();
```

- [ ] **Step 2: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 3: 新建 WeatherPage 天气页面组件

**Files:**
- Create: `entry/src/main/ets/pages/WeatherPage.ets`

WeatherPage 是将 Index.ets 重构为组件形式，新增定位功能，更新为校园风格。

- [ ] **Step 1: 创建 WeatherPage 组件**

```typescript
// entry/src/main/ets/pages/WeatherPage.ets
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
    // 检查从 AddCity 返回的城市数据
    let codes = AppStorage.get<number[]>('updatedCodes')
    let names = AppStorage.get<string[]>('updatedNames')
    if (codes && names) {
      this.cityCodeList = codes
      this.cityNameList = names
      this.cityWeatherList = []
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
    if (this.cityNameList.length > 0) {
      this.currentCity = this.cityNameList[0]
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
                    this.cityNameList = this.cityNameList.filter(
                      (item, index) => index !== this.cityIndex
                    )
                    this.cityCodeList = this.cityCodeList.filter(
                      (item, index) => index !== this.cityCodeList.indexOf(
                        this.cityCodeList[this.cityIndex]
                      )
                    )
                    this.cityWeatherList = this.cityWeatherList.filter(
                      (item, index) => index !== this.cityIndex
                    )
                    if (this.cityIndex >= this.cityWeatherList.length && this.cityIndex > 0) {
                      this.cityIndex = this.cityWeatherList.length - 1
                    }
                    if (this.cityWeatherList.length === 0) {
                      this.cityCodeList = [441200]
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
            .fontColor('#999999')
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
            .fontColor('#999999')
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
```

- [ ] **Step 2: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 4: 新建 MainPage 主框架页面

**Files:**
- Create: `entry/src/main/ets/pages/MainPage.ets`

- [ ] **Step 1: 创建 MainPage 作为底部 Tab 宿主**

```typescript
// entry/src/main/ets/pages/MainPage.ets
import { WeatherPage } from './WeatherPage'
import { PlaceholderPage } from './PlaceholderPage'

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
        PlaceholderPage({ icon: '📅', title: '课程表', subtitle: '敬请期待' })
      }
      .tabBar(this.TabIcon('📅', '课表', 1))

      TabContent() {
        PlaceholderPage({ icon: '📝', title: '备忘录', subtitle: '敬请期待' })
      }
      .tabBar(this.TabIcon('📝', '备忘', 2))

      TabContent() {
        PlaceholderPage({ icon: '⏱️', title: '自习计时', subtitle: '敬请期待' })
      }
      .tabBar(this.TabIcon('⏱️', '计时', 3))

      TabContent() {
        PlaceholderPage({ icon: '👤', title: '个人中心', subtitle: '敬请期待' })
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
```

- [ ] **Step 2: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 5: 修改 AddCity 导航 — 使用 AppStorage + router.back

**Files:**
- Modify: `entry/src/main/ets/pages/AddCity.ets`

- [ ] **Step 1: 修改 AddCity "完成" 按钮的导航逻辑**

修改 `AddCity.ets` 中的 build 方法里 "完成" 按钮的 onClick：

定位到 AddCity.ets 第 242-252 行（"完成" 按钮），将：

```typescript
          .onClick(()=>{
            router.back({
              url:"pages/Index",
              params:{
                codes:this.cityCodeList,
                names:this.cityNameList
              }
            })
          })
```

替换为：

```typescript
          .onClick(()=>{
            AppStorage.setOrCreate('updatedCodes', this.cityCodeList)
            AppStorage.setOrCreate('updatedNames', this.cityNameList)
            router.back()
          })
```

- [ ] **Step 2: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 6: 添加定位权限到 module.json5

**Files:**
- Modify: `entry/src/main/module.json5`

- [ ] **Step 1: 添加定位权限**

在 `module.json5` 的 `requestPermissions` 数组中（当前有 INTERNET），追加两个定位权限：

定位到 `entry/src/main/module.json5` 第 14-18 行，将：

```json5
    "requestPermissions": [
      {
        "name": "ohos.permission.INTERNET"
      }
    ],
```

替换为：

```json5
    "requestPermissions": [
      {
        "name": "ohos.permission.INTERNET"
      },
      {
        "name": "ohos.permission.APPROXIMATELY_LOCATION",
        "reason": "$string:location_reason"
      },
      {
        "name": "ohos.permission.LOCATION",
        "reason": "$string:location_reason"
      }
    ],
```

- [ ] **Step 2: 添加权限说明文案**

检查 `entry/src/main/resources/base/element/string.json` 是否存在，若不存在则创建；若存在则在其中添加：

```json
{
  "string": [
    {
      "name": "location_reason",
      "value": "用于获取您的位置以提供本地天气信息"
    }
  ]
}
```

---

### Task 7: 更新路由配置和入口

**Files:**
- Modify: `entry/src/main/resources/base/profile/main_pages.json`
- Modify: `entry/src/main/ets/entryability/EntryAbility.ets`

- [ ] **Step 1: 更新 main_pages.json 路由表**

将 `entry/src/main/resources/base/profile/main_pages.json` 中的 `Index` 替换为 `MainPage`：

```json
{
  "src": [
    "pages/MainPage",
    "pages/ProvinceChoice",
    "pages/AddCity"
  ]
}
```

- [ ] **Step 2: 更新 EntryAbility 入口**

修改 `entry/src/main/ets/entryability/EntryAbility.ets` 第 18 行，将：

```typescript
windowStage.loadContent('pages/Index', (err) => {
```

改为：

```typescript
windowStage.loadContent('pages/MainPage', (err) => {
```

- [ ] **Step 3: 验证编译**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 8: 删除废弃的 Index.ets

**Files:**
- Delete: `entry/src/main/ets/pages/Index.ets`

- [ ] **Step 1: 删除 Index.ets**

```powershell
Remove-Item "D:\MyApplication3\entry\src\main\ets\pages\Index.ets"
```

- [ ] **Step 2: 验证编译（确保删除后无引用错误）**

```powershell
cd D:\MyApplication3
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: 编译成功

---

### Task 9: 全量验证

- [ ] **Step 1: 完整构建**

```powershell
cd D:\MyApplication3
hvigorw clean
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

Expected: BUILD SUCCESSFUL

- [ ] **Step 2: 检查所有新建文件存在**

```powershell
$files = @(
  'entry/src/main/ets/pages/MainPage.ets',
  'entry/src/main/ets/pages/WeatherPage.ets',
  'entry/src/main/ets/pages/PlaceholderPage.ets',
  'entry/src/main/ets/viewmodel/LocationUtil.ets'
)
foreach ($f in $files) {
  if (Test-Path "D:\MyApplication3\$f") {
    Write-Host "OK: $f"
  } else {
    Write-Host "MISSING: $f"
  }
}
```

Expected: 4 个文件全部 OK

- [ ] **Step 3: 确认 Index.ets 已删除**

```powershell
if (Test-Path "D:\MyApplication3\entry\src\main\ets\pages\Index.ets") {
  Write-Host "ERROR: Index.ets still exists"
} else {
  Write-Host "OK: Index.ets removed"
}
```

Expected: OK

- [ ] **Step 4: 检查权限配置完整**

读取 `entry/src/main/module.json5`，确认包含以下三项：
- `ohos.permission.INTERNET`
- `ohos.permission.APPROXIMATELY_LOCATION`
- `ohos.permission.LOCATION`

- [ ] **Step 5: 检查路由表正确**

读取 `entry/src/main/resources/base/profile/main_pages.json`，确认包含 `pages/MainPage` 且不包含 `pages/Index`

---

## 自审

| 检查项 | 状态 |
|--------|------|
| Spec 覆盖：主框架 Tab ✓ 定位权限流程 ✓ 天气页 ✓ 占位页 ✓ | ✅ |
| 无 TBD/TODO/placeholder 代码 | ✅ |
| 类型一致性：所有 import/export 匹配 | ✅ |
| 导航数据流：AppStorage 键名在 AddCity(写) 和 WeatherPage(读) 一致 | ✅ |
| 权限降级：拒绝后显示横幅 + 默认城市 | ✅ |
| 错误处理：定位超时/失败 → catch → 默认城市 | ✅ |
