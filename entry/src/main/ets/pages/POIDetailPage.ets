import { POI } from '../models/POI'
import { AmapService } from '../services/AmapService'
import router from '@ohos.router'
import PreferencesUtil from '../utils/PreferencesUtil'
import { ApiConfig } from '../config/ApiConfig'

/**
 * POI 详情页
 */
@Entry
@Component
struct POIDetailPage {
  @State poiId: string = ''
  @State poi: POI | null = null
  @State isFavorite: boolean = false
  @State loading: boolean = true

  async aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    this.poiId = params['poiId'] as string
    this.loading = true
    try {
      this.poi = await AmapService.getPOIDetail(this.poiId)
      // 检查是否已收藏
      try {
        this.isFavorite = await PreferencesUtil.isFavoritePOI(this.poiId)
      } catch (e) {
        console.warn('检查收藏状态出错', e)
      }
    } catch (err) {
      console.error('加载POI详情失败:', err)
    } finally {
      this.loading = false
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('←').fontSize(20).width(24).height(24).onClick(() => router.back())
        Text('POI详情').fontSize(18).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
      }
      .width('100%').height(56).padding({ left: 16, right: 16 }).backgroundColor('#FFF')

      // 内容区
      if (this.loading) {
        Column() {
          Text('🔄').fontSize(48).margin({ bottom: 16 })
          Text('正在加载...').fontSize(14).fontColor('#999999')
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else if (this.poi) {
        Column() {
          // 图片
          if (this.poi.photos && this.poi.photos.length > 0) {
            Image(this.poi.photos[0]).width('100%').height(200).borderRadius(8).objectFit(ImageFit.Cover)
          } else {
            Text('🏞️').width('100%').height(200).fontSize(40).textAlign(TextAlign.Center).backgroundColor('#F5F5F5')
          }

          // 名称
          Row() {
            Text(this.poi.name).fontSize(22).fontWeight(FontWeight.Bold).fontColor('#222')
              .margin({ top: 16 })
            // 收藏按钮
            Button(this.isFavorite ? '已收藏' : '收藏')
              .fontSize(12)
              .height(28)
              .margin({ left: 12, top: 16 })
              .backgroundColor(this.isFavorite ? '#FF6B35' : '#F5F5F5')
              .fontColor(this.isFavorite ? '#FFF' : '#333')
              .borderRadius(14)
              .onClick(async () => {
                try {
                  if (this.isFavorite) {
                    await PreferencesUtil.removeFavoritePOI(this.poiId)
                    this.isFavorite = false
                  } else {
                    await PreferencesUtil.addFavoritePOI(this.poiId)
                    this.isFavorite = true
                  }
                } catch (e) {
                  console.error('切换收藏失败', e)
                }
              })
            // 分享按钮（占位）
            Button('分享')
              .fontSize(12)
              .height(28)
              .margin({ left: 8, top: 16 })
              .backgroundColor('#4A90E2')
              .fontColor('#FFF')
              .borderRadius(14)
              .onClick(() => {
                console.info('分享：', this.poi?.name, this.poi?.address)
              })
          }
          // 地址
          if (this.poi.address) {
            Text('📍' + this.poi.address).fontSize(14).fontColor('#666').margin({ top: 8 })
          }
          // 电话
          if (this.poi.tel) {
            Text('☎️ ' + this.poi.tel).fontSize(14).fontColor('#666').margin({ top: 4 })
          }
          // 营业时间
          if (this.poi.openTime) {
            Text('🕒 ' + this.poi.openTime).fontSize(14).fontColor('#666').margin({ top: 4 })
          }
          // 评分
          if (this.poi.rating && this.poi.rating > 0) {
            Row() {
              Text('⭐').fontSize(16).fontColor('#FFD700')
              Text(this.poi.rating.toFixed(1)).fontSize(14).fontColor('#FFD700').margin({ left: 4 })
            }.margin({ top: 4 })
          }
          // 简介
          if (this.poi.introduction) {
            Text(this.poi.introduction).fontSize(14).fontColor('#444').margin({ top: 12 })
          }
          // 标签
          if (this.poi.tags && this.poi.tags.length > 0) {
            Row() {
              ForEach(this.poi.tags, (tag: string) => Text(tag).fontSize(12).fontColor('#FFF').backgroundColor('#4A90E2').padding({ left: 8, right: 8, top: 2, bottom: 2 }).borderRadius(12).margin({ right: 8 }))
            }.margin({ top: 12 })
          }
          // 地图展示
          if (this.poi && this.poi.location) {
            let loc = this.poi.location.split(',')
            let lng = loc[0] || ''
            let lat = loc[1] || ''
            // 使用 ApiConfig 中的 key，大小参数按屏幕适配
            let staticMapUrl = `https://restapi.amap.com/v3/staticmap?location=${lng},${lat}&zoom=15&size=600*300&markers=mid,,A:${lng},${lat}&key=${ApiConfig.AMAP_KEY}`
            Image(staticMapUrl)
              .width('100%')
              .height(180)
              .margin({ top: 16, bottom: 8 })
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
            Button('导航到此地')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('#4A90E2')
              .width('100%')
              .height(44)
              .borderRadius(8)
              .onClick(() => {
                // 跳转高德地图App
                let url = `androidamap://route?sourceApplication=TravelNote&dlat=${lat}&dlon=${lng}&dname=${this.poi?.name}&dev=0&t=0`;
                router.pushUrl({ url })
              })
              .margin({ top: 8 })
          }
        }.width('100%').padding(16)
      } else {
        Text('未找到POI信息').fontSize(16).fontColor('#999').width('100%').height('100%').textAlign(TextAlign.Center)
      }
    }.width('100%').height('100%').backgroundColor('#FAFAFA')
  }
}

export default POIDetailPage;
