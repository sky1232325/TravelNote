import relationalStore from '@ohos.data.relationalStore'
import { User } from '../models/User'
import { Province } from '../models/Province'
import { City } from '../models/City'
import { Strategy } from '../models/Strategy'
import { Photo } from '../models/Photo'
import { StrategyLike } from '../models/StrategyLike'
import { StrategyCollect } from '../models/StrategyCollect'
import { FootPrint } from '../models/FootPrint'

/**
 * 省份数据接口
 */
export interface ProvinceData {
  provinceId: string
  provinceName: string
}

/**
 * 城市数据接口
 */
export interface CityData {
  cityId: string
  cityName: string
  provinceId: string
  cityIntro?: string
}

/**
 * 关系型数据库工具类
 * 封装所有数据库操作
 */
export class RdbUtil {
  private static instance: RdbUtil
  private rdbStore: relationalStore.RdbStore | null = null
  private readonly DB_NAME = 'TravelNote.db'
  private readonly DB_VERSION = 1

  // 数据库表结构SQL
  private readonly TABLE_USER = `
    CREATE TABLE IF NOT EXISTS USER (
      userId TEXT PRIMARY KEY,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      createTime INTEGER NOT NULL,
      phone TEXT
    )
  `

  private readonly TABLE_PROVINCE = `
    CREATE TABLE IF NOT EXISTS PROVINCE (
      provinceId TEXT PRIMARY KEY,
      provinceName TEXT NOT NULL
    )
  `

  private readonly TABLE_CITY = `
    CREATE TABLE IF NOT EXISTS CITY (
      cityId TEXT PRIMARY KEY,
      cityName TEXT NOT NULL,
      provinceId TEXT NOT NULL,
      cityIntro TEXT,
      FOREIGN KEY (provinceId) REFERENCES PROVINCE(provinceId)
    )
  `

  private readonly TABLE_STRATEGY = `
    CREATE TABLE IF NOT EXISTS STRATEGY (
      strategyId TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      content TEXT NOT NULL,
      cityId TEXT NOT NULL,
      userId TEXT NOT NULL,
      createTime INTEGER NOT NULL,
      likeCount INTEGER DEFAULT 0,
      collectCount INTEGER DEFAULT 0,
      FOREIGN KEY (cityId) REFERENCES CITY(cityId),
      FOREIGN KEY (userId) REFERENCES USER(userId)
    )
  `

  private readonly TABLE_PHOTO = `
    CREATE TABLE IF NOT EXISTS PHOTO (
      photoId TEXT PRIMARY KEY,
      photoPath TEXT NOT NULL,
      description TEXT,
      cityId TEXT NOT NULL,
      userId TEXT NOT NULL,
      createTime INTEGER NOT NULL,
      FOREIGN KEY (cityId) REFERENCES CITY(cityId),
      FOREIGN KEY (userId) REFERENCES USER(userId)
    )
  `

  private readonly TABLE_STRATEGY_LIKES = `
    CREATE TABLE IF NOT EXISTS STRATEGY_LIKES (
      likeId TEXT PRIMARY KEY,
      strategyId TEXT NOT NULL,
      userId TEXT NOT NULL,
      isLiked INTEGER DEFAULT 1,
      likeTime INTEGER NOT NULL,
      FOREIGN KEY (strategyId) REFERENCES STRATEGY(strategyId),
      FOREIGN KEY (userId) REFERENCES USER(userId),
      UNIQUE(strategyId, userId)
    )
  `

  private readonly TABLE_STRATEGY_COLLECT = `
    CREATE TABLE IF NOT EXISTS STRATEGY_COLLECT (
      collectId TEXT PRIMARY KEY,
      strategyId TEXT NOT NULL,
      userId TEXT NOT NULL,
      isCollected INTEGER DEFAULT 1,
      collectTime INTEGER NOT NULL,
      FOREIGN KEY (strategyId) REFERENCES STRATEGY(strategyId),
      FOREIGN KEY (userId) REFERENCES USER(userId),
      UNIQUE(strategyId, userId)
    )
  `

  private constructor() {}

  // 获取单例
  static getInstance(): RdbUtil {
    if (!RdbUtil.instance) {
      RdbUtil.instance = new RdbUtil()
    }
    return RdbUtil.instance
  }

