import dataPreferences from '@ohos.data.preferences'

/**
 * 登录状态接口
 */
export interface LoginState {
  isLogin: boolean
  userId: string
  username: string
}

/**
 * 用户首选项工具类
 * 用于管理轻量级数据存储（登录状态、数据初始化标识等）
 */
export class PreferencesUtil {
  private static instance: PreferencesUtil
  private preferences: dataPreferences.Preferences | null = null
  private readonly PREFS_NAME = 'TravelNotePrefs'

  // 键名常量
  private readonly KEY_IS_LOGIN = 'isLogin'
  private readonly KEY_CURRENT_USER_ID = 'currentUserId'
  private readonly KEY_CURRENT_USERNAME = 'currentUsername'
  private readonly KEY_HAS_INSERTED_DATA = 'hasInsertedData'
  private readonly KEY_HAS_DEMO_DATA = 'hasDemoData'
  private readonly KEY_REMEMBER_PASSWORD = 'rememberPassword'

  private constructor() {}

  // 获取单例
  static getInstance(): PreferencesUtil {
    if (!PreferencesUtil.instance) {
      PreferencesUtil.instance = new PreferencesUtil()
    }
    return PreferencesUtil.instance
  }

  /**
   * 初始化Preferences
   */
  async init(context: Context): Promise<void> {
    if (this.preferences !== null) {
      return
    }

    try {
      this.preferences = await dataPreferences.getPreferences(context, this.PREFS_NAME)
      console.info('Preferences初始化成功')
    } catch (err) {
      console.error('Preferences初始化失败:', err)
      throw new Error('Preferences初始化失败')
    }
  }

  /**
   * 保存登录状态
   */
  async saveLoginState(userId: string, username: string): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.put(this.KEY_IS_LOGIN, true)
      await this.preferences.put(this.KEY_CURRENT_USER_ID, userId)
      await this.preferences.put(this.KEY_CURRENT_USERNAME, username)
      await this.preferences.flush()
      console.info('登录状态保存成功')
    } catch (err) {
      console.error('保存登录状态失败:', err)
      throw new Error('保存登录状态失败')
    }
  }

  /**
   * 获取登录状态
   */
  async getLoginState(): Promise<LoginState> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      const isLogin = await this.preferences.get(this.KEY_IS_LOGIN, false) as boolean
      const userId = await this.preferences.get(this.KEY_CURRENT_USER_ID, '') as string
      const username = await this.preferences.get(this.KEY_CURRENT_USERNAME, '') as string
      return { isLogin, userId, username }
    } catch (err) {
      console.error('获取登录状态失败:', err)
      return { isLogin: false, userId: '', username: '' }
    }
  }

  /**
   * 获取当前用户ID
   */
  async getUserId(): Promise<string> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      return await this.preferences.get(this.KEY_CURRENT_USER_ID, '') as string
    } catch (err) {
      console.error('获取用户ID失败:', err)
      return ''
    }
  }

  /**
   * 清除登录状态
   */
  async clearLoginState(): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.put(this.KEY_IS_LOGIN, false)
      await this.preferences.delete(this.KEY_CURRENT_USER_ID)
      await this.preferences.delete(this.KEY_CURRENT_USERNAME)
      await this.preferences.flush()
      console.info('登录状态已清除')
    } catch (err) {
      console.error('清除登录状态失败:', err)
      throw new Error('清除登录状态失败')
    }
  }

  /**
   * 保存数据初始化标识
   */
  async saveDataInsertedFlag(inserted: boolean): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.put(this.KEY_HAS_INSERTED_DATA, inserted)
      await this.preferences.flush()
    } catch (err) {
      console.error('保存数据初始化标识失败:', err)
      throw new Error('保存数据初始化标识失败')
    }
  }

  /**
   * 获取数据初始化标识
   */
  async getDataInsertedFlag(): Promise<boolean> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      return await this.preferences.get(this.KEY_HAS_INSERTED_DATA, false) as boolean
    } catch (err) {
      console.error('获取数据初始化标识失败:', err)
      return false
    }
  }

  /**
   * 保存示例数据初始化标识
   */
  async saveDemoDataInsertedFlag(inserted: boolean): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.put(this.KEY_HAS_DEMO_DATA, inserted)
      await this.preferences.flush()
    } catch (err) {
      console.error('保存示例数据初始化标识失败:', err)
      throw new Error('保存示例数据初始化标识失败')
    }
  }

  /**
   * 获取示例数据初始化标识
   */
  async getDemoDataInsertedFlag(): Promise<boolean> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      return await this.preferences.get(this.KEY_HAS_DEMO_DATA, false) as boolean
    } catch (err) {
      console.error('获取示例数据初始化标识失败:', err)
      return false
    }
  }

  /**
   * 保存记住密码选项
   */
  async saveRememberPassword(remember: boolean, password: string = ''): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.put(this.KEY_REMEMBER_PASSWORD, remember)
      if (remember && password) {
        await this.preferences.put('savedPassword', password)
      } else {
        await this.preferences.delete('savedPassword')
      }
      await this.preferences.flush()
    } catch (err) {
      console.error('保存记住密码选项失败:', err)
      throw new Error('保存记住密码选项失败')
    }
  }

  /**
   * 获取保存的密码
   */
  async getSavedPassword(): Promise<string> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      const remember = await this.preferences.get(this.KEY_REMEMBER_PASSWORD, false) as boolean
      if (remember) {
        return await this.preferences.get('savedPassword', '') as string
      }
      return ''
    } catch (err) {
      console.error('获取保存的密码失败:', err)
      return ''
    }
  }

  /**
   * 清除所有数据
   */
  async clear(): Promise<void> {
    if (!this.preferences) {
      throw new Error('Preferences未初始化')
    }

    try {
      await this.preferences.clear()
      await this.preferences.flush()
      console.info('Preferences数据已清除')
    } catch (err) {
      console.error('清除Preferences数据失败:', err)
      throw new Error('清除Preferences数据失败')
    }
  }

  /**
   * 收藏 POI（存储 POI id 列表）
   */
  async addFavoritePOI(poiId: string): Promise<void> {
    if (!this.preferences) throw new Error('Preferences未初始化')
    try {
      const raw = await this.preferences.get('favorites', '[]') as string
      const list = JSON.parse(raw || '[]') as string[]
      if (!list.includes(poiId)) {
        list.push(poiId)
        await this.preferences.put('favorites', JSON.stringify(list))
        await this.preferences.flush()
      }
    } catch (err) {
      console.error('添加收藏失败:', err)
      throw new Error('添加收藏失败')
    }
  }

  async removeFavoritePOI(poiId: string): Promise<void> {
    if (!this.preferences) throw new Error('Preferences未初始化')
    try {
      const raw = await this.preferences.get('favorites', '[]') as string
      let list = JSON.parse(raw || '[]') as string[]
      list = list.filter(id => id !== poiId)
      await this.preferences.put('favorites', JSON.stringify(list))
      await this.preferences.flush()
    } catch (err) {
      console.error('移除收藏失败:', err)
      throw new Error('移除收藏失败')
    }
  }

  async isFavoritePOI(poiId: string): Promise<boolean> {
    if (!this.preferences) throw new Error('Preferences未初始化')
    try {
      const raw = await this.preferences.get('favorites', '[]') as string
      const list = JSON.parse(raw || '[]') as string[]
      return list.includes(poiId)
    } catch (err) {
      console.error('检查收藏状态失败:', err)
      return false
    }
  }
}

// 导出单例
export default PreferencesUtil.getInstance()
