import { relationalStore } from '@kit.ArkData';

/**
 * 用户数据模型
 */
export class User {
  userId: string = ''
  username: string = ''
  password: string = ''
  createTime: number = 0
  phone: string = ''

  constructor(userId: string = '', username: string = '', password: string = '', 
              createTime: number = 0, phone: string = '') {
    this.userId = userId
    this.username = username
    this.password = password
    this.createTime = createTime
    this.phone = phone
  }

  // 从数据库结果集转换
  static fromResultSet(resultSet: relationalStore.ResultSet): User {
    return new User(
      resultSet.getString(resultSet.getColumnIndex('userId')),
      resultSet.getString(resultSet.getColumnIndex('username')),
      resultSet.getString(resultSet.getColumnIndex('password')),
      resultSet.getLong(resultSet.getColumnIndex('createTime')),
      resultSet.getString(resultSet.getColumnIndex('phone'))
    )
  }
}
