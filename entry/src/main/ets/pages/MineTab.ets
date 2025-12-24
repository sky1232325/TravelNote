import router from '@ohos.router'
import PreferencesUtil from '../utils/PreferencesUtil'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'

/**
 * 我的Tab - 个人中心
 */
@Component
export struct MineTab {
  @State username: string = ''
  @State userId: string = ''
  @State strategyCount: number = 0
  @State photoCount: number = 0
  @State footprintCount: number = 0
  @State loading: boolean = true

  async aboutToAppear() {
    const loginState = await PreferencesUtil.getLoginState()
    this.username = loginState.username
    this.userId = loginState.userId

    if (this.userId) {
      await this.loadStats(this.userId)
    }
  }

  async loadStats(userId: string) {
    this.loading = true
    try {
      const strategyCnt = await RdbUtil.countUserStrategies(userId)
      const photoCnt = await RdbUtil.countUserPhotos(userId)
      const footprintCnt = await RdbUtil.countUserFootprints(userId)
      this.strategyCount = strategyCnt
      this.photoCount = photoCnt
      this.footprintCount = footprintCnt
    } catch (err) {
      console.error('加载用户统计失败:', err)
    } finally {
      this.loading = false
    }
  }

  // 退出登录
  async handleLogout() {
    try {
      await PreferencesUtil.clearLoginState()
      promptAction.showToast({ message: '已退出登录' })
      
      // 跳转到登录页
      router.replaceUrl({
        url: 'pages/LoginPage'
      })
    } catch (err) {
      console.error('退出登录失败:', err)
      promptAction.showToast({ message: '退出失败' })
    }
  }

  build() {
    Scroll() {
      Column() {
        // 用户信息卡片
        Column() {
          Row() {
            Text('📱')
              .width(64)
              .height(64)
              .borderRadius(32)
              .margin({ right: 16 })

            Column({ space: 8 }) {
              Text(this.username)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              
              Text('ID: ' + this.userId.substring(0, 8))
                .fontSize(12)
                .fontColor('#999999')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .onClick(() => {
            // TODO: 跳转到个人资料页
            router.pushUrl({
              url: 'pages/ProfilePage'
            })
          })
        }
        .width('100%')
        .padding(16)

        // 我的内容统计
        Row() {
          Column({ space: 8 }) {
            Text(this.loading ? '-' : this.strategyCount.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('攻略')
              .fontSize(14)
              .fontColor('#666666')
          }
          .layoutWeight(1)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/MyStrategiesPage'
            })
          })

          Divider()
            .vertical(true)
            .height(40)
            .width(1)
            .color('#E5E5E5')

          Column({ space: 8 }) {
            Text(this.loading ? '-' : this.photoCount.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('图片')
              .fontSize(14)
              .fontColor('#666666')
          }
          .layoutWeight(1)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/MyPhotosPage'
            })
          })

          Divider()
            .vertical(true)
            .height(40)
            .width(1)
            .color('#E5E5E5')

          Column({ space: 8 }) {
            Text(this.loading ? '-' : this.footprintCount.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
            Text('足迹')
              .fontSize(14)
              .fontColor('#666666')
          }
          .layoutWeight(1)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/FootPrintPage'
            })
          })
        }
        .width('90%')
        .height(100)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ bottom: 16, left: 16, right: 16 })

        // 功能菜单
        Column({ space: 1 }) {
          // 我的足迹
          Row() {
            Text('📍').fontSize(20)
              .width(24)
              .height(24)
              .margin({ right: 12 })
            
            Text('我的足迹')
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .height(56)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/FootPrintPage'
            })
          })

          // 我的点赞
          Row() {
            Text('❤️').fontSize(20)
              .width(24)
              .height(24)
              .margin({ right: 12 })
            
            Text('我的点赞')
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .height(56)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/MyLikesPage'
            })
          })

          // 我的收藏
          Row() {
            Text('📁').fontSize(20)
              .width(24)
              .height(24)
              .margin({ right: 12 })
            
            Text('我的收藏')
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .height(56)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/MyCollectsPage'
            })
          })
        }
        .width('90%')
        .borderRadius(12)
        .margin({ bottom: 16, left: 16, right: 16 })

        // 设置
        Column({ space: 1 }) {
          Row() {
            Text('⚙️').fontSize(20)
              .width(24)
              .height(24)
              .margin({ right: 12 })
            
            Text('设置')
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .height(56)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/SettingsPage'
            })
          })
        }
        .width('90%')
        .borderRadius(12)
        .margin({ bottom: 16, left: 16, right: 16 })

        // 退出登录按钮
        Button('退出登录')
          .width('90%')
          .height(48)
          .fontSize(16)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .borderRadius(8)
          .margin({ bottom: 32, left: 16, right: 16 })
          .onClick(() => {
            this.handleLogout()
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .scrollBar(BarState.Off)
  }
}
