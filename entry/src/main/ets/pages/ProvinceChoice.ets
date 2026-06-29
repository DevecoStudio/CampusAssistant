import { router } from '@kit.ArkUI';

@Entry
@Component
struct ProvinceChoice {
  @State Allprovince:Array<string> = ["北京市","天津市","河北省","山西省","内蒙古自治区","辽宁省","吉林省","黑龙江省","上海市","江苏省","浙江省","安徽省","福建省","江西省","山东省","河南省","湖北省","湖南省","广东省","广西壮族自治区","海南省","重庆市","四川省","贵州省","云南省","西藏自治区","陕西省","甘肃省","青海省","宁夏回族自治区","新疆维吾尔自治区","香港特别行政区","澳门特别行政区"]
  @State cityCodeList: number[] = []
  @State cityNameList: string[] = []
  @State cityName:string=""
  onPageShow(){
    let params = router.getParams() as Record<number,string[]>
    if(params){
      this.cityCodeList = params["codes"]
      this.cityNameList = params["names"]
    }
  }
  build() {
    Column() {
      Row() {
        Text("选择省份列表").fontSize(35).fontColor(Color.Black)
        Blank()
        Button("返回").fontSize(26).backgroundColor("")
          .onClick(()=>{
            router.back()
          })
      }.height("10%").width("95%")

      Column() {
        List() {
          ForEach(this.Allprovince, (name: string) => {
            ListItem() {
              Column() {
                Row() {
                  Text(name).fontSize(35).fontColor(Color.White).width("60%").margin({ top: 20, left: 30 })
                  Blank()
                  Button("选择").fontSize(18)
                    .margin({right:5})
                    .onClick(()=>{
                      this.cityName=name
                      console.log(this.cityName)
                      router.pushUrl({
                        url:"pages/AddCity",
                        params:{
                          codes:this.cityCodeList,
                          names:this.cityNameList,
                          cityN:this.cityName
                        }
                      })
                    })
                }.width("100%")

                Blank()
                Divider().strokeWidth(5)
              }.height(90).width("100%").margin({ top: 20 })
            }
          })
        }.width("100%").height("90%")
      }
    }.width("100%").height("100%").backgroundColor("#87CEEB")
  }
}