import {WeatherModel}from "../viewmodel/WeatherModel"
import http from '@ohos.net.http'

class getWeatherUtil{
  getWeather(cityCode:number){
    return new Promise<WeatherModel>((resolve,reject)=>{
      let request = http.createHttp()
      let url=`https://restapi.amap.com/v3/weather/weatherInfo?city=${cityCode}&key=f2a6bdd6853ce3a7112ba3b98e32649b&extensions=all`
      let result = request.request(url)
      result.then((res)=>{
        if(res.responseCode===200){
          console.log(res.result.toString())
          resolve(JSON.parse(res.result.toString()))
        } else {
          reject(new Error(`HTTP request failed with code: ${res.responseCode}`))
        }
      }).catch((err: Error)=>{
        console.log(err.toString())
        reject(err)
      })
    })
  }
  async getWeathers(cityCodes:Array<number>){
    let promises:Array<Promise<WeatherModel>>=[]
    let weatherModels:Array<WeatherModel>=[]
    for (let i = 0; i < cityCodes.length; i++) {
      promises.push(this.getWeather(cityCodes[i]))
    }
    try {
      let result = await Promise.all(promises)
      for(const element of result){
        console.log(element.forecasts[0].city)
      }
      weatherModels = result
    } catch (err) {
      console.log(`Failed to fetch weather data: ${err}`)
    }
    return weatherModels
  }
}
let getweatherUtil = new getWeatherUtil()
export default getweatherUtil as getWeatherUtil