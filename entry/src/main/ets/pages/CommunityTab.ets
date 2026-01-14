import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import { Strategy } from '../models/Strategy'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'

/**
 * 社区Tab - 所有用户的攻略广场
 */
@Component
export struct CommunityTab {
  @State strategies: Strategy[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  @Link @Watch('onTabIndexChange') currentTabIndex: number
  private lastTabIndex: number = -1

  async aboutToAppear() {
    console.info('CommunityTab: aboutToAppear')
    await this.loadAllStrategies()
  }

  aboutToDisappear() {
    console.info('CommunityTab: aboutToDisappear')
  }

  // 监听 Tab 切换
  async onTabIndexChange() {
    if (this.currentTabIndex === 1 && this.lastTabIndex !== 1) {
      // 切换到社区Tab时重新加载
      console.info('CommunityTab: 切换到社区Tab，重新加载攻略')
      await this.loadAllStrategies()
    }
    this.lastTabIndex = this.currentTabIndex
  }

  async loadAllStrategies() {
    try {
      this.isLoading = true
      this.strategies = await RdbUtil.queryAllStrategies()
      console.info('社区加载攻略数量:', this.strategies.length)
      this.isLoading = false
    } catch (err) {
      console.error('加载社区攻略失败:', err)
      this.isLoading = false
    }
  }

  async onRefresh() {
    console.info('CommunityTab: 下拉刷新')
    this.refreshing = true
    await this.loadAllStrategies()
    this.refreshing = false
  }

  hasData(): boolean {
    return this.strategies.length > 0
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // 标题栏
        Row() {
          Text('旅行广场')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Color.White)

        if (this.isLoading) {
          LoadingView({ message: '加载中...' })
        } else if (this.hasData()) {
          // 攻略列表 - 添加下拉刷新
          Refresh({ refreshing: $$this.refreshing }) {
            List({ space: 12 }) {
              ForEach(this.strategies, (strategy: Strategy) => {
                ListItem() {
                  Column() {
                    // 标题
                    Text(strategy.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ bottom: 8 })

                    // 内容预览
                    Text(strategy.content)
                      .fontSize(14)
                      .fontColor('#666666')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ bottom: 8 })

                    // 底部信息
                    Row() {
                      Text('📍 ' + strategy.cityName)
                        .fontSize(12)
                        .fontColor('#999999')
                      
                      Blank()
                      
                      Row({ space: 16 }) {
                        Row({ space: 4 }) {
                          Text('❤️')
                            .fontSize(14)
                          Text(strategy.likeCount.toString())
                            .fontSize(12)
                            .fontColor('#999999')
                        }
                        
                        Row({ space: 4 }) {
                          Text('⭐')
                            .fontSize(14)
                          Text(strategy.collectCount.toString())
                            .fontSize(12)
                            .fontColor('#999999')
                        }
                      }
                    }
                    .width('100%')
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
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          }
          .onRefreshing(() => {
            this.onRefresh()
          })
        } else {
          EmptyView({ message: '还没有攻略\n快去发布第一篇吧！', icon: '📝' })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')

      // 悬浮发布按钮
      Button() {
        Row({ space: 8 }) {
          Text('✏️')
            .fontSize(24)
          Text('发布')
            .fontSize(16)
            .fontColor(Color.White)
        }
      }
      .width(100)
      .height(50)
      .backgroundColor('#FF6B35')
      .borderRadius(25)
      .margin({ right: 20, bottom: 20 })
      .shadow({ radius: 10, color: '#33000000', offsetX: 0, offsetY: 4 })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/PublishStrategyPage'
        })
      })
    }
    .width('100%')
    .height('100%')
  }
}


