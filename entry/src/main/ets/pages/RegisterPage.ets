import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'

/**
 * 注册页
 */
@Entry
@Component
struct RegisterPage {
  @State username: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State phone: string = ''
  @State isLoading: boolean = false

  async aboutToAppear() {
    // 确保数据库已初始化
    try {
      await RdbUtil.initDB(getContext(this))
      await PreferencesUtil.init(getContext(this))
      console.info('RegisterPage: 数据库初始化成功')
    } catch (err) {
      console.error('RegisterPage: 数据库初始化失败:', err)
    }
  }

  // 注册逻辑
  async handleRegister() {
    // 输入校验
    if (!this.username.trim()) {
      promptAction.showToast({ message: '请输入用户名' })
      return
    }
    if (this.username.length < 6 || this.username.length > 20) {
      promptAction.showToast({ message: '用户名长度应为6-20位' })
      return
    }
    if (!this.password.trim()) {
      promptAction.showToast({ message: '请输入密码' })
      return
    }
    if (this.password.length < 6) {
      promptAction.showToast({ message: '密码长度不能少于6位' })
      return
    }
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码输入不一致' })
      return
    }

    // 密码强度校验（至少包含字母和数字）
    const hasLetter = /[a-zA-Z]/.test(this.password)
    const hasNumber = /[0-9]/.test(this.password)
    if (!hasLetter || !hasNumber) {
      promptAction.showToast({ message: '密码必须包含字母和数字' })
      return
    }

    this.isLoading = true

    try {
      console.info('RegisterPage: 开始注册流程')
      console.info('RegisterPage: 用户名=' + this.username)
      
      // 检查用户名是否已存在
      console.info('RegisterPage: 检查用户名是否存在...')
      const existUser = await RdbUtil.queryUserByUsername(this.username)
      if (existUser) {
        console.warn('RegisterPage: 用户名已存在')
        promptAction.showToast({ message: '用户名已存在' })
        this.isLoading = false
        return
      }
      
      console.info('RegisterPage: 用户名可用，开始插入用户数据...')

      // 插入用户数据
      const success = await RdbUtil.insertUser(this.username, this.password, this.phone)
      
      console.info('RegisterPage: 注册结果=' + success)
      
      if (success) {
        promptAction.showToast({ message: '注册成功，请登录' })
        // 返回登录页
        router.back()
      } else {
        promptAction.showToast({ message: '注册失败，请重试' })
      }
    } catch (err) {
      console.error('注册失败:', err)
      promptAction.showToast({ message: '注册失败，请重试' })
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
        .margin({ top: 40, bottom: 24 })
        .borderRadius(16)

      Text('注册新账号')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
        .margin({ bottom: 36 })

      // 注册表单
      Column({ space: 20 }) {
        // 用户名输入框
        TextInput({ placeholder: '请输入用户名（6-20位）' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.username = value
          })

        // 密码输入框
        TextInput({ placeholder: '请输入密码（至少6位，含字母和数字）' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .type(InputType.Password)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.password = value
          })

        // 确认密码输入框
        TextInput({ placeholder: '请再次输入密码' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .type(InputType.Password)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.confirmPassword = value
          })

        // 手机号输入框（可选）
        TextInput({ placeholder: '手机号（可选）' })
          .width('85%')
          .height(50)
          .fontSize(16)
          .type(InputType.PhoneNumber)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.phone = value
          })

        // 注册按钮
        Button(this.isLoading ? '注册中...' : '注册')
          .width('85%')
          .height(50)
          .fontSize(18)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(25)
          .margin({ top: 20 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleRegister()
          })

        // 返回登录
        Row() {
          Text('已有账号？')
            .fontSize(14)
            .fontColor('#666666')
          Text('立即登录')
            .fontSize(14)
            .fontColor('#FF6B35')
            .onClick(() => {
              router.back()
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
