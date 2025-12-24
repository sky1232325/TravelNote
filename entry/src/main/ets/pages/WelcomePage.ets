import router from '@ohos.router'
import PreferencesUtil from '../utils/PreferencesUtil'
import RdbUtil from '../utils/RdbUtil'

/**
 * 欢迎页
 */
@Entry
@Component
struct WelcomePage {
  async aboutToAppear() {
    // 初始化数据库和偏好设置
    try {
      console.info('WelcomePage: 开始初始化数据库...')
      await RdbUtil.initDB(getContext(this))
      console.info('WelcomePage: 数据库初始化成功')
      
      console.info('WelcomePage: 开始初始化偏好设置...')
      await PreferencesUtil.init(getContext(this))
      console.info('WelcomePage: 偏好设置初始化成功')
      
      // 检查登录状态
      const loginState = await PreferencesUtil.getLoginState()
      console.info('WelcomePage: 登录状态=' + loginState.isLogin)
      
      // 如果已登录，直接跳转到主页
      if (loginState.isLogin) {
        setTimeout(() => {
          router.replaceUrl({
            url: 'pages/MainPage'
          })
        }, 1000)
      }
    } catch (err) {
      console.error('WelcomePage: 初始化失败:', err)
      // 失败也继续显示欢迎页
    }
  }

  build() {
    Column() {
      // Logo区域
      Column() {
          Text('✈️')
            .fontSize(80)
            .margin({ bottom: 24 })
            .borderRadius(20)

          Text('TravelNote')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
            .margin({ bottom: 12 })

          Text('记录每一段精彩旅程')
            .fontSize(16)
            .fontColor('#666666')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

        // 按钮区域
        Column({ space: 16 }) {
          Button('登录')
            .width('80%')
            .height(50)
            .fontSize(18)
            .fontColor(Color.White)
            .backgroundColor('#FF6B35')
            .borderRadius(25)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/LoginPage'
              })
            })

          Button('注册')
            .width('80%')
            .height(50)
            .fontSize(18)
            .fontColor('#FF6B35')
            .backgroundColor(Color.White)
            .border({ width: 2, color: '#FF6B35' })
            .borderRadius(25)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/RegisterPage'
              })
            })
        }
        .width('100%')
        .padding({ bottom: 60 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .justifyContent(FlexAlign.Center)
  }
}
