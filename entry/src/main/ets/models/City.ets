import { relationalStore } from '@kit.ArkData';

/**
 * 城市数据模型
 */
export class City {
  cityId: string = ''
  cityName: string = ''
  provinceId: string = ''
  cityIntro: string = ''

  constructor(cityId: string = '', cityName: string = '', 
              provinceId: string = '', cityIntro: string = '') {
    this.cityId = cityId
    this.cityName = cityName
    this.provinceId = provinceId
    this.cityIntro = cityIntro
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): City {
    return new City(
      resultSet.getString(resultSet.getColumnIndex('cityId')),
      resultSet.getString(resultSet.getColumnIndex('cityName')),
      resultSet.getString(resultSet.getColumnIndex('provinceId')),
      resultSet.getString(resultSet.getColumnIndex('cityIntro'))
    )
  }
}
