import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, Permissions, bundleManager, common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import http from '@ohos.net.http';

const AMAP_KEY = 'f2a6bdd6853ce3a7112ba3b98e32649b';

/**
 * 定位结果
 */
class LocationResult {
  latitude: number = 0;
  longitude: number = 0;
}

/**
 * 逆地理编码结果
 */
class GeocodeResult {
  cityName: string = '';
  adcode: string = '';
}

/**
 * 高德逆地理编码 API 响应结构
 */
interface AmapAddressComponent {
  city: string;
  province: string;
  adcode: string;
  district: string;
  township: string;
}

interface AmapRegeocode {
  addressComponent: AmapAddressComponent;
  formatted_address: string;
}

interface AmapRegeoResponse {
  status: string;
  regeocode: AmapRegeocode;
}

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
  async getCurrentLocation(): Promise<LocationResult> {
    return new Promise<LocationResult>((resolve, reject) => {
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
            let result = new LocationResult();
            result.latitude = location.latitude;
            result.longitude = location.longitude;
            resolve(result);
          }
        }
      );
    });
  }

  /**
   * 逆地理编码：坐标 → 城市名 + adcode
   */
  async reverseGeocode(latitude: number, longitude: number): Promise<GeocodeResult> {
    let request = http.createHttp();
    let url = `https://restapi.amap.com/v3/geocode/regeo?location=${longitude},${latitude}&key=${AMAP_KEY}`;
    let response = await request.request(url);
    if (response.responseCode === 200) {
      let data: AmapRegeoResponse = JSON.parse(response.result.toString()) as AmapRegeoResponse;
      let regeocode: AmapRegeocode = data.regeocode;
      if (regeocode && regeocode.addressComponent) {
        let component: AmapAddressComponent = regeocode.addressComponent;
        let city: string = component.city;
        if (!city || city.length === 0) {
          city = component.province;
        }
        let result = new GeocodeResult();
        result.cityName = city;
        result.adcode = component.adcode;
        return result;
      }
    }
    throw new Error('Reverse geocode failed');
  }
}

export default new LocationUtil();
