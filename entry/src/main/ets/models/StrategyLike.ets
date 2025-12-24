import { relationalStore } from '@kit.ArkData';

/**
 * 攻略点赞数据模型
 */
export class StrategyLike {
  likeId: string = ''
  strategyId: string = ''
  userId: string = ''
  isLiked: boolean = false
  likeTime: number = 0

  constructor(likeId: string = '', strategyId: string = '', userId: string = '',
              isLiked: boolean = false, likeTime: number = 0) {
    this.likeId = likeId
    this.strategyId = strategyId
    this.userId = userId
    this.isLiked = isLiked
    this.likeTime = likeTime
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): StrategyLike {
    return new StrategyLike(
      resultSet.getString(resultSet.getColumnIndex('likeId')),
      resultSet.getString(resultSet.getColumnIndex('strategyId')),
      resultSet.getString(resultSet.getColumnIndex('userId')),
      resultSet.getLong(resultSet.getColumnIndex('isLiked')) === 1,
      resultSet.getLong(resultSet.getColumnIndex('likeTime'))
    )
  }
}
