/**
 * 足迹数据模型（用于我的足迹页面展示）
 */
export class FootPrint {
  provinceName: string = ''
  cityName: string = ''
  strategyCount: number = 0
  photoCount: number = 0
  cityId: string = ''

  constructor(provinceName: string = '', cityName: string = '', 
              strategyCount: number = 0, photoCount: number = 0, cityId: string = '') {
    this.provinceName = provinceName
    this.cityName = cityName
    this.strategyCount = strategyCount
    this.photoCount = photoCount
    this.cityId = cityId
  }
}
