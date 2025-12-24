import { relationalStore } from '@kit.ArkData';

/**
 * 省份数据模型
 */
export class Province {
  provinceId: string = ''
  provinceName: string = ''

  constructor(provinceId: string = '', provinceName: string = '') {
    this.provinceId = provinceId
    this.provinceName = provinceName
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): Province {
    return new Province(
      resultSet.getString(resultSet.getColumnIndex('provinceId')),
      resultSet.getString(resultSet.getColumnIndex('provinceName'))
    )
  }
}
