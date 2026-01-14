/**
 * API配置管理
 */
export class ApiConfig {
  // 高德地图API Key
  // 请在这里替换为您自己的API Key
  // 获取地址：https://console.amap.com/dev/key/app
  static readonly AMAP_KEY = ''; // 请配置您的高德API Key
  
  // MiMo AI API Key
  static readonly MIMO_API_KEY = ''; // 请配置您的MiMo AI API Key
  
  // 缓存配置
  static readonly CACHE_DURATION_DAYS = 3;  // 缓存保留天数
  static readonly MAX_CACHE_SIZE_MB = 50;   // 最大缓存大小（MB）
  
  // 高德地图POI类型代码
  static readonly POI_TYPE_SCENIC = '110000';      // 景点
  static readonly POI_TYPE_FOOD = '050000';        // 餐饮
  static readonly POI_TYPE_HOTEL = '100000';       // 住宿
  static readonly POI_TYPE_SHOPPING = '060000';    // 购物
  static readonly POI_TYPE_ENTERTAINMENT = '080000'; // 休闲娱乐
  
  // API请求配置
  static readonly REQUEST_TIMEOUT = 10000;  // 请求超时时间（毫秒）
  static readonly MAX_POI_RESULTS = 20;     // 单次最多返回POI数量
}
