import { relationalStore } from '@kit.ArkData';

/**
 * 攻略数据模型
 */
export class Strategy {
  strategyId: string = ''
  title: string = ''
  content: string = ''
  cityId: string = ''
  userId: string = ''
  createTime: number = 0
  likeCount: number = 0
  collectCount: number = 0
  
  // 扩展字段（用于联查）
  username?: string = ''
  cityName?: string = ''
  isLiked?: boolean = false
  isCollected?: boolean = false

  constructor(strategyId: string = '', title: string = '', content: string = '',
              cityId: string = '', userId: string = '', createTime: number = 0, 
              likeCount: number = 0, collectCount: number = 0) {
    this.strategyId = strategyId
    this.title = title
    this.content = content
    this.cityId = cityId
    this.userId = userId
    this.createTime = createTime
    this.likeCount = likeCount
    this.collectCount = collectCount
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): Strategy {
    const strategy = new Strategy(
      resultSet.getString(resultSet.getColumnIndex('strategyId')),
      resultSet.getString(resultSet.getColumnIndex('title')),
      resultSet.getString(resultSet.getColumnIndex('content')),
      resultSet.getString(resultSet.getColumnIndex('cityId')),
      resultSet.getString(resultSet.getColumnIndex('userId')),
      resultSet.getLong(resultSet.getColumnIndex('createTime')),
      resultSet.getLong(resultSet.getColumnIndex('likeCount'))
    )
    
    // 尝试获取扩展字段
    try {
      strategy.username = resultSet.getString(resultSet.getColumnIndex('username'))
    } catch (e) {
      // 忽略不存在的字段
    }
    try {
      strategy.cityName = resultSet.getString(resultSet.getColumnIndex('cityName'))
    } catch (e) {
      // 忽略不存在的字段
    }
    
    return strategy
  }
}
