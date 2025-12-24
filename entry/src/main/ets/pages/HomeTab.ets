import PreferencesUtil from '../utils/PreferencesUtil'
import RdbUtil from '../utils/RdbUtil'
import { Province } from '../models/Province'
import { Strategy } from '../models/Strategy'
import router from '@ohos.router'
import { AIDialog } from '../components/AIDialog'

/**
 * 主页Tab - 首页内容
 */
@Component
export struct HomeTab {
  @State currentUsername: string = ''
  @State hotProvinces: Province[] = []
  @State hotStrategies: Strategy[] = []
  aiDialogController: CustomDialogController | null = null

  aboutToDisappear(): void {
    // 清理对话框控制器
    if (this.aiDialogController) {
      this.aiDialogController = null;
    }
  }

  /**
   * 打开AI对话框
   */
  openAIDialog(): void {
    try {
      this.aiDialogController = new CustomDialogController({
        builder: AIDialog(),
        autoCancel: true,
        alignment: DialogAlignment.Bottom,
        customStyle: true
      });
      
      this.aiDialogController.open();
    } catch (error) {
      console.error('打开AI对话框失败:', error);
    }
  }

  async aboutToAppear() {
    // 获取当前用户信息
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUsername = loginState.username

    // 加载热门省份（这里先加载部分省份作为热门推荐）
    this.loadHotProvinces()
    this.loadHotStrategies()
  }

  async loadHotProvinces() {
    try {
      const allProvinces = await RdbUtil.queryAllProvinces()
      const international = allProvinces.find((p: Province) => p.provinceId === 'p90')
      // 取前5个国内 + 1 个国际目的地作为推荐
      const domesticTop = allProvinces.filter((p: Province) => p.provinceId !== 'p90').slice(0, 5)
      this.hotProvinces = international ? domesticTop.concat([international]) : domesticTop
    } catch (err) {
      console.error('加载热门省份失败:', err)
    }
  }

  async loadHotStrategies() {
    try {
      this.hotStrategies = await RdbUtil.queryHotStrategies(5)
    } catch (err) {
      console.error('加载热门攻略失败:', err)
    }
  }

  build() {
    Scroll() {
      Column() {
        // 顶部问候
        Row() {
          Column({ space: 4 }) {
            Text(`你好，${this.currentUsername}`)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
            Text('开启你的旅行记录')
              .fontSize(14)
              .fontColor('#999999')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('🔍').fontSize(20)
            .width(28)
            .height(28)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/SearchPage'
              })
            })
        }
        .width('100%')
        .padding(16)

        // 搜索框
        Row() {
          Text('🔍').fontSize(20)
            .width(20)
            .height(20)
            .margin({ left: 12, right: 8 })

          Text('搜索省份、城市或攻略')
            .fontSize(14)
            .fontColor('#999999')
            .layoutWeight(1)
        }
        .width('90%')
        .height(44)
        .backgroundColor(Color.White)
        .borderRadius(22)
        .margin({ bottom: 16 })
        .onClick(() => {
          router.pushUrl({
            url: 'pages/SearchPage'
          })
        })

        // AI助手按钮
        Row() {
          Button({ type: ButtonType.Capsule, stateEffect: true }) {
            Row({ space: 10 }) {
              Text('🤖')
                .fontSize(20)
              Text('MiMo AI助手')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(Color.White)
            }
            .width('100%')
            .height(44)
            .justifyContent(FlexAlign.Center)
          }
          .width('90%')
          .height(48)
          .backgroundColor('#007AFF')
          .onClick(() => this.openAIDialog())
        }
        .width('100%')
        .margin({ bottom: 16 })
        .justifyContent(FlexAlign.Center)

