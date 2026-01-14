import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import DataSourceManager from '../services/DataSourceManager'
import { City } from '../models/City'
import { Strategy } from '../models/Strategy'
import { Photo } from '../models/Photo'
import { POI } from '../models/POI'
import { EmptyView } from '../components/EmptyView'

/**
 * 城市详情页
 */
@Entry
@Component
struct CityDetailPage {
  @State cityId: string = ''
  @State cityName: string = ''
  @State city: City | null = null
  @State currentTabIndex: number = 0
  @State strategies: Strategy[] = []
  @State photos: Photo[] = []
  @State currentUserId: string = ''
  @State realAttractions: POI[] = []  // 真实景点数据
  @State realFood: POI[] = []         // 真实美食数据
  @State loadingPOI: boolean = false  // POI加载状态

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.cityId = params['cityId'] as string
    this.cityName = params['cityName'] as string

    console.info('=== CityDetailPage 初始化 ===')
    console.info('接收到的参数 - cityId:', this.cityId, ', cityName:', this.cityName)

    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    await this.loadCityData()
    await this.loadRealPOIData()  // 加载真实POI数据
  }

  async loadCityData() {
    try {
      console.info('CityDetailPage: 开始加载城市数据, cityId:', this.cityId)
      this.city = await RdbUtil.queryCityById(this.cityId)
      console.info('CityDetailPage: 查询到城市:', this.city?.cityName, ', ID:', this.city?.cityId)
      
      await this.loadStrategies()
      await this.loadPhotos()
    } catch (err) {
      console.error('加载城市数据失败:', err)
    }
  }

  async loadStrategies() {
    try {
      console.info('CityDetailPage: 开始查询攻略, cityId:', this.cityId)
      this.strategies = await RdbUtil.queryStrategiesByCityId(this.cityId)
      console.info('CityDetailPage: 查询到攻略数量:', this.strategies.length)
      
      // 输出每个攻略的详细信息
      this.strategies.forEach((s, index) => {
        console.info(`  攻略${index + 1}: ${s.title} (cityId: ${s.cityId})`)
      })
    } catch (err) {
      console.error('加载攻略失败:', err)
    }
  }

  async loadPhotos() {
    try {
      console.info('CityDetailPage: 开始查询照片, cityId:', this.cityId)
      this.photos = await RdbUtil.queryPhotosByCityId(this.cityId)
      console.info('CityDetailPage: 查询到照片数量:', this.photos.length)
      
      // 输出每个照片的详细信息
      this.photos.forEach((p, index) => {
        console.info(`  照片${index + 1}: ${p.description} (cityId: ${p.cityId})`)
      })
    } catch (err) {
      console.error('加载图片失败:', err)
    }
  }

  /**
   * 加载真实POI数据（来自高德地图）
   */
  async loadRealPOIData() {
    if (!this.cityName) {
      return;
    }

    this.loadingPOI = true;
    try {
      // 并行加载景点和美食数据
      const attractionsPromise = DataSourceManager.getCityAttractions(this.cityName);
      const foodPromise = DataSourceManager.getCityFood(this.cityName);

      const results = await Promise.all([attractionsPromise, foodPromise]);
      this.realAttractions = results[0];
      this.realFood = results[1];

      console.info(`✅ 加载POI数据成功: 景点${this.realAttractions.length}个, 美食${this.realFood.length}个`);
    } catch (err) {
      console.error('加载POI数据失败:', err);
    } finally {
      this.loadingPOI = false;
    }
  }

  hasStrategies(): boolean {
    return this.strategies.length > 0
  }

  hasPhotos(): boolean {
    return this.photos.length > 0
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Text('←').fontSize(20)
          .width(24)
          .height(24)
          .onClick(() => {
            router.back()
          })

        Text(this.cityName)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 24 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      // 城市头图
      Stack({ alignContent: Alignment.Bottom }) {
        Text('📱')
          .width('100%')
          .height(200)

        Column() {
          Text(this.cityName)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          
          if (this.city && this.city.cityIntro) {
            Text(this.city.cityIntro)
              .fontSize(14)
              .fontColor(Color.White)
              .margin({ top: 8 })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('rgba(0,0,0,0.3)')
      }
      .width('100%')
      .height(200)

      // 标签页
      Tabs({ index: this.currentTabIndex }) {
        TabContent() {
          // 攻略列表
          if (this.hasStrategies()) {
            List({ space: 12 }) {
              ForEach(this.strategies, (strategy: Strategy) => {
                ListItem() {
                  Column() {
                    Text(strategy.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })

                    Text(strategy.content)
                      .fontSize(14)
                      .fontColor('#666666')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 8 })

                    Row() {
                      Text(strategy.username || '匿名用户')
                        .fontSize(12)
                        .fontColor('#999999')
                      
                      Blank()
                      
                      Row() {
                        Text('❤️').fontSize(20)
                          .fontColor('#FF6B35')
                          .margin({ right: 4 })
                        Text(strategy.likeCount.toString())
                          .fontSize(12)
                          .fontColor('#999999')
                      }
                    }
                    .width('100%')
                    .margin({ top: 12 })
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor(Color.White)
                  .borderRadius(8)
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/StrategyDetailPage',
                    params: {
                      strategyId: strategy.strategyId
                    }
                  })
                })
              })
            }
            .width('100%')
            .height('100%')
            .padding(16)
          } else {
            EmptyView({ message: '暂无攻略，快来分享你的体验吧~' })
          }
        }
        .tabBar('攻略')

        TabContent() {
          // 图片列表
          if (this.hasPhotos()) {
            Grid() {
              ForEach(this.photos, (photo: Photo) => {
                GridItem() {
                  Image(photo.photoPath)
                    .width('100%')
                    .height('100%')
                    .borderRadius(8)
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/PhotoViewPage',
                    params: {
                      cityId: this.cityId,
                      photoIndex: this.photos.indexOf(photo)
                    }
                  })
                })
              })
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsGap(8)
            .columnsGap(8)
            .width('100%')
            .height('100%')
            .padding(16)
          } else {
            EmptyView({ message: '暂无图片，上传你的旅行瞬间~' })
          }
        }
        .tabBar('图片')

        TabContent() {
          // 真实景点数据
          if (this.loadingPOI) {
            Column() {
              Text('🔄')
                .fontSize(48)
                .margin({ bottom: 16 })
              Text('正在加载景点数据...')
                .fontSize(14)
                .fontColor('#999999')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          } else if (this.realAttractions.length > 0) {
            List({ space: 12 }) {
              ForEach(this.realAttractions, (poi: POI) => {
                ListItem() {
                  Row() {
                    // POI图片（如果有）
                    if (poi.photos.length > 0) {
                      Image(poi.photos[0])
                        .width(80)
                        .height(80)
                        .borderRadius(8)
                        .objectFit(ImageFit.Cover)
                    } else {
                      Text('🏞️')
                        .width(80)
                        .height(80)
                        .fontSize(40)
                        .textAlign(TextAlign.Center)
                        .backgroundColor('#F5F5F5')
                        .borderRadius(8)
                    }

                    Column() {
                      Text(poi.name)
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      if (poi.address) {
                        Text(poi.address)
                          .fontSize(12)
                          .fontColor('#999999')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 4 })
                      }

                      Row() {
                        if (poi.rating > 0) {
                          Text('⭐')
                            .fontSize(14)
                            .margin({ right: 4 })
                          Text(poi.rating.toFixed(1))
                            .fontSize(14)
                            .fontColor('#FF6B35')
                            .margin({ right: 12 })
                        }

                        if (poi.tags.length > 0) {
                          Text(poi.tags[0])
                            .fontSize(12)
                            .fontColor('#FF6B35')
                            .backgroundColor('#FFF0EB')
                            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                            .borderRadius(4)
                        }
                      }
                      .margin({ top: 8 })
                    }
                    .layoutWeight(1)
                    .margin({ left: 12 })
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor(Color.White)
                  .borderRadius(8)
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/POIDetailPage',
                    params: { poiId: poi.id }
                  })
                })
              })
            }
            .width('100%')
            .height('100%')
            .padding(16)
          } else {
            Column() {
              Text('📍')
                .fontSize(48)
                .margin({ bottom: 16 })
              Text('暂无景点数据')
                .fontSize(14)
                .fontColor('#999999')
              Text('请配置高德API Key以获取真实数据')
                .fontSize(12)
                .fontColor('#CCCCCC')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          }
        }
        .tabBar('景点')

        TabContent() {
          // 真实美食数据
          if (this.loadingPOI) {
            Column() {
              Text('🔄')
                .fontSize(48)
                .margin({ bottom: 16 })
              Text('正在加载美食数据...')
                .fontSize(14)
                .fontColor('#999999')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          } else if (this.realFood.length > 0) {
            List({ space: 12 }) {
              ForEach(this.realFood, (poi: POI) => {
                ListItem() {
                  Row() {
                    // POI图片
                    if (poi.photos.length > 0) {
                      Image(poi.photos[0])
                        .width(80)
                        .height(80)
                        .borderRadius(8)
                        .objectFit(ImageFit.Cover)
                    } else {
                      Text('🍽️')
                        .width(80)
                        .height(80)
                        .fontSize(40)
                        .textAlign(TextAlign.Center)
                        .backgroundColor('#F5F5F5')
                        .borderRadius(8)
                    }

                    Column() {
                      Text(poi.name)
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      if (poi.address) {
                        Text(poi.address)
                          .fontSize(12)
                          .fontColor('#999999')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 4 })
                      }

                      Row() {
                        if (poi.rating > 0) {
                          Text('⭐')
                            .fontSize(14)
                            .margin({ right: 4 })
                          Text(poi.rating.toFixed(1))
                            .fontSize(14)
                            .fontColor('#FF6B35')
                            .margin({ right: 12 })
                        }

                        if (poi.price) {
                          Text(`💰 ${poi.price}`)
                            .fontSize(12)
                            .fontColor('#666666')
                        }
                      }
                      .margin({ top: 8 })
                    }
                    .layoutWeight(1)
                    .margin({ left: 12 })
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor(Color.White)
                  .borderRadius(8)
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/POIDetailPage',
                    params: { poiId: poi.id }
                  })
                })
              })
            }
            .width('100%')
            .height('100%')
            .padding(16)
          } else {
            Column() {
              Text('🍜')
                .fontSize(48)
                .margin({ bottom: 16 })
              Text('暂无美食数据')
                .fontSize(14)
                .fontColor('#999999')
              Text('请配置高德API Key以获取真实数据')
                .fontSize(12)
                .fontColor('#CCCCCC')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          }
        }
        .tabBar('美食')
      }
      .barMode(BarMode.Fixed)
      .onChange((index: number) => {
        this.currentTabIndex = index
      })
      .layoutWeight(1)

      // 底部操作栏
      Row() {
        Button('发布攻略')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .layoutWeight(1)
          .height(48)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/StrategyEditPage',
              params: {
                cityId: this.cityId,
                cityName: this.cityName,
                isEdit: false
              }
            })
          })

        Button('上传图片')
          .fontSize(16)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .layoutWeight(1)
          .height(48)
          .margin({ left: 12 })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/PhotoUploadPage',
              params: {
                cityId: this.cityId,
                cityName: this.cityName
              }
            })
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
