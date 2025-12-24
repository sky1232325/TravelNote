import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'

/**
 * 个人资料编辑页
 */
@Entry
@Component
struct ProfilePage {
  @State username: string = ''
  @State phone: string = ''
  @State userId: string = ''
  @State isLoading: boolean = false

  async aboutToAppear() {
    const loginState = await PreferencesUtil.getLoginState()
    this.userId = loginState.userId
    this.username = loginState.username

    // 加载完整用户信息
    try {
      const user = await RdbUtil.queryUserById(this.userId)
      if (user) {
        this.phone = user.phone || ''
      }
    } catch (err) {
      console.error('加载用户信息失败:', err)
    }
  }

  async handleSave() {
    if (!this.username.trim()) {
      promptAction.showToast({ message: '用户名不能为空' })
      return
    }

    if (this.username.length < 2 || this.username.length > 20) {
      promptAction.showToast({ message: '用户名长度应为2-20位' })
      return
    }

    if (this.phone && !/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: '手机号格式不正确' })
      return
    }

    this.isLoading = true

    try {
      // 检查用户名是否被其他用户使用
      const existUser = await RdbUtil.queryUserByUsername(this.username)
      if (existUser && existUser.userId !== this.userId) {
        promptAction.showToast({ message: '用户名已被使用' })
        this.isLoading = false
        return
      }

      // 更新用户信息
      const success = await RdbUtil.updateUserInfo(this.userId, this.username, this.phone)
      
      if (success) {
        // 更新登录状态中的用户名
        await PreferencesUtil.saveLoginState(this.userId, this.username)
        promptAction.showToast({ message: '保存成功' })
        router.back()
      } else {
        promptAction.showToast({ message: '保存失败，请重试' })
      }
    } catch (err) {
      console.error('保存失败:', err)
      promptAction.showToast({ message: '保存失败，请重试' })
    } finally {
      this.isLoading = false
    }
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

        Text('个人资料')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontColor(this.isLoading ? '#999999' : '#FF6B35')
          .onClick(() => {
            if (!this.isLoading) {
              this.handleSave()
            }
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      // 头像区域
      Column() {
        Text('📱')
          .fontSize(80)
          .width(100)
          .height(100)
          .borderRadius(50)
          .backgroundColor('#F5F5F5')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 12 })

        Text('点击更换头像')
          .fontSize(14)
          .fontColor('#999999')
          .onClick(() => {
            promptAction.showToast({ message: '头像功能暂未开放' })
          })
      }
      .width('100%')
      .padding({ top: 32, bottom: 32 })
      .backgroundColor(Color.White)
      .margin({ bottom: 12 })

      // 表单
      Column({ space: 0 }) {
        // 用户名
        Row() {
          Text('用户名')
            .fontSize(16)
            .fontColor('#333333')
            .width(80)

          TextInput({ text: this.username })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .onChange((value: string) => {
              this.username = value
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)

        Divider()
          .color('#F5F5F5')
          .strokeWidth(1)

        // 手机号
        Row() {
          Text('手机号')
            .fontSize(16)
            .fontColor('#333333')
            .width(80)

          TextInput({ placeholder: '请输入手机号', text: this.phone })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .type(InputType.PhoneNumber)
            .maxLength(11)
            .onChange((value: string) => {
              this.phone = value
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)

        Divider()
          .color('#F5F5F5')
          .strokeWidth(1)

        // 用户ID（只读）
        Row() {
          Text('用户ID')
            .fontSize(16)
            .fontColor('#333333')
            .width(80)

          Text(this.userId.substring(0, 8) + '...')
            .fontSize(14)
            .fontColor('#999999')
            .layoutWeight(1)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
      }

      Blank()

      // 提示信息
      Text('修改用户名后，您的昵称将在所有地方生效')
        .fontSize(12)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