        // 热门目的地
        Column() {
          Row() {
            Text('热门目的地')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
            
            Blank()
            
            Text('更多 >')
              .fontSize(14)
              .fontColor('#FF6B35')
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/ProvinceListPage'
                })
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 12 })

          // 热门省份网格
          Grid() {
            ForEach(this.hotProvinces, (province: Province) => {
              GridItem() {
                Column() {
                  Text(province.provinceId === 'p90' ? '🌍' : '🧭')
                    .width(60)
                    .height(60)
                    .borderRadius(30)
                    .margin({ bottom: 8 })
                  
                  Text(province.provinceName)
                    .fontSize(14)
                    .fontColor('#333333')
                }
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/CityListPage',
                    params: {
                      provinceId: province.provinceId,
                      provinceName: province.provinceName
                    }
                  })
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr')
          .rowsGap(16)
          .columnsGap(16)
          .width('100%')
          .height(200)
          .padding({ left: 16, right: 16 })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding({ top: 12, bottom: 16 })
        .margin({ bottom: 16, left: 16, right: 16 })

        // 热门攻略
        Column() {
          Row() {
            Text('热门攻略')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')

            Blank()

            Text('更多 >')
              .fontSize(14)
              .fontColor('#FF6B35')
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage' })
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 12 })

          if (this.hotStrategies.length === 0) {
            Text('暂无热门攻略，去社区看看吧')
              .fontSize(14)
              .fontColor('#999999')
              .padding(16)
          } else {
            Column({ space: 12 }) {
              ForEach(this.hotStrategies, (s: Strategy) => {
                Column() {
                  Row() {
                    Text(s.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    
                    Blank()
                    
                    Row({ space: 6 }) {
                      Text('❤️').fontSize(13)
                      Text(s.likeCount.toString())
                        .fontSize(12)
                        .fontColor('#999999')
                      Text('⭐').fontSize(13)
                      Text((s.collectCount || 0).toString())
                        .fontSize(12)
                        .fontColor('#999999')
                    }
                  }
                  .width('100%')
                  
                  Text(s.content)
                    .fontSize(14)
                    .fontColor('#666666')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 6, bottom: 8 })

                  Row() {
                    Text('📍 ' + (s.cityName || ''))
                      .fontSize(12)
                      .fontColor('#999999')
                    Blank()
                    Text(new Date(s.createTime).toLocaleDateString())
                      .fontSize(12)
                      .fontColor('#BBBBBB')
                  }
                  .width('100%')
                }
                .padding(14)
                .backgroundColor(Color.White)
                .borderRadius(10)
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/StrategyDetailPage',
                    params: { strategyId: s.strategyId }
                  })
                })
              })
            }
            .padding({ left: 16, right: 16, bottom: 16 })
          }
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding({ top: 12, bottom: 12 })
        .margin({ bottom: 16, left: 16, right: 16 })

        // 快速入口
        Column() {
          Text('快速入口')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 12 })

          Grid() {
            GridItem() {
              Column() {
                Text('📍').fontSize(20)
                  .width(32)
                  .height(32)
                  .margin({ bottom: 8 })
                Text('我的足迹')
                  .fontSize(14)
                  .fontColor('#333333')
              }
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/FootPrintPage'
                })
              })
            }

            GridItem() {
              Column() {
                Text('❤️').fontSize(20)
                  .width(32)
                  .height(32)
                  .margin({ bottom: 8 })
                Text('我的点赞')
                  .fontSize(14)
                  .fontColor('#333333')
              }
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/MyLikesPage'
                })
              })
            }

            GridItem() {
              Column() {
                Text('📁').fontSize(20)
                  .width(32)
                  .height(32)
                  .margin({ bottom: 8 })
                Text('我的收藏')
                  .fontSize(14)
                  .fontColor('#333333')
              }
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/MyCollectsPage'
                })
              })
            }

            GridItem() {
              Column() {
                Text('⚙️').fontSize(20)
                  .width(32)
                  .height(32)
                  .margin({ bottom: 8 })
                Text('设置')
                  .fontSize(14)
                  .fontColor('#333333')
              }
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/SettingsPage'
                })
              })
            }
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsGap(20)
          .columnsGap(8)
          .width('100%')
          .height(100)
          .padding({ left: 16, right: 16 })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding({ top: 12, bottom: 16 })
        .margin({ bottom: 16, left: 16, right: 16 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .scrollBar(BarState.Off)
  }
}
