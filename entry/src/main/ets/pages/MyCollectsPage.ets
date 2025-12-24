import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { Strategy } from '../models/Strategy'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'

/**
 * 我的收藏页
 */
@Entry
@Component
struct MyCollectsPage {
  @State collectedStrategies: Strategy[] = []
  @State isLoading: boolean = true
  @State currentUserId: string = ''

  async aboutToAppear() {
    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    await this.loadCollectedStrategies()
  }

  async loadCollectedStrategies() {
    try {
      this.collectedStrategies = await RdbUtil.queryCollectedStrategies(this.currentUserId)
      this.isLoading = false
    } catch (err) {
      console.error('加载收藏列表失败:', err)
      this.isLoading = false
    }
  }

  hasData(): boolean {
    return this.collectedStrategies.length > 0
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

        Text('我的收藏')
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
        List({ space: 12 }) {
          ForEach(this.collectedStrategies, (strategy: Strategy) => {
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
                  Text(strategy.cityName || '未知城市')
                    .fontSize(12)
                    .fontColor('#FF6B35')
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .backgroundColor('rgba(255,107,53,0.1)')
                    .borderRadius(4)

                  Blank()

                  Text(strategy.username || '匿名用户')
                    .fontSize(12)
                    .fontColor('#999999')

                  Row() {
                    Text('❤️').fontSize(20)
                      .width(16)
                      .height(16)
                      .margin({ left: 12, right: 4 })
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
        .layoutWeight(1)
        .padding(16)
      } else {
        EmptyView({ message: '还没有收藏任何攻略' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
