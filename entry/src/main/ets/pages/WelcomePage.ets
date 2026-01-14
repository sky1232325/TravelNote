import router from '@ohos.router'
import PreferencesUtil from '../utils/PreferencesUtil'
import RdbUtil from '../utils/RdbUtil'
import { seedDemoData } from '../utils/DemoDataSeeder'

/**
 * 欢迎页
 */
@Entry
@Component
struct WelcomePage {
  private readonly primary: string = '#0F172A'
  private readonly accent: string = '#FF6B35'
  private readonly surface: string = '#111C3F'

  async aboutToAppear() {
    // 初始化数据库和偏好设置
    try {
      console.info('WelcomePage: 开始初始化数据库...')
      await RdbUtil.initDB(getContext(this))
      console.info('WelcomePage: 数据库初始化成功')
      
      console.info('WelcomePage: 开始初始化偏好设置...')
      await PreferencesUtil.init(getContext(this))
      console.info('WelcomePage: 偏好设置初始化成功')
      
      // 加载演示数据
      console.info('WelcomePage: 开始加载演示数据...')
      await seedDemoData()
      console.info('WelcomePage: 演示数据加载完成')
      
      // 诊断：检查数据库中的数据
      await this.diagnoseDatabaseData()
      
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

  async diagnoseDatabaseData() {
    try {
      // 使用 RdbUtil 的诊断工具
      await RdbUtil.diagnoseDatabase()
    } catch (err) {
      console.error('数据库诊断失败:', err)
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部渐变块
        Column({ space: 18 }) {
          Text('TravelNote')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .fontFamily('HarmonyOS Sans')
          Text('装进口袋的旅行策划官，收集灵感、规划路线、随时记录。')
            .fontSize(15)
            .fontColor('rgba(255,255,255,0.78)')
            .fontFamily('HarmonyOS Sans')
            .maxLines(2)
          Row({ space: 14 }) {
            Column() {
              Text('980+')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
              Text('城市灵感')
                .fontSize(12)
                .fontColor('rgba(255,255,255,0.7)')
            }
            Column() {
              Text('24h')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
              Text('实时攻略更新')
                .fontSize(12)
                .fontColor('rgba(255,255,255,0.7)')
            }
          }
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 60, bottom: 26 })
        .backgroundColor(this.primary)
        .borderRadius({ bottomLeft: 28, bottomRight: 28 })

        // 内容卡片
        Column({ space: 18 }) {
          Column({ space: 12 }) {
            Row() {
              Text('立即开启旅程')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0B1225')
              Blank()
              Text('AI 加持')
                .fontSize(12)
                .fontColor(this.accent)
                .backgroundColor('rgba(255,107,53,0.12)')
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .borderRadius(12)
            }
            Text('MiMo 为你自动整理灵感、生成路线，让出发更轻松。')
              .fontSize(14)
              .fontColor('#4B5563')
          }
          .padding(18)
          .backgroundColor(Color.White)
          .borderRadius(18)
          .shadow({ radius: 14, color: '#11000000', offsetX: 0, offsetY: 6 })

          Column({ space: 14 }) {
            Button('使用账号登录')
              .type(ButtonType.Capsule)
              .width('100%')
              .height(52)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .backgroundColor(this.accent)
              .borderRadius(26)
              .onClick(() => {
                router.pushUrl({ url: 'pages/LoginPage' })
              })

            Button('创建新账号')
              .type(ButtonType.Capsule)
              .width('100%')
              .height(52)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.accent)
              .backgroundColor('#FFF5EF')
              .borderRadius(26)
              .onClick(() => {
                router.pushUrl({ url: 'pages/RegisterPage' })
              })

            Button('先去逛逛社区')
              .type(ButtonType.Normal)
              .width('100%')
              .height(48)
              .fontSize(15)
              .fontColor('#1F2A44')
              .backgroundColor('#E8ECF5')
              .borderRadius(20)
              .onClick(() => {
                router.replaceUrl({ url: 'pages/MainPage' })
              })
          }
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 20 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#0B1225')
      .justifyContent(FlexAlign.Start)

      // 底部装饰块
      Column()
        .width('70%')
        .height(180)
        .position({ x: '15%', y: '78%' })
        .backgroundColor(this.surface)
        .borderRadius(80)
        .opacity(0.2)
    }
  }
}
