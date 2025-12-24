import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'

/**
 * 登录页
 */
@Entry
@Component
struct LoginPage {
  @State username: string = ''
  @State password: string = ''
  @State rememberPassword: boolean = false
  @State isLoading: boolean = false

  async aboutToAppear() {
    // 初始化数据库和Preferences
    try {
      await RdbUtil.initDB(getContext(this))
      await PreferencesUtil.init(getContext(this))
      
      // 读取保存的密码
      const savedPassword = await PreferencesUtil.getSavedPassword()
      if (savedPassword) {
        this.password = savedPassword
        this.rememberPassword = true
      }
    } catch (err) {
      console.error('初始化失败:', err)
    }
  }

  // 登录逻辑
  async handleLogin() {
    // 输入校验
    if (!this.username.trim()) {
      promptAction.showToast({ message: '请输入用户名' })
      return
    }
    if (!this.password.trim()) {
      promptAction.showToast({ message: '请输入密码' })
      return
    }

    this.isLoading = true

    try {
      // 验证登录
      const user = await RdbUtil.validateLogin(this.username, this.password)
      
      if (user) {
        // 登录成功
        await PreferencesUtil.saveLoginState(user.userId, user.username)
        
        // 保存密码选项
        if (this.rememberPassword) {
          await PreferencesUtil.saveRememberPassword(true, this.password)
        } else {
          await PreferencesUtil.saveRememberPassword(false)
        }
        
        promptAction.showToast({ message: '登录成功' })
        
        // 跳转到主页
        router.replaceUrl({
          url: 'pages/MainPage'
        })
      } else {
        promptAction.showToast({ message: '用户名或密码错误' })
      }
    } catch (err) {
      console.error('登录失败:', err)
      promptAction.showToast({ message: '登录失败，请重试' })
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 返回按钮
      Row() {
        Text('←').fontSize(20)
          .width(24)
          .height(24)
          .onClick(() => {
            router.back()
          })
      }
      .width('100%')
      .padding({ left: 16, top: 16 })

      // Logo
      Text('📱')
        .width(100)
        .height(100)
        .margin({ top: 60, bottom: 24 })
        .borderRadius(16)

      Text('TravelNote')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
        .margin({ bottom: 48 })

      // 登录表单
      Column({ space: 20 }) {
        // 用户名输入框
        TextInput({ placeholder: '请输入用户名' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.username = value
          })

        // 密码输入框
        TextInput({ placeholder: '请输入密码' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .type(InputType.Password)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.password = value
          })

        // 记住密码
        Row() {
          Checkbox()
            .select(this.rememberPassword)
            .onChange((value: boolean) => {
              this.rememberPassword = value
            })
          Text('记住密码')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 8 })
        }
        .width('85%')

        // 登录按钮
        Button(this.isLoading ? '登录中...' : '登录')
          .width('85%')
          .height(50)
          .fontSize(18)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(25)
          .margin({ top: 20 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleLogin()
          })

        // 前往注册
        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor('#666666')
          Text('立即注册')
            .fontSize(14)
            .fontColor('#FF6B35')
            .onClick(() => {
              router.pushUrl({
                url: 'pages/RegisterPage'
              })
            })
        }
        .margin({ top: 16 })
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
