import { relationalStore } from '@kit.ArkData';

/**
 * 攻略收藏数据模型
 */
export class StrategyCollect {
  collectId: string = ''
  strategyId: string = ''
  userId: string = ''
  isCollected: boolean = false
  collectTime: number = 0

  constructor(collectId: string = '', strategyId: string = '', userId: string = '',
              isCollected: boolean = false, collectTime: number = 0) {
    this.collectId = collectId
    this.strategyId = strategyId
    this.userId = userId
    this.isCollected = isCollected
    this.collectTime = collectTime
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): StrategyCollect {
    return new StrategyCollect(
      resultSet.getString(resultSet.getColumnIndex('collectId')),
      resultSet.getString(resultSet.getColumnIndex('strategyId')),
      resultSet.getString(resultSet.getColumnIndex('userId')),
      resultSet.getLong(resultSet.getColumnIndex('isCollected')) === 1,
      resultSet.getLong(resultSet.getColumnIndex('collectTime'))
    )
  }
}
