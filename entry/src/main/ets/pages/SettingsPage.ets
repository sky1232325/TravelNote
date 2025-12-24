import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import PreferencesUtil from '../utils/PreferencesUtil'
import { CommonDialog } from '../components/CommonDialog'

/**
 * 设置页
 */
@Entry
@Component
struct SettingsPage {
  @State username: string = ''
  dialogController: CustomDialogController | null = null

  async aboutToAppear() {
    const loginState = await PreferencesUtil.getLoginState()
    this.username = loginState.username
  }

  // 清除缓存
  async clearCache() {
    this.dialogController = new CustomDialogController({
      builder: CommonDialog({
        title: '清除缓存',
        message: '确定要清除所有缓存吗？',
        showCancel: true,
        onConfirm: () => {
          promptAction.showToast({ message: '缓存已清除' })
        }
      }),
      autoCancel: true
    })
    this.dialogController.open()
  }

  // 退出登录
  async handleLogout() {
    this.dialogController = new CustomDialogController({
      builder: CommonDialog({
        title: '退出登录',
        message: '确定要退出登录吗？',
        showCancel: true,
        onConfirm: async () => {
          try {
            await PreferencesUtil.clearLoginState()
            promptAction.showToast({ message: '已退出登录' })
            router.replaceUrl({
              url: 'pages/LoginPage'
            })
          } catch (err) {
            console.error('退出登录失败:', err)
            promptAction.showToast({ message: '退出失败' })
          }
        }
      }),
      autoCancel: true
    })
    this.dialogController.open()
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

        Text('设置')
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

      Scroll() {
        Column({ space: 12 }) {
          // 账号管理
          Column({ space: 1 }) {
            Row() {
              Text('账号管理')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#999999')
            }
            .width('100%')
            .padding({ left: 16, top: 12, bottom: 8 })

            Row() {
              Text('当前账号')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text(this.username)
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)

            Row() {
              Text('修改密码')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              promptAction.showToast({ message: '功能开发中' })
            })
          }

          // 隐私设置
          Column({ space: 1 }) {
            Row() {
              Text('隐私设置')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#999999')
            }
            .width('100%')
            .padding({ left: 16, top: 12, bottom: 8 })

            Row() {
              Text('攻略公开范围')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text('所有人可见')
                .fontSize(16)
                .fontColor('#999999')
                .margin({ right: 8 })

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              promptAction.showToast({ message: '功能开发中' })
            })

            Row() {
              Text('图片公开范围')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text('所有人可见')
                .fontSize(16)
                .fontColor('#999999')
                .margin({ right: 8 })

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              promptAction.showToast({ message: '功能开发中' })
            })
          }

          // 其他设置
          Column({ space: 1 }) {
            Row() {
              Text('其他')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#999999')
            }
            .width('100%')
            .padding({ left: 16, top: 12, bottom: 8 })

            Row() {
              Text('清除缓存')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text('约0MB')
                .fontSize(16)
                .fontColor('#999999')
                .margin({ right: 8 })

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              this.clearCache()
            })

            Row() {
              Text('关于我们')
                .fontSize(16)
                .fontColor('#333333')

              Blank()

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              promptAction.showToast({ message: 'TravelNote v1.0.0' })
            })
          }

          // 退出登录
          Button('退出登录')
            .fontSize(16)
            .fontColor('#FF0000')
            .backgroundColor(Color.White)
            .width('100%')
            .height(56)
            .margin({ top: 20 })
            .onClick(() => {
              this.handleLogout()
            })
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
