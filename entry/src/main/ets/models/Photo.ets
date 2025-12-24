import { relationalStore } from '@kit.ArkData';

/**
 * 图片数据模型
 */
export class Photo {
  photoId: string = ''
  photoPath: string = ''
  description: string = ''
  cityId: string = ''
  userId: string = ''
  createTime: number = 0
  
  // 扩展字段
  cityName?: string = ''
  username?: string = ''

  constructor(photoId: string = '', photoPath: string = '', description: string = '',
              cityId: string = '', userId: string = '', createTime: number = 0) {
    this.photoId = photoId
    this.photoPath = photoPath
    this.description = description
    this.cityId = cityId
    this.userId = userId
    this.createTime = createTime
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): Photo {
    const photo = new Photo(
      resultSet.getString(resultSet.getColumnIndex('photoId')),
      resultSet.getString(resultSet.getColumnIndex('photoPath')),
      resultSet.getString(resultSet.getColumnIndex('description')),
      resultSet.getString(resultSet.getColumnIndex('cityId')),
      resultSet.getString(resultSet.getColumnIndex('userId')),
      resultSet.getLong(resultSet.getColumnIndex('createTime'))
    )
    
    // 尝试获取扩展字段
    try {
      photo.cityName = resultSet.getString(resultSet.getColumnIndex('cityName'))
    } catch (e) {
      // 忽略不存在的字段
    }
    try {
      photo.username = resultSet.getString(resultSet.getColumnIndex('username'))
    } catch (e) {
      // 忽略不存在的字段
    }
    
    return photo
  }
}