  /**
   * 初始化数据库
   */
  async initDB(context: Context): Promise<void> {
    if (this.rdbStore !== null) {
      return
    }

    const config: relationalStore.StoreConfig = {
      name: this.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    }

    try {
      this.rdbStore = await relationalStore.getRdbStore(context, config)
      console.info('数据库初始化成功')
      
      // 创建所有表
      await this.createTables()
    } catch (err) {
      console.error('数据库初始化失败:', err)
      throw new Error('数据库初始化失败')
    }
  }

  /**
   * 创建所有数据库表
   */
  private async createTables(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    try {
      await this.rdbStore.executeSql(this.TABLE_USER)
      await this.rdbStore.executeSql(this.TABLE_PROVINCE)
      await this.rdbStore.executeSql(this.TABLE_CITY)
      await this.rdbStore.executeSql(this.TABLE_STRATEGY)
      await this.rdbStore.executeSql(this.TABLE_PHOTO)
      await this.rdbStore.executeSql(this.TABLE_STRATEGY_LIKES)
      await this.rdbStore.executeSql(this.TABLE_STRATEGY_COLLECT)
      console.info('数据库表创建成功')
    } catch (err) {
      console.error('数据库表创建失败:', err)
      throw new Error('数据库表创建失败')
    }
  }

