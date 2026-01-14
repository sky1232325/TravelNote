import { HomeTab } from './HomeTab'
import { CommunityTab } from './CommunityTab'
import { TravelTab } from './TravelTab'
import { MineTab } from './MineTab'
import RdbUtil, { ProvinceData, CityData } from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { seedDemoData } from '../utils/DemoDataSeeder'

/**
 * 主页 - Tabs导航框架
 */
@Entry
@Component
struct MainPage {
  @State currentTabIndex: number = 0

  async aboutToAppear() {
    // 初始化数据库
    try {
      await RdbUtil.initDB(getContext(this))
      await PreferencesUtil.init(getContext(this))
      
      // 检查是否需要初始化省份城市数据
      const hasInserted = await PreferencesUtil.getDataInsertedFlag()
      const hasDemoData = await PreferencesUtil.getDemoDataInsertedFlag()

      if (!hasInserted) {
        await this.initChinaData()
      }

      if (!hasDemoData) {
        await seedDemoData()
      }
    } catch (err) {
      console.error('初始化失败:', err)
    }
  }

  // 初始化全国省份城市数据
  async initChinaData() {
    try {
      // 省份数据
      const provinces: ProvinceData[] = [
        { provinceId: 'p01', provinceName: '北京市' },
        { provinceId: 'p02', provinceName: '天津市' },
        { provinceId: 'p03', provinceName: '河北省' },
        { provinceId: 'p04', provinceName: '山西省' },
        { provinceId: 'p05', provinceName: '内蒙古自治区' },
        { provinceId: 'p06', provinceName: '辽宁省' },
        { provinceId: 'p07', provinceName: '吉林省' },
        { provinceId: 'p08', provinceName: '黑龙江省' },
        { provinceId: 'p09', provinceName: '上海市' },
        { provinceId: 'p10', provinceName: '江苏省' },
        { provinceId: 'p11', provinceName: '浙江省' },
        { provinceId: 'p12', provinceName: '安徽省' },
        { provinceId: 'p13', provinceName: '福建省' },
        { provinceId: 'p14', provinceName: '江西省' },
        { provinceId: 'p15', provinceName: '山东省' },
        { provinceId: 'p16', provinceName: '河南省' },
        { provinceId: 'p17', provinceName: '湖北省' },
        { provinceId: 'p18', provinceName: '湖南省' },
        { provinceId: 'p19', provinceName: '广东省' },
        { provinceId: 'p20', provinceName: '广西壮族自治区' },
        { provinceId: 'p21', provinceName: '海南省' },
        { provinceId: 'p22', provinceName: '重庆市' },
        { provinceId: 'p23', provinceName: '四川省' },
        { provinceId: 'p24', provinceName: '贵州省' },
        { provinceId: 'p25', provinceName: '云南省' },
        { provinceId: 'p26', provinceName: '西藏自治区' },
        { provinceId: 'p27', provinceName: '陕西省' },
        { provinceId: 'p28', provinceName: '甘肃省' },
        { provinceId: 'p29', provinceName: '青海省' },
        { provinceId: 'p30', provinceName: '宁夏回族自治区' },
        { provinceId: 'p31', provinceName: '新疆维吾尔自治区' },
        // 国际目的地集合
        { provinceId: 'p90', provinceName: '国际目的地' }
      ]

      await RdbUtil.insertProvinces(provinces)

      // 部分热门城市数据（每个省份添加几个主要城市）
      const cities: CityData[] = [
        // 北京
        { cityId: 'c0101', cityName: '北京市', provinceId: 'p01', cityIntro: '中国首都，历史文化名城' },
        // 天津
        { cityId: 'c0201', cityName: '天津市', provinceId: 'p02', cityIntro: '北方重要港口城市' },
        // 河北
        { cityId: 'c0301', cityName: '石家庄市', provinceId: 'p03', cityIntro: '河北省省会' },
        { cityId: 'c0302', cityName: '秦皇岛市', provinceId: 'p03', cityIntro: '北戴河海滨度假地' },
        { cityId: 'c0303', cityName: '承德市', provinceId: 'p03', cityIntro: '避暑山庄世界遗产' },
        { cityId: 'c0304', cityName: '唐山市', provinceId: 'p03', cityIntro: '海滨工业与历史文化城市' },
        // 山西
        { cityId: 'c0401', cityName: '太原市', provinceId: 'p04', cityIntro: '山西省省会，晋商故里' },
        { cityId: 'c0402', cityName: '大同市', provinceId: 'p04', cityIntro: '云冈石窟所在地' },
        { cityId: 'c0403', cityName: '晋中市', provinceId: 'p04', cityIntro: '平遥古城与乔家大院' },
        // 内蒙古
        { cityId: 'c0501', cityName: '呼和浩特市', provinceId: 'p05', cityIntro: '草原之都' },
        { cityId: 'c0502', cityName: '呼伦贝尔市', provinceId: 'p05', cityIntro: '世界最美草原' },
        // 辽宁
        { cityId: 'c0601', cityName: '沈阳市', provinceId: 'p06', cityIntro: '东北重镇' },
        { cityId: 'c0602', cityName: '大连市', provinceId: 'p06', cityIntro: '浪漫海滨城市' },
        { cityId: 'c0603', cityName: '鞍山市', provinceId: 'p06', cityIntro: '钢铁之都，千山风景区' },
        // 吉林
        { cityId: 'c0701', cityName: '长春市', provinceId: 'p07', cityIntro: '汽车之城' },
        { cityId: 'c0702', cityName: '吉林市', provinceId: 'p07', cityIntro: '雾凇之都' },
        { cityId: 'c0703', cityName: '延边州', provinceId: 'p07', cityIntro: '朝鲜族风情与长白山门户' },
        // 黑龙江
        { cityId: 'c0801', cityName: '哈尔滨市', provinceId: 'p08', cityIntro: '冰城，索菲亚教堂' },
        { cityId: 'c0802', cityName: '漠河市', provinceId: 'p08', cityIntro: '中国最北城市，极光之城' },
        { cityId: 'c0803', cityName: '牡丹江市', provinceId: 'p08', cityIntro: '镜泊湖与雪乡门户' },
        // 上海
        { cityId: 'c0901', cityName: '上海市', provinceId: 'p09', cityIntro: '魔都，国际金融中心' },
        // 江苏
        { cityId: 'c1001', cityName: '南京市', provinceId: 'p10', cityIntro: '六朝古都' },
        { cityId: 'c1002', cityName: '苏州市', provinceId: 'p10', cityIntro: '园林水乡' },
        { cityId: 'c1003', cityName: '无锡市', provinceId: 'p10', cityIntro: '太湖之畔，工商重镇' },
        // 浙江
        { cityId: 'c1101', cityName: '杭州市', provinceId: 'p11', cityIntro: '人间天堂，西湖美景' },
        { cityId: 'c1102', cityName: '宁波市', provinceId: 'p11', cityIntro: '港口城市' },
        { cityId: 'c1103', cityName: '舟山市', provinceId: 'p11', cityIntro: '海岛城市，普陀山所在地' },
        { cityId: 'c1104', cityName: '温州市', provinceId: 'p11', cityIntro: '海港与商贸名城' },
        { cityId: 'c1105', cityName: '嘉兴市', provinceId: 'p11', cityIntro: '江南水乡与南湖红船' },
        // 安徽
        { cityId: 'c1201', cityName: '合肥市', provinceId: 'p12', cityIntro: '安徽省省会' },
        { cityId: 'c1202', cityName: '黄山市', provinceId: 'p12', cityIntro: '黄山世界遗产' },
        { cityId: 'c1203', cityName: '芜湖市', provinceId: 'p12', cityIntro: '长江畔制造业城市' },
        // 福建
        { cityId: 'c1301', cityName: '福州市', provinceId: 'p13', cityIntro: '福文化起源地' },
        { cityId: 'c1302', cityName: '厦门市', provinceId: 'p13', cityIntro: '海岛花园城市' },
        { cityId: 'c1303', cityName: '泉州市', provinceId: 'p13', cityIntro: '海上丝路起点' },
        // 江西
        { cityId: 'c1401', cityName: '南昌市', provinceId: 'p14', cityIntro: '八一军旗升起地' },
        { cityId: 'c1402', cityName: '景德镇市', provinceId: 'p14', cityIntro: '千年瓷都' },
        { cityId: 'c1403', cityName: '赣州市', provinceId: 'p14', cityIntro: '客家摇篮与红色故都' },
        // 山东
        { cityId: 'c1501', cityName: '济南市', provinceId: 'p15', cityIntro: '泉城' },
        { cityId: 'c1502', cityName: '青岛市', provinceId: 'p15', cityIntro: '帆船之都，啤酒之城' },
        { cityId: 'c1503', cityName: '烟台市', provinceId: 'p15', cityIntro: '海滨葡萄酒之城' },
        // 河南
        { cityId: 'c1601', cityName: '郑州市', provinceId: 'p16', cityIntro: '中原交通枢纽' },
        { cityId: 'c1602', cityName: '洛阳市', provinceId: 'p16', cityIntro: '十三朝古都' },
        { cityId: 'c1603', cityName: '开封市', provinceId: 'p16', cityIntro: '北宋故都，清明上河园' },
        // 湖北
        { cityId: 'c1701', cityName: '武汉市', provinceId: 'p17', cityIntro: '九省通衢' },
        { cityId: 'c1702', cityName: '宜昌市', provinceId: 'p17', cityIntro: '三峡门户' },
        { cityId: 'c1703', cityName: '襄阳市', provinceId: 'p17', cityIntro: '汉江明珠' },
        { cityId: 'c1704', cityName: '黄石市', provinceId: 'p17', cityIntro: '鄂东工业城市，近黄鹤楼' },
        // 湖南
        { cityId: 'c1801', cityName: '长沙市', provinceId: 'p18', cityIntro: '娱乐之都' },
        { cityId: 'c1802', cityName: '张家界市', provinceId: 'p18', cityIntro: '世界自然遗产' },
        { cityId: 'c1803', cityName: '凤凰县', provinceId: 'p18', cityIntro: '中国最美小城' },
        { cityId: 'c1804', cityName: '岳阳市', provinceId: 'p18', cityIntro: '洞庭湖畔，岳阳楼所在地' },
        // 广东
        { cityId: 'c1901', cityName: '广州市', provinceId: 'p19', cityIntro: '千年商都' },
        { cityId: 'c1902', cityName: '深圳市', provinceId: 'p19', cityIntro: '科技创新之城' },
        { cityId: 'c1903', cityName: '珠海市', provinceId: 'p19', cityIntro: '浪漫海滨' },
        { cityId: 'c1904', cityName: '惠州市', provinceId: 'p19', cityIntro: '滨海生态与客家文化' },
        // 广西
        { cityId: 'c2001', cityName: '南宁市', provinceId: 'p20', cityIntro: '绿城' },
        { cityId: 'c2002', cityName: '桂林市', provinceId: 'p20', cityIntro: '山水甲天下' },
        { cityId: 'c2003', cityName: '北海市', provinceId: 'p20', cityIntro: '银滩与涠洲岛海岛风情' },
        // 海南
        { cityId: 'c2101', cityName: '海口市', provinceId: 'p21', cityIntro: '滨海省会' },
        { cityId: 'c2102', cityName: '三亚市', provinceId: 'p21', cityIntro: '热带度假天堂' },
        { cityId: 'c2103', cityName: '儋州市', provinceId: 'p21', cityIntro: '儋耳古城与滨海渔港' },
        // 重庆
        { cityId: 'c2201', cityName: '重庆市', provinceId: 'p22', cityIntro: '山城火锅之都' },
        { cityId: 'c2202', cityName: '武隆区', provinceId: 'p22', cityIntro: '喀斯特天坑地缝景观' },
        // 四川
        { cityId: 'c2301', cityName: '成都市', provinceId: 'p23', cityIntro: '天府之国' },
        { cityId: 'c2302', cityName: '九寨沟县', provinceId: 'p23', cityIntro: '童话世界' },
        { cityId: 'c2303', cityName: '峨眉山市', provinceId: 'p23', cityIntro: '佛教名山' },
        { cityId: 'c2304', cityName: '攀枝花市', provinceId: 'p23', cityIntro: '阳光花城，康养胜地' },
        // 贵州
        { cityId: 'c2401', cityName: '贵阳市', provinceId: 'p24', cityIntro: '高原之城' },
        { cityId: 'c2402', cityName: '遵义市', provinceId: 'p24', cityIntro: '红色名城' },
        { cityId: 'c2403', cityName: '安顺市', provinceId: 'p24', cityIntro: '黄果树瀑布所在地' },
        // 云南
        { cityId: 'c2501', cityName: '昆明市', provinceId: 'p25', cityIntro: '春城' },
        { cityId: 'c2502', cityName: '大理市', provinceId: 'p25', cityIntro: '风花雪月' },
        { cityId: 'c2503', cityName: '丽江市', provinceId: 'p25', cityIntro: '艳遇之都' },
        { cityId: 'c2504', cityName: '西双版纳州', provinceId: 'p25', cityIntro: '热带雨林风情' },
        { cityId: 'c2505', cityName: '香格里拉市', provinceId: 'p25', cityIntro: '雪山峡谷与藏式风情' },
        // 西藏
        { cityId: 'c2601', cityName: '拉萨市', provinceId: 'p26', cityIntro: '圣城布达拉宫' },
        { cityId: 'c2602', cityName: '林芝市', provinceId: 'p26', cityIntro: '雪域江南' },
        { cityId: 'c2603', cityName: '日喀则市', provinceId: 'p26', cityIntro: '珠峰门户与后藏重镇' },
        // 陕西
        { cityId: 'c2701', cityName: '西安市', provinceId: 'p27', cityIntro: '十三朝古都' },
        { cityId: 'c2702', cityName: '延安市', provinceId: 'p27', cityIntro: '红色圣地' },
        { cityId: 'c2703', cityName: '宝鸡市', provinceId: 'p27', cityIntro: '关中平原西部枢纽' },
        // 甘肃
        { cityId: 'c2801', cityName: '兰州市', provinceId: 'p28', cityIntro: '黄河穿城而过' },
        { cityId: 'c2802', cityName: '敦煌市', provinceId: 'p28', cityIntro: '莫高窟与鸣沙山' },
        { cityId: 'c2803', cityName: '张掖市', provinceId: 'p28', cityIntro: '七彩丹霞风景名胜' },
        // 青海
        { cityId: 'c2901', cityName: '西宁市', provinceId: 'p29', cityIntro: '青藏高原门户' },
        { cityId: 'c2902', cityName: '茶卡盐湖', provinceId: 'p29', cityIntro: '天空之镜' },
        { cityId: 'c2903', cityName: '德令哈市', provinceId: 'p29', cityIntro: '柴达木盆地新城' },
        // 宁夏
        { cityId: 'c3001', cityName: '银川市', provinceId: 'p30', cityIntro: '塞上江南' },
        { cityId: 'c3002', cityName: '中卫市', provinceId: 'p30', cityIntro: '沙坡头与黄河穿城' },
        // 新疆
        { cityId: 'c3101', cityName: '乌鲁木齐市', provinceId: 'p31', cityIntro: '亚心之都' },
        { cityId: 'c3102', cityName: '喀什市', provinceId: 'p31', cityIntro: '丝路名城' },
        { cityId: 'c3103', cityName: '库尔勒市', provinceId: 'p31', cityIntro: '孔雀河畔，香梨之乡' },
        // 国际目的地
        { cityId: 'c9001', cityName: '东京', provinceId: 'p90', cityIntro: '日本首都，霓虹都市' },
        { cityId: 'c9002', cityName: '大阪', provinceId: 'p90', cityIntro: '日本美食与商贸中心' },
        { cityId: 'c9003', cityName: '纽约', provinceId: 'p90', cityIntro: '世界金融之都' },
        { cityId: 'c9004', cityName: '伦敦', provinceId: 'p90', cityIntro: '英伦文化与艺术之城' },
        { cityId: 'c9005', cityName: '巴黎', provinceId: 'p90', cityIntro: '浪漫与时尚之都' },
        { cityId: 'c9006', cityName: '悉尼', provinceId: 'p90', cityIntro: '海港歌剧院之城' },
        { cityId: 'c9007', cityName: '曼谷', provinceId: 'p90', cityIntro: '东南亚度假天堂' },
        { cityId: 'c9008', cityName: '首尔', provinceId: 'p90', cityIntro: '韩流文化中心' },
        { cityId: 'c9009', cityName: '新加坡', provinceId: 'p90', cityIntro: '花园城市国家' },
        { cityId: 'c9010', cityName: '迪拜', provinceId: 'p90', cityIntro: '沙漠中的未来之城' }
      ]

      await RdbUtil.insertCities(cities)

      // 标记数据已插入
      await PreferencesUtil.saveDataInsertedFlag(true)
      console.info('省份城市数据初始化完成')
    } catch (err) {
      console.error('初始化省份城市数据失败:', err)
    }
  }

  build() {
    Tabs({ index: this.currentTabIndex }) {
      TabContent() {
        HomeTab()
      }
      .tabBar(this.TabBuilder('主页', 0, '🏠', '🏠'))

      TabContent() {
        CommunityTab({ currentTabIndex: $currentTabIndex })
      }
      .tabBar(this.TabBuilder('社区', 1, '💬', '💬'))

      TabContent() {
        TravelTab()
      }
      .tabBar(this.TabBuilder('出行', 2, '✈️', '✈️'))

      TabContent() {
        MineTab()
      }
      .tabBar(this.TabBuilder('我的', 3, '👤', '👤'))
    }
    .barPosition(BarPosition.End)
    .barMode(BarMode.Fixed)
    .onChange((index: number) => {
      this.currentTabIndex = index
    })
    .width('100%')
    .height('100%')
  }

  @Builder
  TabBuilder(title: string, index: number, normalIcon: string, selectedIcon: string) {
    Column() {
      Text(this.currentTabIndex === index ? selectedIcon : normalIcon)
        .fontSize(24)
        .margin({ bottom: 4 })
      
      Text(title)
        .fontSize(12)
        .fontColor(this.currentTabIndex === index ? '#FF6B35' : '#999999')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
