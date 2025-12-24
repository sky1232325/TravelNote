/**
 * 位置信息模型
 */
export class Location {
  lat: number = 0;  // 纬度
  lng: number = 0;  // 经度

  constructor(lat: number, lng: number) {
    this.lat = lat;
    this.lng = lng;
  }
}

/**
 * POI（兴趣点）模型
 */
export class POI {
  id: string = '';              // POI ID
  name: string = '';            // 名称
  address: string = '';         // 地址
  location: Location;           // 经纬度
  type: string = '';            // 类型：景点/餐饮/酒店
  rating: number = 0;           // 评分 0-5
  photos: string[] = [];        // 图片URL列表
  description: string = '';     // 描述
  tags: string[] = [];          // 标签
  openHours: string = '';       // 营业时间
  tel: string = '';             // 电话
  price: string = '';           // 价格区间

  constructor(
    id: string = '',
    name: string = '',
    address: string = '',
    location: Location = new Location(0, 0),
    type: string = '',
    rating: number = 0,
    photos: string[] = [],
    description: string = '',
    tags: string[] = [],
    openHours: string = '',
    tel: string = '',
    price: string = ''
  ) {
    this.id = id;
    this.name = name;
    this.address = address;
    this.location = location;
    this.type = type;
    this.rating = rating;
    this.photos = photos;
    this.description = description;
    this.tags = tags;
    this.openHours = openHours;
    this.tel = tel;
    this.price = price;
  }
}
