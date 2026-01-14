import DataCacheUtil from '../utils/DataCacheUtil';
import { POI, Location } from '../models/POI';
import RdbUtil from '../utils/RdbUtil';
import { City } from '../models/City';
import { Strategy } from '../models/Strategy';

/**
 * 数据源管理器
 * 统一管理本地数据和API数据
 * 优先从缓存读取，缓存未命中时调用API
 */
export class DataSourceManager {
  private static convertCityToPOI(city: City, category: string): POI {
    return new POI(
      city.cityId,
      city.cityName,
      city.cityIntro || '',
      new Location(0, 0),
      category,
      0,
      [],
      city.cityIntro || '',
      [category],
      '',
      '',
      ''
    );
  }

  private static convertStrategyToPOI(strategy: Strategy): POI {
    return new POI(
      strategy.strategyId,
      strategy.title,
      '',
      new Location(0, 0),
      '攻略',
      0,
      [],
      strategy.content,
      ['攻略'],
      '',
      '',
      ''
    );
  }

  /**
   * 获取城市景点
   * @param cityName 城市名称
   * @returns Promise<POI[]>
   */
  static async getCityAttractions(cityName: string): Promise<POI[]> {
    const cacheKey = DataCacheUtil.makeKey('attractions', cityName);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached) {
      console.log(`📦 从缓存获取${cityName}景点数据`);
      return cached;
    }

    const cities = await RdbUtil.searchCities(cityName);
    const pois = cities.map((city) => DataSourceManager.convertCityToPOI(city, '景点'));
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

    const cities = await RdbUtil.searchCities(cityName);
    const pois = cities.map((city) => DataSourceManager.convertCityToPOI(city, '美食'));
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

    const cities = await RdbUtil.searchCities(cityName);
    const pois = cities.map((city) => DataSourceManager.convertCityToPOI(city, '酒店'));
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
    console.log(`🔍 本地搜索POI: ${keywords} @ ${city || '全国'}`);
    const cityMatches = await RdbUtil.searchCities(keywords);
    const cityPois = cityMatches.map((c) => DataSourceManager.convertCityToPOI(c, '城市'));

    const strategies = await RdbUtil.queryAllStrategies();
    const strategyPois = strategies
      .filter((s) => s.title.includes(keywords) || s.content.includes(keywords))
      .map((s) => DataSourceManager.convertStrategyToPOI(s));

    return cityPois.concat(strategyPois);
  }

  /**
   * 获取POI详情
   * @param poiId POI ID
   * @returns Promise<POI | null>
   */
  static async getPOIDetail(poiId: string): Promise<POI | null> {
    const cacheKey = DataCacheUtil.makeKey('poi_detail', poiId);
    const cached = await DataCacheUtil.getCachedPOI(cacheKey);
    if (cached && cached.length > 0) {
      console.log(`📦 从缓存获取POI详情: ${poiId}`);
      return cached[0];
    }

    const city = await RdbUtil.queryCityById(poiId);
    if (city) {
      const poi = DataSourceManager.convertCityToPOI(city, '城市');
      await DataCacheUtil.cachePOI(cacheKey, [poi]);
      return poi;
    }

    const strategies = await RdbUtil.queryAllStrategies();
    const strategy = strategies.find((s) => s.strategyId === poiId);
    if (strategy) {
      const poi = DataSourceManager.convertStrategyToPOI(strategy);
      await DataCacheUtil.cachePOI(cacheKey, [poi]);
      return poi;
    }

    return null;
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
    types: string = '城市'
  ): Promise<POI[]> {
    console.log(`📍 本地模式周边搜索(近似匹配): ${location}, 半径: ${radius}米`);
    // 无真实坐标数据，返回全部城市作为占位结果
    const cities = await RdbUtil.queryAllCities();
    return cities.map((c) => DataSourceManager.convertCityToPOI(c, '城市'));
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
