/**
 * 环境配置文件
 * 生产环境建议：
 * 1. 不要在代码中硬编码API密钥
 * 2. 从安全的后端服务器获取密钥
 * 3. 使用SHA256等方式加密敏感信息
 * 4. 定期轮换API密钥
 */

export class Config {
  // API配置
  static readonly API_BASE_URL = 'https://api.xiaomimimo.com/v1'
  
  // AI服务配置
  static readonly AI_MODEL = 'mimo-v2-flash'
  static readonly AI_MAX_TOKENS = 1024
  static readonly AI_TEMPERATURE = 0.3
  static readonly AI_TOP_P = 0.95

  // 请求超时配置（毫秒）
  static readonly REQUEST_TIMEOUT = 60000

  /**
   * 获取API密钥
   * 实际使用中应该从安全的来源获取（如加密存储、后端服务器等）
   */
  static getAPIKey(): string {
    // TODO: 实现安全的密钥获取方案
    // 选项1: 从本地加密存储获取
    // 选项2: 从后端服务器动态获取
    // 选项3: 使用平台提供的安全存储API
    return 'sk-czmiggm252ktzmlfpx89fkpy0enljsz515sb07x675bldl8r'
  }
}
