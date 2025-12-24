import AmapService from './AmapService';
import DataCacheUtil from '../utils/DataCacheUtil';
import { POI } from '../models/POI';
import { ApiConfig } from '../config/ApiConfig';

/**
 * 数据源管理器
 * 统一管理本地数据和API数据
 * 优先从缓存读取，缓存未命中时调用API
 */
export class DataSourceManager {
  /**
   * 获取城市景点
   * @param cityName 城市名称
   * @returns Promise<POI[]>
   */
  static async getCityAttractions(cityName: string): Promise<POI[]> {
    // 1. 尝试从缓存获取
    const cacheKey = DataCacheUtil.makeKey('attractions', cityName);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached) {
      console.log(`📦 从缓存获取${cityName}景点数据`);
      return cached;
    }

    // 2. 从高德API获取
    console.log(`🌐 从高德API获取${cityName}景点数据`);
    const pois = await AmapService.searchPOI(
      '景点',
      cityName,
      ApiConfig.POI_TYPE_SCENIC
    );

    // 3. 缓存结果
    if (pois.length > 0) {
      await DataCacheUtil.cachePOI(cacheKey, pois);
    }

    return pois;
  }

  /**
   * 获取城市美食
   * @param cityName 城市名称
   * @returns Promise<POI[]>
   */
  static async getCityFood(cityName: string): Promise<POI[]> {
    const cacheKey = DataCacheUtil.makeKey('food', cityName);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached) {
      console.log(`📦 从缓存获取${cityName}美食数据`);
      return cached;
    }

    console.log(`🌐 从高德API获取${cityName}美食数据`);
    const pois = await AmapService.searchPOI(
      '美食',
      cityName,
      ApiConfig.POI_TYPE_FOOD
    );

    if (pois.length > 0) {
      await DataCacheUtil.cachePOI(cacheKey, pois);
    }

    return pois;
  }

  /**
   * 获取城市酒店
   * @param cityName 城市名称
   * @returns Promise<POI[]>
   */
  static async getCityHotels(cityName: string): Promise<POI[]> {
    const cacheKey = DataCacheUtil.makeKey('hotels', cityName);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached) {
      console.log(`📦 从缓存获取${cityName}酒店数据`);
      return cached;
    }

    console.log(`🌐 从高德API获取${cityName}酒店数据`);
    const pois = await AmapService.searchPOI(
      '酒店',
      cityName,
      ApiConfig.POI_TYPE_HOTEL
    );

    if (pois.length > 0) {
      await DataCacheUtil.cachePOI(cacheKey, pois);
    }

    return pois;
  }

  /**
   * 搜索POI（不缓存，总是获取最新数据）
   * @param keywords 搜索关键词
   * @param city 城市名称（可选）
   * @returns Promise<POI[]>
   */
  static async searchPOI(keywords: string, city: string = ''): Promise<POI[]> {
    console.log(`🔍 搜索POI: ${keywords} @ ${city || '全国'}`);
    return await AmapService.searchPOI(keywords, city, '');
  }

  /**
   * 获取POI详情
   * @param poiId POI ID
   * @returns Promise<POI | null>
   */
  static async getPOIDetail(poiId: string): Promise<POI | null> {
    // POI详情也缓存
    const cacheKey = DataCacheUtil.makeKey('poi_detail', poiId);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached && cached.length > 0) {
      console.log(`📦 从缓存获取POI详情: ${poiId}`);
      return cached[0];
    }

    const poi = await AmapService.getPOIDetail(poiId);
    if (poi) {
      await DataCacheUtil.cachePOI(cacheKey, [poi]);
    }

    return poi;
  }

  /**
   * 周边搜索
   * @param location 位置（格式："经度,纬度"）
   * @param radius 搜索半径（米）
   * @param types POI类型
   * @returns Promise<POI[]>
   */
  static async searchAround(
    location: string,
    radius: number = 3000,
    types: string = ApiConfig.POI_TYPE_SCENIC
  ): Promise<POI[]> {
    // 周边搜索不缓存，总是获取实时数据
    console.log(`📍 周边搜索: ${location}, 半径: ${radius}米`);
    return await AmapService.searchAround(location, radius, types);
  }

  /**
   * 清除指定城市的缓存
   * @param cityName 城市名称
   */
  static async clearCityCache(cityName: string): Promise<void> {
    await DataCacheUtil.clearCache(DataCacheUtil.makeKey('attractions', cityName));
    await DataCacheUtil.clearCache(DataCacheUtil.makeKey('food', cityName));
    await DataCacheUtil.clearCache(DataCacheUtil.makeKey('hotels', cityName));
    console.log(`🗑️ 已清除${cityName}的所有缓存`);
  }

  /**
   * 清除所有缓存
   */
  static async clearAllCache(): Promise<void> {
    await DataCacheUtil.clearAllCache();
  }
}

export default DataSourceManager;
