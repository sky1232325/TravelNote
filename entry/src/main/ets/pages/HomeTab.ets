import PreferencesUtil from '../utils/PreferencesUtil'
import RdbUtil from '../utils/RdbUtil'
import { Province } from '../models/Province'
import { Strategy } from '../models/Strategy'
import router from '@ohos.router'
import { AIDialog } from '../components/AIDialog'

interface ShortcutItem {
  icon: string
  title: string
  target: string
}

/**
 * 主页Tab - 首页内容
 */
@Component
export struct HomeTab {
  @State currentUsername: string = ''
  @State hotProvinces: Province[] = []
  @State hotStrategies: Strategy[] = []
  aiDialogController: CustomDialogController | null = null
  private readonly accent: string = '#FF6B35'
  private readonly deep: string = '#0F172A'
  private readonly textMuted: string = '#8A8FA6'
  private readonly cardBg: string = '#FFFFFF'

  private getShortcuts(): ShortcutItem[] {
    return [
      { icon: '🧭', title: '我的足迹', target: 'pages/FootPrintPage' },
      { icon: '❤️', title: '我的点赞', target: 'pages/MyLikesPage' },
      { icon: '📁', title: '我的收藏', target: 'pages/MyCollectsPage' },
      { icon: '⚙️', title: '设置', target: 'pages/SettingsPage' }
    ]
  }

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
      Column({ space: 18 }) {
        // 顶部沉浸式区域
        Column({ space: 18 }) {
          Row() {
            Column({ space: 6 }) {
              Text('Hello, ' + (this.currentUsername || '旅行者'))
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .fontFamily('HarmonyOS Sans')
              Text('用一张卡片开启今天的灵感')
                .fontSize(14)
                .fontColor('rgba(255,255,255,0.75)')
                .fontFamily('HarmonyOS Sans')
            }
            .layoutWeight(1)

            Text('✈️')
              .fontSize(26)
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor('rgba(255,255,255,0.1)')
              .borderRadius(14)
          }
          .alignItems(VerticalAlign.Center)

          // 搜索&入口
          Column({ space: 12 }) {
            Row() {
              Text('🔍')
                .fontSize(18)
                .margin({ left: 12, right: 10 })
              Text('目的地 / 景点 / 攻略')
                .fontSize(14)
                .fontColor(this.textMuted)
                .layoutWeight(1)
              Button('去搜索')
                .type(ButtonType.Capsule)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .backgroundColor('#FFFFFF')
                .fontColor(this.deep)
                .height(32)
                .width(78)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/SearchPage' })
                })
            }
            .height(50)
            .backgroundColor('#151F3D')
            .borderRadius(18)
            .onClick(() => {
              router.pushUrl({ url: 'pages/SearchPage' })
            })

            Row({ space: 12 }) {
              Button({ type: ButtonType.Capsule, stateEffect: true }) {
                Row({ space: 6 }) {
                  Text('🤖').fontSize(18)
                  Text('向 MiMo 提问')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Color.White)
                    .fontFamily('HarmonyOS Sans')
                }
                .justifyContent(FlexAlign.Center)
              }
              .height(46)
              .layoutWeight(1)
              .backgroundColor(this.accent)
              .onClick(() => this.openAIDialog())

              Button('城市列表')
                .type(ButtonType.Capsule)
                .height(46)
                .width(110)
                .fontSize(14)
                .backgroundColor('#1E2B52')
                .fontColor('#E8ECFF')
                .onClick(() => {
                  router.pushUrl({ url: 'pages/ProvinceListPage' })
                })
            }
          }
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 20, bottom: 24 })
        .backgroundColor(this.deep)
        .borderRadius({ bottomLeft: 24, bottomRight: 24 })

        // 热门目的地
        Column({ space: 12 }) {
          Row() {
            Text('精选目的地')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111827')
              .fontFamily('HarmonyOS Sans')
            Blank()
            Text('查看全部')
              .fontSize(13)
              .fontColor(this.accent)
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                router.pushUrl({ url: 'pages/ProvinceListPage' })
              })
          }
          .width('100%')

          Grid() {
            ForEach(this.hotProvinces, (province: Province) => {
              GridItem() {
                Column({ space: 6 }) {
                  Row() {
                    Text(province.provinceId === 'p90' ? '🌍' : '🧭')
                      .fontSize(22)
                      .padding(10)
                      .backgroundColor('#F2F4FA')
                      .borderRadius(14)
                    Blank()
                    Text('立即探索')
                      .fontSize(12)
                      .fontColor(this.textMuted)
                  }
                  .width('100%')

                  Text(province.provinceName)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1F2937')
                    .fontFamily('HarmonyOS Sans')
                  Text(province.provinceId === 'p90' ? '全球目的地精选' : '热门城市速览')
                    .fontSize(12)
                    .fontColor(this.textMuted)
                }
                .padding(14)
                .backgroundColor(this.cardBg)
                .borderRadius(14)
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
          .columnsTemplate('1fr 1fr')
          .rowsGap(12)
          .columnsGap(12)
          .width('100%')
        }
        .padding({ left: 18, right: 18, top: 12, bottom: 12 })

        // 热门攻略
        Column({ space: 12 }) {
          Row() {
            Text('热门攻略')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111827')
              .fontFamily('HarmonyOS Sans')
            Blank()
            Text('搜索更多')
              .fontSize(13)
              .fontColor(this.accent)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SearchPage' })
              })
          }
          .width('100%')

          if (this.hotStrategies.length === 0) {
            Column() {
              Text('暂无热门攻略，去社区发现灵感')
                .fontSize(14)
                .fontColor(this.textMuted)
            }
            .padding(16)
            .backgroundColor(this.cardBg)
            .borderRadius(14)
          } else {
            Column({ space: 10 }) {
              ForEach(this.hotStrategies, (s: Strategy) => {
                Column({ space: 8 }) {
                  Row() {
                    Text(s.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#111827')
                      .fontFamily('HarmonyOS Sans')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Blank()
                    Row({ space: 8 }) {
                      Text('❤️ ' + s.likeCount.toString())
                        .fontSize(12)
                        .fontColor(this.textMuted)
                      Text('⭐ ' + (s.collectCount || 0).toString())
                        .fontSize(12)
                        .fontColor(this.textMuted)
                    }
                  }

                  Text(s.content)
                    .fontSize(14)
                    .fontColor('#374151')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row() {
                    Text('📍 ' + (s.cityName || ''))
                      .fontSize(12)
                      .fontColor(this.textMuted)
                    Blank()
                    Text(new Date(s.createTime).toLocaleDateString())
                      .fontSize(12)
                      .fontColor('#B0B5C6')
                  }
                }
                .padding(14)
                .backgroundColor(this.cardBg)
                .borderRadius(14)
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/StrategyDetailPage',
                    params: { strategyId: s.strategyId }
                  })
                })
              })
            }
          }
        }
        .padding({ left: 18, right: 18, top: 8, bottom: 12 })

        // 快速入口
        Column({ space: 12 }) {
          Text('快速入口')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111827')
            .fontFamily('HarmonyOS Sans')

          Grid() {
            ForEach(this.getShortcuts(), (item: ShortcutItem) => {
              GridItem() {
                Column({ space: 8 }) {
                  Text(item.icon)
                    .fontSize(20)
                    .padding(10)
                    .backgroundColor('#F2F4FA')
                    .borderRadius(12)
                  Text(item.title)
                    .fontSize(14)
                    .fontColor('#1F2937')
                    .fontFamily('HarmonyOS Sans')
                }
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  router.pushUrl({ url: item.target })
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsGap(18)
          .columnsGap(12)
          .width('100%')
        }
        .padding({ left: 18, right: 18, bottom: 24 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF1F7')
    .scrollBar(BarState.Off)
  }
}