  /**
   * 生成UUID
   */
  private generateUUID(): string {
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
      const r = Math.random() * 16 | 0
      const v = c === 'x' ? r : (r & 0x3 | 0x8)
      return v.toString(16)
    })
  }

  // ==================== 用户相关操作 ====================

  /**
   * 插入用户
   */
  async insertUser(username: string, password: string, phone: string = ''): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const valueBucket: relationalStore.ValuesBucket = {
      userId: this.generateUUID(),
      username: username,
      password: password,
      createTime: Date.now(),
      phone: phone
    }

    try {
      const rowId = await this.rdbStore.insert('USER', valueBucket)
      return rowId > 0
    } catch (err) {
      console.error('插入用户失败:', err)
      return false
    }
  }

  /**
   * 根据用户名查询用户
   */
  async queryUserByUsername(username: string): Promise<User | null> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('USER')
    predicates.equalTo('username', username)

    try {
      const resultSet = await this.rdbStore.query(predicates)
      if (resultSet.goToFirstRow()) {
        const user = User.fromResultSet(resultSet)
        resultSet.close()
        return user
      }
      resultSet.close()
      return null
    } catch (err) {
      console.error('查询用户失败:', err)
      return null
    }
  }

  /**
   * 根据用户ID查询用户
   */
  async queryUserById(userId: string): Promise<User | null> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('USER')
    predicates.equalTo('userId', userId)

    try {
      const resultSet = await this.rdbStore.query(predicates)
      if (resultSet.goToFirstRow()) {
        const user = User.fromResultSet(resultSet)
        resultSet.close()
        return user
      }
      resultSet.close()
      return null
    } catch (err) {
      console.error('查询用户失败:', err)
      return null
    }
  }

  /**
   * 验证用户登录
   */
  async validateLogin(username: string, password: string): Promise<User | null> {
    const user = await this.queryUserByUsername(username)
    if (user && user.password === password) {
      return user
    }
    return null
  }

  /**
   * 更新用户信息
   */
  async updateUserInfo(userId: string, username: string, phone: string = ''): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const valueBucket: relationalStore.ValuesBucket = {
      username: username,
      phone: phone
    }

    const predicates = new relationalStore.RdbPredicates('USER')
    predicates.equalTo('userId', userId)

    try {
      const rows = await this.rdbStore.update(valueBucket, predicates)
      return rows > 0
    } catch (err) {
      console.error('更新用户信息失败:', err)
      return false
    }
  }

  /**
   * 修改用户密码
   */
  async updateUserPassword(userId: string, newPassword: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const valueBucket: relationalStore.ValuesBucket = {
      password: newPassword
    }

    const predicates = new relationalStore.RdbPredicates('USER')
    predicates.equalTo('userId', userId)

    try {
      const rows = await this.rdbStore.update(valueBucket, predicates)
      return rows > 0
    } catch (err) {
      console.error('修改密码失败:', err)
      return false
    }
  }

  // ==================== 省份相关操作 ====================

  /**
   * 批量插入省份
   */
  async insertProvinces(provinces: Array<ProvinceData>): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    try {
      for (const province of provinces) {
        const valueBucket: relationalStore.ValuesBucket = {
          provinceId: province.provinceId,
          provinceName: province.provinceName
        }
        await this.rdbStore.insert('PROVINCE', valueBucket)
      }
      console.info(`成功插入${provinces.length}个省份`)
      return true
    } catch (err) {
      console.error('插入省份失败:', err)
      return false
    }
  }

  /**
   * 查询所有省份
   */
  async queryAllProvinces(): Promise<Province[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('PROVINCE')
    const provinces: Province[] = []

    try {
      const resultSet = await this.rdbStore.query(predicates)
      while (resultSet.goToNextRow()) {
        provinces.push(Province.fromResultSet(resultSet))
      }
      resultSet.close()
      return provinces
    } catch (err) {
      console.error('查询省份失败:', err)
      return []
    }
  }

  // ==================== 城市相关操作 ====================

  /**
   * 批量插入城市
   */
  async insertCities(cities: Array<CityData>): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    try {
      for (const city of cities) {
        const valueBucket: relationalStore.ValuesBucket = {
          cityId: city.cityId,
          cityName: city.cityName,
          provinceId: city.provinceId,
          cityIntro: city.cityIntro || ''
        }
        await this.rdbStore.insert('CITY', valueBucket)
      }
      console.info(`成功插入${cities.length}个城市`)
      return true
    } catch (err) {
      console.error('插入城市失败:', err)
      return false
    }
  }

  /**
   * 根据省份ID查询城市
   */
  async queryCitiesByProvinceId(provinceId: string): Promise<City[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('CITY')
    predicates.equalTo('provinceId', provinceId)
    const cities: City[] = []

    try {
      const resultSet = await this.rdbStore.query(predicates)
      while (resultSet.goToNextRow()) {
        cities.push(City.fromResultSet(resultSet))
      }
      resultSet.close()
      return cities
    } catch (err) {
      console.error('查询城市失败:', err)
      return []
    }
  }

  /**
   * 根据城市ID查询城市
   */
  async queryCityById(cityId: string): Promise<City | null> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('CITY')
    predicates.equalTo('cityId', cityId)

    try {
      const resultSet = await this.rdbStore.query(predicates)
      if (resultSet.goToFirstRow()) {
        const city = City.fromResultSet(resultSet)
        resultSet.close()
        return city
      }
      resultSet.close()
      return null
    } catch (err) {
      console.error('查询城市失败:', err)
      return null
    }
  }

  /**
   * 搜索城市（模糊查询）
   */
  async searchCities(keyword: string): Promise<City[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('CITY')
    predicates.like('cityName', `%${keyword}%`)
    const cities: City[] = []

    try {
      const resultSet = await this.rdbStore.query(predicates)
      while (resultSet.goToNextRow()) {
        cities.push(City.fromResultSet(resultSet))
      }
      resultSet.close()
      return cities
    } catch (err) {
      console.error('搜索城市失败:', err)
      return []
    }
  }

  // ==================== 攻略相关操作 ====================

  /**
   * 插入攻略
   */
  async insertStrategy(title: string, content: string, cityId: string, userId: string): Promise<string> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const strategyId = this.generateUUID()
    const valueBucket: relationalStore.ValuesBucket = {
      strategyId: strategyId,
      title: title,
      content: content,
      cityId: cityId,
      userId: userId,
      createTime: Date.now(),
      likeCount: 0,
      collectCount: 0
    }

    try {
      console.info('RdbUtil.insertStrategy: 准备插入攻略')
      console.info('  标题:', title)
      console.info('  城市ID:', cityId)
      console.info('  用户ID:', userId)
      
      const rowId = await this.rdbStore.insert('STRATEGY', valueBucket)
      
      console.info('RdbUtil.insertStrategy: 插入结果 rowId =', rowId)
      
      if (rowId > 0) {
        console.info('✅ 攻略插入成功! strategyId =', strategyId)
        return strategyId
      } else {
        console.error('❌ 攻略插入失败: rowId <= 0')
        return ''
      }
    } catch (err) {
      console.error('❌ 插入攻略异常:', err)
      return ''
    }
  }

  /**
   * 根据城市ID查询攻略（联查用户表获取用户名）
   */
  async queryStrategiesByCityId(cityId: string): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username 
      FROM STRATEGY s 
      LEFT JOIN USER u ON s.userId = u.userId 
      WHERE s.cityId = ? 
      ORDER BY s.createTime DESC
    `
    const strategies: Strategy[] = []

    try {
      console.info('RdbUtil.queryStrategiesByCityId: 查询参数 cityId =', cityId)
      const resultSet = await this.rdbStore.querySql(sql, [cityId])
      console.info('RdbUtil.queryStrategiesByCityId: 结果集行数 =', resultSet.rowCount)
      
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        console.info('  查询到攻略:', strategy.title, ', cityId:', strategy.cityId)
        strategies.push(strategy)
      }
      resultSet.close()
      console.info('RdbUtil.queryStrategiesByCityId: 返回攻略数 =', strategies.length)
      return strategies
    } catch (err) {
      console.error('查询攻略失败:', err)
      return []
    }
  }

  /**
   * 根据用户ID查询攻略
   */
  async queryStrategiesByUserId(userId: string): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, c.cityName 
      FROM STRATEGY s 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      WHERE s.userId = ? 
      ORDER BY s.createTime DESC
    `
    const strategies: Strategy[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('查询攻略失败:', err)
      return []
    }
  }

  /**
   * 查询用户攻略数量
   */
  async countUserStrategies(userId: string): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = 'SELECT COUNT(*) as cnt FROM STRATEGY WHERE userId = ?'
    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      const countIndex = resultSet.getColumnIndex('cnt')
      const count = resultSet.goToFirstRow() && countIndex !== -1 ? resultSet.getLong(countIndex) : 0
      resultSet.close()
      return count
    } catch (err) {
      console.error('统计用户攻略数失败:', err)
      return 0
    }
  }

  /**
   * 查询用户图片数量
   */
  async countUserPhotos(userId: string): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = 'SELECT COUNT(*) as cnt FROM PHOTO WHERE userId = ?'
    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      const countIndex = resultSet.getColumnIndex('cnt')
      const count = resultSet.goToFirstRow() && countIndex !== -1 ? resultSet.getLong(countIndex) : 0
      resultSet.close()
      return count
    } catch (err) {
      console.error('统计用户图片数失败:', err)
      return 0
    }
  }

  /**
   * 查询用户足迹城市数量（在攻略或照片出现的城市数）
   */
  async countUserFootprints(userId: string): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT COUNT(DISTINCT cityId) as cnt FROM (
        SELECT cityId FROM STRATEGY WHERE userId = ?
        UNION
        SELECT cityId FROM PHOTO WHERE userId = ?
      )
    `
    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId, userId])
      const countIndex = resultSet.getColumnIndex('cnt')
      const count = resultSet.goToFirstRow() && countIndex !== -1 ? resultSet.getLong(countIndex) : 0
      resultSet.close()
      return count
    } catch (err) {
      console.error('统计用户足迹数失败:', err)
      return 0
    }
  }

  /**
   * 查询热门攻略（按点赞数排序，若相同按时间）
   */
  async queryHotStrategies(limit: number = 6): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName,
             (SELECT COUNT(*) FROM STRATEGY_COLLECT WHERE strategyId = s.strategyId) as collectCount
      FROM STRATEGY s
      LEFT JOIN USER u ON s.userId = u.userId
      LEFT JOIN CITY c ON s.cityId = c.cityId
      ORDER BY s.likeCount DESC, s.createTime DESC
      LIMIT ?
    `
    const strategies: Strategy[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [limit])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        const collectCountIndex = resultSet.getColumnIndex('collectCount')
        if (collectCountIndex !== -1) {
          strategy.collectCount = resultSet.getLong(collectCountIndex)
        }
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('查询热门攻略失败:', err)
      return []
    }
  }

  /**
   * 根据攻略ID查询攻略详情
   */
  async queryStrategyById(strategyId: string): Promise<Strategy | null> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName 
      FROM STRATEGY s 
      LEFT JOIN USER u ON s.userId = u.userId 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      WHERE s.strategyId = ?
    `

    try {
      const resultSet = await this.rdbStore.querySql(sql, [strategyId])
      if (resultSet.goToFirstRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        resultSet.close()
        return strategy
      }
      resultSet.close()
      return null
    } catch (err) {
      console.error('查询攻略详情失败:', err)
      return null
    }
  }

  /**
   * 更新攻略
   */
  async updateStrategy(strategyId: string, title: string, content: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const valueBucket: relationalStore.ValuesBucket = {
      title: title,
      content: content
    }

    const predicates = new relationalStore.RdbPredicates('STRATEGY')
    predicates.equalTo('strategyId', strategyId)

    try {
      const rows = await this.rdbStore.update(valueBucket, predicates)
      return rows > 0
    } catch (err) {
      console.error('更新攻略失败:', err)
      return false
    }
  }

  /**
   * 删除攻略
   */
  async deleteStrategy(strategyId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('STRATEGY')
    predicates.equalTo('strategyId', strategyId)

    try {
      const rows = await this.rdbStore.delete(predicates)
      return rows > 0
    } catch (err) {
      console.error('删除攻略失败:', err)
      return false
    }
  }

  /**
   * 更新攻略点赞数
   */
  async updateStrategyLikeCount(strategyId: string, increment: number): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `UPDATE STRATEGY SET likeCount = likeCount + ? WHERE strategyId = ?`

    try {
      await this.rdbStore.executeSql(sql, [increment, strategyId])
      return true
    } catch (err) {
      console.error('更新点赞数失败:', err)
      return false
    }
  }

  // ==================== 图片相关操作 ====================

  /**
   * 插入图片
   */
  async insertPhoto(photoPath: string, description: string, cityId: string, userId: string): Promise<string> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const photoId = this.generateUUID()
    const valueBucket: relationalStore.ValuesBucket = {
      photoId: photoId,
      photoPath: photoPath,
      description: description,
      cityId: cityId,
      userId: userId,
      createTime: Date.now()
    }

    try {
      const rowId = await this.rdbStore.insert('PHOTO', valueBucket)
      return rowId > 0 ? photoId : ''
    } catch (err) {
      console.error('插入图片失败:', err)
      return ''
    }
  }

  /**
   * 根据城市ID查询图片
   */
  async queryPhotosByCityId(cityId: string): Promise<Photo[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT p.*, u.username 
      FROM PHOTO p 
      LEFT JOIN USER u ON p.userId = u.userId 
      WHERE p.cityId = ? 
      ORDER BY p.createTime DESC
    `
    const photos: Photo[] = []

    try {
      console.info('RdbUtil.queryPhotosByCityId: 查询参数 cityId =', cityId)
      const resultSet = await this.rdbStore.querySql(sql, [cityId])
      console.info('RdbUtil.queryPhotosByCityId: 结果集行数 =', resultSet.rowCount)
      
      while (resultSet.goToNextRow()) {
        const photo = Photo.fromResultSet(resultSet)
        console.info('  查询到照片:', photo.description, ', cityId:', photo.cityId)
        photos.push(photo)
      }
      resultSet.close()
      console.info('RdbUtil.queryPhotosByCityId: 返回照片数 =', photos.length)
      return photos
    } catch (err) {
      console.error('查询图片失败:', err)
      return []
    }
  }

  /**
   * 根据用户ID查询图片
   */
  async queryPhotosByUserId(userId: string): Promise<Photo[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT p.*, c.cityName 
      FROM PHOTO p 
      LEFT JOIN CITY c ON p.cityId = c.cityId 
      WHERE p.userId = ? 
      ORDER BY p.createTime DESC
    `
    const photos: Photo[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      while (resultSet.goToNextRow()) {
        const photo = Photo.fromResultSet(resultSet)
        photos.push(photo)
      }
      resultSet.close()
      return photos
    } catch (err) {
      console.error('查询图片失败:', err)
      return []
    }
  }

  /**
   * 删除图片
   */
  async deletePhoto(photoId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('PHOTO')
    predicates.equalTo('photoId', photoId)

    try {
      const rows = await this.rdbStore.delete(predicates)
      return rows > 0
    } catch (err) {
      console.error('删除图片失败:', err)
      return false
    }
  }

  // ==================== 点赞相关操作 ====================

  /**
   * 点赞或取消点赞攻略
   */
  async toggleStrategyLike(strategyId: string, userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    try {
      // 先查询是否已存在点赞记录
      const sql = `SELECT * FROM STRATEGY_LIKES WHERE strategyId = ? AND userId = ?`
      const resultSet = await this.rdbStore.querySql(sql, [strategyId, userId])
      
      if (resultSet.goToFirstRow()) {
        // 已存在记录，更新状态
        const isLiked = resultSet.getLong(resultSet.getColumnIndex('isLiked')) === 1
        resultSet.close()
        
        const valueBucket: relationalStore.ValuesBucket = {
          isLiked: isLiked ? 0 : 1,
          likeTime: Date.now()
        }
        const predicates = new relationalStore.RdbPredicates('STRATEGY_LIKES')
        predicates.equalTo('strategyId', strategyId).equalTo('userId', userId)
        await this.rdbStore.update(valueBucket, predicates)
        
        // 更新攻略点赞数
        await this.updateStrategyLikeCount(strategyId, isLiked ? -1 : 1)
        return !isLiked
      } else {
        // 不存在记录，插入新记录
        resultSet.close()
        const valueBucket: relationalStore.ValuesBucket = {
          likeId: this.generateUUID(),
          strategyId: strategyId,
          userId: userId,
          isLiked: 1,
          likeTime: Date.now()
        }
        await this.rdbStore.insert('STRATEGY_LIKES', valueBucket)
        
        // 更新攻略点赞数
        await this.updateStrategyLikeCount(strategyId, 1)
        return true
      }
    } catch (err) {
      console.error('点赞操作失败:', err)
      return false
    }
  }

  /**
   * 查询用户是否点赞了某个攻略
   */
  async checkStrategyLiked(strategyId: string, userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `SELECT isLiked FROM STRATEGY_LIKES WHERE strategyId = ? AND userId = ?`

    try {
      const resultSet = await this.rdbStore.querySql(sql, [strategyId, userId])
      if (resultSet.goToFirstRow()) {
        const isLiked = resultSet.getLong(resultSet.getColumnIndex('isLiked')) === 1
        resultSet.close()
        return isLiked
      }
      resultSet.close()
      return false
    } catch (err) {
      console.error('查询点赞状态失败:', err)
      return false
    }
  }

  /**
   * 查询用户点赞的所有攻略
   */
  async queryLikedStrategies(userId: string): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName 
      FROM STRATEGY_LIKES sl 
      INNER JOIN STRATEGY s ON sl.strategyId = s.strategyId 
      LEFT JOIN USER u ON s.userId = u.userId 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      WHERE sl.userId = ? AND sl.isLiked = 1 
      ORDER BY sl.likeTime DESC
    `
    const strategies: Strategy[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('查询点赞列表失败:', err)
      return []
    }
  }

  // ==================== 收藏相关操作 ====================

  /**
   * 收藏或取消收藏攻略
   */
  async toggleStrategyCollect(strategyId: string, userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    try {
      // 先查询是否已存在收藏记录
      const sql = `SELECT * FROM STRATEGY_COLLECT WHERE strategyId = ? AND userId = ?`
      const resultSet = await this.rdbStore.querySql(sql, [strategyId, userId])
      
      if (resultSet.goToFirstRow()) {
        // 已存在记录，更新状态
        const isCollected = resultSet.getLong(resultSet.getColumnIndex('isCollected')) === 1
        resultSet.close()
        
        const valueBucket: relationalStore.ValuesBucket = {
          isCollected: isCollected ? 0 : 1,
          collectTime: Date.now()
        }
        const predicates = new relationalStore.RdbPredicates('STRATEGY_COLLECT')
        predicates.equalTo('strategyId', strategyId).equalTo('userId', userId)
        await this.rdbStore.update(valueBucket, predicates)
        return !isCollected
      } else {
        // 不存在记录，插入新记录
        resultSet.close()
        const valueBucket: relationalStore.ValuesBucket = {
          collectId: this.generateUUID(),
          strategyId: strategyId,
          userId: userId,
          isCollected: 1,
          collectTime: Date.now()
        }
        await this.rdbStore.insert('STRATEGY_COLLECT', valueBucket)
        return true
      }
    } catch (err) {
      console.error('收藏操作失败:', err)
      return false
    }
  }

  /**
   * 查询用户是否收藏了某个攻略
   */
  async checkStrategyCollected(strategyId: string, userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `SELECT isCollected FROM STRATEGY_COLLECT WHERE strategyId = ? AND userId = ?`

    try {
      const resultSet = await this.rdbStore.querySql(sql, [strategyId, userId])
      if (resultSet.goToFirstRow()) {
        const isCollected = resultSet.getLong(resultSet.getColumnIndex('isCollected')) === 1
        resultSet.close()
        return isCollected
      }
      resultSet.close()
      return false
    } catch (err) {
      console.error('查询收藏状态失败:', err)
      return false
    }
  }

  /**
   * 查询用户收藏的所有攻略
   */
  async queryCollectedStrategies(userId: string): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName 
      FROM STRATEGY_COLLECT sc 
      INNER JOIN STRATEGY s ON sc.strategyId = s.strategyId 
      LEFT JOIN USER u ON s.userId = u.userId 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      WHERE sc.userId = ? AND sc.isCollected = 1 
      ORDER BY sc.collectTime DESC
    `
    const strategies: Strategy[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('查询收藏列表失败:', err)
      return []
    }
  }

  // ==================== 足迹相关操作 ====================

  /**
   * 查询用户足迹（按省份分组）
   */
  async queryUserFootprints(userId: string): Promise<FootPrint[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT 
        p.provinceName,
        c.cityName,
        c.cityId,
        (SELECT COUNT(*) FROM STRATEGY WHERE cityId = c.cityId AND userId = ?) as strategyCount,
        (SELECT COUNT(*) FROM PHOTO WHERE cityId = c.cityId AND userId = ?) as photoCount
      FROM CITY c
      INNER JOIN PROVINCE p ON c.provinceId = p.provinceId
      WHERE EXISTS (
        SELECT 1 FROM STRATEGY WHERE cityId = c.cityId AND userId = ?
        UNION
        SELECT 1 FROM PHOTO WHERE cityId = c.cityId AND userId = ?
      )
      ORDER BY p.provinceName, strategyCount DESC
    `
    const footprints: FootPrint[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [userId, userId, userId, userId])
      while (resultSet.goToNextRow()) {
        const footprint = new FootPrint(
          resultSet.getString(resultSet.getColumnIndex('provinceName')),
          resultSet.getString(resultSet.getColumnIndex('cityName')),
          resultSet.getLong(resultSet.getColumnIndex('strategyCount')),
          resultSet.getLong(resultSet.getColumnIndex('photoCount')),
          resultSet.getString(resultSet.getColumnIndex('cityId'))
        )
        footprints.push(footprint)
      }
      resultSet.close()
      return footprints
    } catch (err) {
      console.error('查询足迹失败:', err)
      return []
    }
  }

  /**
   * 搜索攻略（模糊查询标题和内容）
   */
  async searchStrategies(keyword: string): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName 
      FROM STRATEGY s 
      LEFT JOIN USER u ON s.userId = u.userId 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      WHERE s.title LIKE ? OR s.content LIKE ? 
      ORDER BY s.createTime DESC
    `
    const strategies: Strategy[] = []

    try {
      const searchPattern = `%${keyword}%`
      const resultSet = await this.rdbStore.querySql(sql, [searchPattern, searchPattern])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('搜索攻略失败:', err)
      return []
    }
  }

  /**
   * 查询所有城市
   */
  async queryAllCities(): Promise<City[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const predicates = new relationalStore.RdbPredicates('CITY')
    const cities: City[] = []

    try {
      const resultSet = await this.rdbStore.query(predicates)
      while (resultSet.goToNextRow()) {
        cities.push(City.fromResultSet(resultSet))
      }
      resultSet.close()
      return cities
    } catch (err) {
      console.error('查询所有城市失败:', err)
      return []
    }
  }

  /**
   * 查询所有攻略（包含用户名和城市名）
   */
  async queryAllStrategies(): Promise<Strategy[]> {
    if (!this.rdbStore) {
      throw new Error('数据库未初始化')
    }

    const sql = `
      SELECT s.*, u.username, c.cityName,
             (SELECT COUNT(*) FROM STRATEGY_COLLECT WHERE strategyId = s.strategyId) as collectCount
      FROM STRATEGY s 
      LEFT JOIN USER u ON s.userId = u.userId 
      LEFT JOIN CITY c ON s.cityId = c.cityId 
      ORDER BY s.createTime DESC
    `
    const strategies: Strategy[] = []

    try {
      const resultSet = await this.rdbStore.querySql(sql, [])
      while (resultSet.goToNextRow()) {
        const strategy = Strategy.fromResultSet(resultSet)
        // 获取收藏数
        const collectCountIndex = resultSet.getColumnIndex('collectCount')
        if (collectCountIndex !== -1) {
          strategy.collectCount = resultSet.getLong(collectCountIndex)
        }
        strategies.push(strategy)
      }
      resultSet.close()
      return strategies
    } catch (err) {
      console.error('查询所有攻略失败:', err)
      return []
    }
  }

  /**
   * 诊断工具：检查数据库中所有数据的统计信息
   */
  async diagnoseDatabase(): Promise<void> {
    if (!this.rdbStore) {
      console.error('数据库未初始化')
      return
    }

    try {
      console.info('========== 数据库诊断开始 ==========')
      
      // 统计用户
      const usersSql = 'SELECT COUNT(*) as count FROM USER'
      const usersResult = await this.rdbStore.querySql(usersSql, [])
      usersResult.goToFirstRow()
      const userCount = usersResult.getLong(0)
      usersResult.close()
      console.info('👥 用户总数:', userCount)
      
      // 统计省份
      const provincesSql = 'SELECT COUNT(*) as count FROM PROVINCE'
      const provincesResult = await this.rdbStore.querySql(provincesSql, [])
      provincesResult.goToFirstRow()
      const provinceCount = provincesResult.getLong(0)
      provincesResult.close()
      console.info('🗺️ 省份总数:', provinceCount)
      
      // 统计城市
      const citiesSql = 'SELECT COUNT(*) as count FROM CITY'
      const citiesResult = await this.rdbStore.querySql(citiesSql, [])
      citiesResult.goToFirstRow()
      const cityCount = citiesResult.getLong(0)
      citiesResult.close()
      console.info('🏙️ 城市总数:', cityCount)
      
      // 统计攻略
      const strategiesSql = 'SELECT COUNT(*) as count FROM STRATEGY'
      const strategiesResult = await this.rdbStore.querySql(strategiesSql, [])
      strategiesResult.goToFirstRow()
      const strategyCount = strategiesResult.getLong(0)
      strategiesResult.close()
      console.info('📝 攻略总数:', strategyCount)
      
      // 按城市统计攻略
      const strategyByCitySql = `
        SELECT c.cityName, c.cityId, COUNT(s.strategyId) as count 
        FROM CITY c 
        LEFT JOIN STRATEGY s ON c.cityId = s.cityId 
        GROUP BY c.cityId, c.cityName
        HAVING COUNT(s.strategyId) > 0
        ORDER BY count DESC
      `
      const strategyByCityResult = await this.rdbStore.querySql(strategyByCitySql, [])
      console.info('📊 各城市攻略统计:')
      while (strategyByCityResult.goToNextRow()) {
        const cityName = strategyByCityResult.getString(0)
        const cityId = strategyByCityResult.getString(1)
        const count = strategyByCityResult.getLong(2)
        console.info(`   ${cityName} (${cityId}): ${count}条`)
      }
      strategyByCityResult.close()
      
      // 统计照片
      const photosSql = 'SELECT COUNT(*) as count FROM PHOTO'
      const photosResult = await this.rdbStore.querySql(photosSql, [])
      photosResult.goToFirstRow()
      const photoCount = photosResult.getLong(0)
      photosResult.close()
      console.info('📷 照片总数:', photoCount)
      
      // 按城市统计照片
      const photoByCitySql = `
        SELECT c.cityName, c.cityId, COUNT(p.photoId) as count 
        FROM CITY c 
        LEFT JOIN PHOTO p ON c.cityId = p.cityId 
        GROUP BY c.cityId, c.cityName
        HAVING COUNT(p.photoId) > 0
        ORDER BY count DESC
      `
      const photoByCityResult = await this.rdbStore.querySql(photoByCitySql, [])
      console.info('📊 各城市照片统计:')
      while (photoByCityResult.goToNextRow()) {
        const cityName = photoByCityResult.getString(0)
        const cityId = photoByCityResult.getString(1)
        const count = photoByCityResult.getLong(2)
        console.info(`   ${cityName} (${cityId}): ${count}张`)
      }
      photoByCityResult.close()
      
      console.info('========== 数据库诊断完成 ==========')
    } catch (err) {
      console.error('数据库诊断失败:', err)
    }
  }
}

// 导出单例
export default RdbUtil.getInstance()
