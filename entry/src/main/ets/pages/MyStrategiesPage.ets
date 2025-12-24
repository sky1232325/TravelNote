import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { Strategy } from '../models/Strategy'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'

/**
 * 我的攻略页 - 显示当前用户发布的攻略
 */
@Entry
@Component
struct MyStrategiesPage {
  @State strategies: Strategy[] = []
  @State loading: boolean = true
  @State username: string = ''

  async aboutToAppear() {
    const loginState = await PreferencesUtil.getLoginState()
    this.username = loginState.username
    if (loginState.userId) {
      await this.loadData(loginState.userId)
    }
  }

  async loadData(userId: string) {
    this.loading = true
    try {
      this.strategies = await RdbUtil.queryStrategiesByUserId(userId)
    } catch (err) {
      console.error('加载我的攻略失败:', err)
    } finally {
      this.loading = false
    }
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('←')
          .fontSize(22)
          .fontColor('#333333')
          .onClick(() => router.back())

        Text('我的攻略')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('发布')
          .fontSize(16)
          .fontColor('#FF6B35')
          .onClick(() => {
            router.pushUrl({ url: 'pages/PublishStrategyPage' })
          })
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 12 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      if (this.loading) {
        LoadingView({ message: '加载中...' })
      } else if (this.strategies.length === 0) {
        EmptyView({ message: '还没有发布攻略\n点击右上角发布吧', icon: '📝' })
      } else {
        List({ space: 12 }) {
          ForEach(this.strategies, (s: Strategy) => {
            ListItem() {
              Column() {
                Text(s.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ bottom: 6 })

                Text(s.content)
                  .fontSize(14)
                  .fontColor('#666666')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ bottom: 8 })

                Row() {
                  Text('📍 ' + (s.cityName || ''))
                    .fontSize(12)
                    .fontColor('#999999')

                  Blank()

                  Row({ space: 12 }) {
                    Row({ space: 4 }) {
                      Text('❤️').fontSize(13)
                      Text(s.likeCount.toString())
                        .fontSize(12)
                        .fontColor('#999999')
                    }
                    Row({ space: 4 }) {
                      Text('⭐').fontSize(13)
                      Text((s.collectCount || 0).toString())
                        .fontSize(12)
                        .fontColor('#999999')
                    }
                  }
                }
                .width('100%')
              }
              .padding(14)
              .backgroundColor(Color.White)
              .borderRadius(10)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/StrategyDetailPage',
                params: { strategyId: s.strategyId }
              })
            })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
