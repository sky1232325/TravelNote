import preferences from '@ohos.data.preferences';
import { POI } from '../models/POI';
import { ApiConfig } from '../config/ApiConfig';
/**
 * JSON解析的缓存数据结构接口
 */
interface ParsedCacheData {
  data?: POI[];
  timestamp?: number;
  version?: number;
  ttl?: number;
}

/**
 * 缓存数据结构
 */
class CacheData {
  version: number = 1;
  data: POI[] = [];
  timestamp: number = 0;
  ttl: number = 0; // 毫秒，0 表示使用默认

  constructor(data: POI[], timestamp: number, ttl: number = 0, version: number = 1) {
    this.version = version;
    this.data = data;
    this.timestamp = timestamp;
    this.ttl = ttl;
  }
}

/**
 * 数据缓存工具
 * 用于缓存从高德API获取的POI数据
 */
export class DataCacheUtil {
  private static readonly PREF_NAME = 'data_cache';
  private static readonly CACHE_DURATION = ApiConfig.CACHE_DURATION_DAYS * 24 * 60 * 60 * 1000;
  private static readonly CACHE_VERSION = 1;
  // 简单写锁，防止并发写入同一 key
  private static writeLocks: Map<string, boolean> = new Map();

  /**
   * 生成规范化缓存键
   * @param prefix 前缀
   * @param id 标识
   */
  static makeKey(prefix: string, id: string): string {
    if (!id) return `${prefix}`;
    const safe = id
      .toString()
      .trim()
      .toLowerCase()
      .replace(/\s+/g, '_')
      .replace(/[^a-z0-9_\-]/g, '');
    return `${prefix}_${safe}`;
  }

  /**
   * 缓存POI数据
   * @param key 缓存键
   * @param data POI数组
   * @param ttlMillis 自定义过期时间（毫秒），可选
   */
  static async cachePOI(key: string, data: POI[], ttlMillis: number = 0): Promise<void> {
    try {
      // 防止并发写入同一 key
      while (DataCacheUtil.writeLocks.get(key)) {
        await new Promise<void>(resolve => setTimeout(resolve, 20));
      }
      DataCacheUtil.writeLocks.set(key, true);

      const context = getContext();
      const pref = await preferences.getPreferences(context, DataCacheUtil.PREF_NAME);

      const cacheData = new CacheData(data, Date.now(), ttlMillis, DataCacheUtil.CACHE_VERSION);
      const cacheStr = JSON.stringify(cacheData);

      await pref.put(key, cacheStr);
      await pref.flush();
      console.info(`✅ 缓存POI数据成功: ${key}, 数量: ${data.length}`);
    } catch (error) {
      console.error('缓存POI失败:', error);
    } finally {
      DataCacheUtil.writeLocks.delete(key);
    }
  }

  /**
   * 获取缓存的POI数据
   * @param key 缓存键
   * @returns Promise<POI[] | null> 如果缓存存在且未过期返回数据，否则返回null
   */
  static async getCachedPOI(key: string): Promise<POI[] | null> {
    try {
      const context = getContext();
      const pref = await preferences.getPreferences(context, DataCacheUtil.PREF_NAME);

      const _rawCache = await pref.get(key, '');
      const cacheStr = typeof _rawCache === 'string' ? _rawCache : '';
      if (!cacheStr) {
        console.info(`📦 缓存未命中: ${key}`);
        return null;
      }
      let cacheData: CacheData | null = null;
      try {
        const parsed: ParsedCacheData = JSON.parse(cacheStr);
        if (!parsed || typeof parsed !== 'object' || !Array.isArray(parsed.data) || typeof parsed.timestamp !== 'number') {
          throw new Error('缓存结构不符合预期');
        }
        cacheData = new CacheData(parsed.data, parsed.timestamp, parsed.ttl || 0, parsed.version || DataCacheUtil.CACHE_VERSION);
      } catch {
        console.warn(`⚠️ 解析缓存失败，删除脏数据: ${key}`);
        try {
          await pref.delete(key);
          await pref.flush();
        } catch {
          console.error('删除脏缓存失败');
        }
        return null;
      }

      const now = Date.now();
      const effectiveTtl = cacheData.ttl && cacheData.ttl > 0 ? cacheData.ttl : DataCacheUtil.CACHE_DURATION;

      if (now - cacheData.timestamp > effectiveTtl) {
        console.info(`⏰ 缓存已过期: ${key}`);
        try {
          await pref.delete(key);
          await pref.flush();
        } catch {
          console.error('清除过期缓存失败');
        }
        return null;
      }
      if (cacheData.version && cacheData.version !== DataCacheUtil.CACHE_VERSION) {
        console.info(`🔧 缓存版本变更，忽略旧缓存: ${key}`);
        return null;
      }
      console.info(`✅ 缓存命中: ${key}, 数量: ${cacheData.data.length}`);
      return cacheData.data.map(item => {
        return new POI(
          item.id,
          item.name,
          item.address,
          item.location,
          item.type,
          item.rating,
          item.photos,
          item.description,
          item.tags,
          item.openHours,
          item.tel,
          item.price
        );
      });
    } catch (error) {
      console.error('获取缓存POI失败:', error);
      return null;
    }
  }

  /**
   * 清除指定缓存
   * @param key 缓存键
   */
  static async clearCache(key: string): Promise<void> {
    try {
      const context = getContext();
      const pref = await preferences.getPreferences(context, DataCacheUtil.PREF_NAME);
      await pref.delete(key);
      await pref.flush();
      console.info(`🗑️ 清除缓存: ${key}`);
    } catch (error) {
      console.error('清除缓存失败:', error);
    }
  }

  /**
   * 清除所有缓存
   */
  static async clearAllCache(): Promise<void> {
    try {
      const context = getContext();
      const pref = await preferences.getPreferences(context, DataCacheUtil.PREF_NAME);
      await pref.clear();
      await pref.flush();
      console.info('🗑️ 已清除所有缓存');
    } catch (error) {
      console.error('清除所有缓存失败:', error);
    }
  }

  /**
   * 检查缓存是否存在且有效
   * @param key 缓存键
   * @returns Promise<boolean>
   */
  static async isCacheValid(key: string): Promise<boolean> {
    try {
      const context = getContext();
      const pref = await preferences.getPreferences(context, DataCacheUtil.PREF_NAME);
      
      const _rawCache = await pref.get(key, '');
      const cacheStr = typeof _rawCache === 'string' ? _rawCache : '';
      if (!cacheStr) {
        return false;
      }
      let cacheData: CacheData | null = null;
      try {
        const parsed: ParsedCacheData = JSON.parse(cacheStr);
        if (!parsed || typeof parsed !== 'object' || !Array.isArray(parsed.data) || typeof parsed.timestamp !== 'number') {
          return false;
        }
        cacheData = new CacheData(parsed.data, parsed.timestamp, parsed.ttl || 0, parsed.version || DataCacheUtil.CACHE_VERSION);
      } catch {
        return false;
      }

      const now = Date.now();
      const effectiveTtl = cacheData.ttl && cacheData.ttl > 0 ? cacheData.ttl : DataCacheUtil.CACHE_DURATION;
      return (now - cacheData.timestamp) <= effectiveTtl;
    } catch (error) {
      console.error('检查缓存有效性失败:', error);
      return false;
    }
  }
}

export default DataCacheUtil;
