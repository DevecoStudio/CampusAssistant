
import {casts} from "../viewmodel/casts"
import {forecasts} from "../viewmodel/forecasts"
@Component
export struct cityView{
  // 获取数据


  // 城市天气数据
  forecasts:Array<forecasts>=[]
  casts:Array<casts>=[]
  @Builder weatherImage(weather:string){
    if(weather==="晴"){
      Image($r('app.media.sunny')).width(30)
    }
    if(weather==="阴"){
      Image($r('app.media.windy')).width(30)
    }
    if(weather==="多云"){
      Image($r('app.media.cloudy')).width(30)
    }
    if(weather.includes("雨")){
      Image($r('app.media.rainy')).width(30)
    }
  }
  // 展示数据
  build() {
    Column(){
      ForEach(this.casts,(cast:casts)=>{
        if(this.casts[0]==cast){
          Row(){
            if (cast.dayweather === "晴") {
              Image($r('app.media.sunny')).width(260)
            }
            if (cast.dayweather === "阴") {
              Image($r('app.media.windy')).width(260)
            }
            if (cast.dayweather === "多云") {
              Image($r('app.media.cloudy')).width(260)
            }
            if (cast.dayweather.includes("雨")) {
              Image($r('app.media.rainy')).width(260)
            }
          }.height("30%")
          Column(){
            Row(){
              if(cast.dayweather===cast.nightweather) {
                Text(cast.dayweather + " ").fontSize(30).fontColor(Color.White).fontWeight(FontWeight.Bold)
              }
              else {
                Text(cast.dayweather + "转"+cast.nightweather+" ").fontSize(30).fontColor(Color.White).fontWeight(FontWeight.Bold)
              }
              Text(" "+cast.daytemp+"°C / "+cast.nighttemp+"°C").fontSize(30).fontColor(Color.White).fontWeight(FontWeight.Bold)
            }
            Row(){
              Text(cast.daywind+"风").fontSize(30).fontColor(Color.White).fontWeight(FontWeight.Bold)
              Text(cast.daypower+"级").fontSize(30).fontColor(Color.White).fontWeight(FontWeight.Bold)
            }
          }.margin({top:10})
        }
      })
      //   近期天气数据
      Column(){
        Text("近期天气").fontSize(26).margin({top:40}).offset({x:-83}).fontColor(Color.White)
        Row(){
          ForEach(this.casts,(cast:casts)=>{
            Column(){
              Text(cast.date.substring(5))
              this.weatherImage(cast.dayweather)
              Text(cast.daytemp.toString())
              Line()
                .width(20).height(80).startPoint([10,0])
                .endPoint([10,70]).stroke(Color.Black)
                .strokeWidth(3).strokeDashArray([10,3])

              Text(cast.nighttemp.toString())
              this.weatherImage(cast.nightweather)
            }
          })
        }.width("80%")
        .height("70%")
        .backgroundColor("#ffbab8b8")
        .opacity(0.5)
        .justifyContent(FlexAlign.SpaceAround)
      }.width("100%").height("45%")
    }.width("100%").height("100%")
  }
}