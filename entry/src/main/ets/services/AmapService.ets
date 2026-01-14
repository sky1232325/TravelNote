import http from '@ohos.net.http';
import { POI, Location } from '../models/POI';
import { ApiConfig } from '../config/ApiConfig';

/**
 * POI原始数据接口
 */
class POIData {
  id: string = '';
  name: string = '';
  type: string = '';
  location: string = '';
  address: string = '';
  pname: string = '';
  cityname: string = '';
  adname: string = '';
  tel: string = '';
  photos: PhotoData[] = [];
  biz_ext: BizExt = new BizExt();
}

class PhotoData {
  url: string = '';
}

class BizExt {
  rating: string = '';
  introduction: string = '';
  open_time: string = '';
  cost: string = '';
}

/**
 * 高德地图API响应数据接口
 */
class AmapResponse {
  status: string = '';
  info: string = '';
  infocode: string = '';
  count: string = '';
  pois: POIData[] = [];
}

/**
 * 高德地图服务
 * 提供POI搜索、详情查询、周边搜索等功能
 */
export class AmapService {
  private static readonly BASE_URL = 'https://restapi.amap.com/v3';

  /**
   * 搜索POI（兴趣点）
   * @param keywords 关键词（如"西湖"）
   * @param city 城市名称（如"杭州"）
   * @param types POI类型代码（景点:110000 餐饮:050000 酒店:100000）
   * @returns Promise<POI[]>
   */
  static async searchPOI(
    keywords: string,
    city: string = '',
    types: string = ApiConfig.POI_TYPE_SCENIC
  ): Promise<POI[]> {
    if (!ApiConfig.AMAP_KEY || ApiConfig.AMAP_KEY.trim() === '') {
      console.warn('⚠️ 高德API Key未配置');
      return [];
    }

    const url = `${AmapService.BASE_URL}/place/text?` +
      `key=${ApiConfig.AMAP_KEY}&` +
      `keywords=${encodeURIComponent(keywords)}&` +
      `city=${encodeURIComponent(city)}&` +
      `types=${types}&` +
      `offset=${ApiConfig.MAX_POI_RESULTS}&` +
      `page=1&` +
      `extensions=all`;

    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        },
        readTimeout: ApiConfig.REQUEST_TIMEOUT,
        connectTimeout: ApiConfig.REQUEST_TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result as string) as AmapResponse;
        if (data.status === '1' && data.pois) {
          console.info(`✅ 高德API搜索成功：找到${data.pois.length}个POI`);
          return AmapService.parsePOIList(data.pois);
        } else {
          console.error('高德API返回错误:', data.info);
        }
      } else {
        console.error('高德API请求失败:', response.responseCode);
      }
      
      return [];
    } catch (error) {
      console.error('搜索POI失败:', error);
      return [];
    }
  }

  /**
   * 获取POI详情
   * @param poiId POI的唯一标识
   * @returns Promise<POI | null>
   */
  static async getPOIDetail(poiId: string): Promise<POI | null> {
    if (!ApiConfig.AMAP_KEY || ApiConfig.AMAP_KEY.trim() === '') {
      console.warn('⚠️ 高德API Key未配置');
      return null;
    }

    const url = `${AmapService.BASE_URL}/place/detail?` +
      `key=${ApiConfig.AMAP_KEY}&` +
      `id=${poiId}`;

    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        readTimeout: ApiConfig.REQUEST_TIMEOUT,
        connectTimeout: ApiConfig.REQUEST_TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result as string) as AmapResponse;
        if (data.status === '1' && data.pois && data.pois.length > 0) {
          return AmapService.parsePOI(data.pois[0]);
        }
      }
      
      return null;
    } catch (error) {
      console.error('获取POI详情失败:', error);
      return null;
    }
  }

  /**
   * 周边搜索
   * @param location 位置（格式："经度,纬度" 如 "116.397428,39.90923"）
   * @param radius 搜索半径（米）
   * @param types POI类型
   * @returns Promise<POI[]>
   */
  static async searchAround(
    location: string,
    radius: number = 3000,
    types: string = ApiConfig.POI_TYPE_SCENIC
  ): Promise<POI[]> {
    if (!ApiConfig.AMAP_KEY || ApiConfig.AMAP_KEY.trim() === '') {
      console.warn('⚠️ 高德API Key未配置');
      return [];
    }

    const url = `${AmapService.BASE_URL}/place/around?` +
      `key=${ApiConfig.AMAP_KEY}&` +
      `location=${location}&` +
      `types=${types}&` +
      `radius=${radius}&` +
      `offset=${ApiConfig.MAX_POI_RESULTS}&` +
      `extensions=all`;

    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        readTimeout: ApiConfig.REQUEST_TIMEOUT,
        connectTimeout: ApiConfig.REQUEST_TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result as string) as AmapResponse;
        if (data.status === '1' && data.pois) {
          return AmapService.parsePOIList(data.pois);
        }
      }
      
      return [];
    } catch (error) {
      console.error('周边搜索失败:', error);
      return [];
    }
  }

  /**
   * 解析POI列表
   */
  private static parsePOIList(pois: POIData[]): POI[] {
    const result: POI[] = [];
    for (let i = 0; i < pois.length; i++) {
      const poi = AmapService.parsePOI(pois[i]);
      if (poi) {
        result.push(poi);
      }
    }
    return result;
  }

  /**
   * 解析单个POI数据
   */
  private static parsePOI(data: POIData): POI | null {
    try {
      // 解析经纬度
      const locParts = data.location.split(',');
      const lat = parseFloat(locParts[1] || '0');
      const lng = parseFloat(locParts[0] || '0');
      const safeLat = Number.isFinite(lat) ? lat : 0;
      const safeLng = Number.isFinite(lng) ? lng : 0;
      const location = new Location(safeLat, safeLng);

      // 解析图片列表
      const photos: string[] = [];
      if (data.photos && data.photos.length > 0) {
        for (let i = 0; i < data.photos.length; i++) {
          if (data.photos[i].url) {
            photos.push(data.photos[i].url);
          }
        }
      }

      // 解析标签
      const tags = AmapService.parseTags(data.type || '');

      // 构建地址
      const address = data.address ||
        `${data.pname || ''}${data.cityname || ''}${data.adname || ''}`;

      // 创建POI对象
      return new POI(
        data.id || '',
        data.name || '未命名',
        address,
        location,
        AmapService.getTypeZhName(data.type || ''),
        parseFloat(data.biz_ext?.rating || '0'),
        photos,
        data.biz_ext?.introduction || '',
        tags,
        data.biz_ext?.open_time || '',
        data.tel || '',
        data.biz_ext?.cost || ''
      );
    } catch (error) {
      console.error('解析POI失败:', error);
      return null;
    }
  }

  /**
   * POI类型代码转中文名称
   */
  private static getTypeZhName(typeCode: string): string {
    const typeMap: Record<string, string> = {
      '110000': '景点',
      '050000': '餐饮',
      '100000': '住宿',
      '060000': '购物',
      '070000': '生活服务',
      '080000': '体育休闲',
      '090000': '医疗保健'
    };
    
    if (typeCode.length >= 6) {
      const mainType = typeCode.substring(0, 6);
      return typeMap[mainType] || '其他';
    }
    return '其他';
  }

  /**
   * 解析POI标签
   */
  private static parseTags(typeCode: string): string[] {
    const tags: string[] = [];
    
    if (typeCode.startsWith('11')) {
      tags.push('景点');
    } else if (typeCode.startsWith('05')) {
      tags.push('美食');
    } else if (typeCode.startsWith('10')) {
      tags.push('住宿');
    } else if (typeCode.startsWith('06')) {
      tags.push('购物');
    } else if (typeCode.startsWith('08')) {
      tags.push('休闲');
    }
    
    return tags;
  }
}

export default AmapService;
