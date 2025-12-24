import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { FootPrint } from '../models/FootPrint'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'

/**
 * 我的足迹页
 */
@Entry
@Component
struct FootPrintPage {
  @State footprints: FootPrint[] = []
  @State groupedFootprints: Map<string, FootPrint[]> = new Map()
  @State isLoading: boolean = true
  @State currentUserId: string = ''

  async aboutToAppear() {
    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    await this.loadFootprints()
  }

  async loadFootprints() {
    try {
      this.footprints = await RdbUtil.queryUserFootprints(this.currentUserId)
      this.groupByProvince()
      this.isLoading = false
    } catch (err) {
      console.error('加载足迹失败:', err)
      this.isLoading = false
    }
  }

  // 按省份分组
  groupByProvince() {
    this.groupedFootprints.clear()
    this.footprints.forEach(footprint => {
      if (!this.groupedFootprints.has(footprint.provinceName)) {
        this.groupedFootprints.set(footprint.provinceName, [])
      }
      this.groupedFootprints.get(footprint.provinceName)?.push(footprint)
    })

    // 对每个省份内的城市按攻略数量排序
    this.groupedFootprints.forEach((cities) => {
      cities.sort((a, b) => b.strategyCount - a.strategyCount)
    })
  }

  hasData(): boolean {
    return this.footprints.length > 0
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

        Text('我的足迹')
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

      if (this.isLoading) {
        LoadingView({ message: '加载中...' })
      } else if (this.hasData()) {
        // 统计信息
        Row() {
          Column() {
            Text(this.groupedFootprints.size.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('省份')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          Column() {
            Text(this.footprints.length.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('城市')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          Column() {
            Text(this.footprints.reduce((sum, fp) => sum + fp.strategyCount, 0).toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('攻略')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          Column() {
            Text(this.footprints.reduce((sum, fp) => sum + fp.photoCount, 0).toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('图片')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .margin({ bottom: 12 })

        // 足迹列表
        List({ space: 12 }) {
          ForEach(Array.from(this.groupedFootprints.keys()), (provinceName: string) => {
            ListItemGroup() {
              ForEach(this.groupedFootprints.get(provinceName), (footprint: FootPrint) => {
                ListItem() {
                  Row() {
                    Text('📱')
                      .width(40)
                      .height(40)
                      .borderRadius(8)
                      .margin({ right: 12 })

                    Column({ space: 4 }) {
                      Text(footprint.cityName)
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#333333')

                      Row({ space: 16 }) {
                        Row({ space: 4 }) {
                          // 用红旗图标表示攻略数量
                          ForEach(Array(Math.min(footprint.strategyCount, 5)).fill(0), () => {
                            Text('🚩')
                              .fontSize(12)
                          })
                          if (footprint.strategyCount > 5) {
                            Text(`+${footprint.strategyCount - 5}`)
                              .fontSize(12)
                              .fontColor('#FF6B35')
                          }
                        }

                        if (footprint.photoCount > 0) {
                          Row({ space: 4 }) {
                            Text('📷').fontSize(20)
                              .width(14)
                              .height(14)
                            Text(footprint.photoCount.toString())
                              .fontSize(12)
                              .fontColor('#999999')
                          }
                        }
                      }
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    Text('→').fontSize(20)
                      .width(20)
                      .height(20)
                  }
                  .width('100%')
                  .height(64)
                  .padding({ left: 16, right: 16 })
                  .backgroundColor(Color.White)
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/CityDetailPage',
                    params: {
                      cityId: footprint.cityId,
                      cityName: footprint.cityName
                    }
                  })
                })
              })
            }
            .divider({ strokeWidth: 1, color: '#F5F5F5' })
          }, (provinceName: string) => provinceName)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
      } else {
        EmptyView({ message: '暂无足迹，现在就出发吧~' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
