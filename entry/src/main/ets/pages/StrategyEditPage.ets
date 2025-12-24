import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { Strategy } from '../models/Strategy'
import { CityDialog } from '../components/CityDialog'
import { City } from '../models/City'

/**
 * 攻略编辑/发布页
 */
@Entry
@Component
struct StrategyEditPage {
  @State isEdit: boolean = false
  @State strategyId: string = ''
  @State cityId: string = ''
  @State cityName: string = '选择城市'
  @State title: string = ''
  @State content: string = ''
  @State isLoading: boolean = false
  @State currentUserId: string = ''
  @State allCities: City[] = []
  cityDialogController: CustomDialogController | null = null

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.isEdit = params['isEdit'] as boolean || false
    
    if (this.isEdit) {
      this.strategyId = params['strategyId'] as string
      await this.loadStrategyData()
    } else {
      this.cityId = params['cityId'] as string || ''
      this.cityName = params['cityName'] as string || '选择城市'
    }

    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    // 加载所有城市（用于城市选择对话框）
    await this.loadAllCities()
  }

  async loadStrategyData() {
    try {
      const strategy = await RdbUtil.queryStrategyById(this.strategyId)
      if (strategy) {
        this.title = strategy.title
        this.content = strategy.content
        this.cityId = strategy.cityId
        this.cityName = strategy.cityName || '未知城市'
      }
    } catch (err) {
      console.error('加载攻略数据失败:', err)
    }
  }

  async loadAllCities() {
    try {
      const provinces = await RdbUtil.queryAllProvinces()
      for (const province of provinces) {
        const cities = await RdbUtil.queryCitiesByProvinceId(province.provinceId)
        this.allCities = this.allCities.concat(cities)
      }
    } catch (err) {
      console.error('加载城市列表失败:', err)
    }
  }

  // 显示城市选择对话框
  showCityDialog() {
    this.cityDialogController = new CustomDialogController({
      builder: CityDialog({
        cityList: this.allCities,
        onCitySelected: (city: City) => {
          this.cityId = city.cityId
          this.cityName = city.cityName
        }
      }),
      autoCancel: true
    })
    this.cityDialogController.open()
  }

  // 发布或更新攻略
  async handleSubmit() {
    // 输入校验
    if (!this.title.trim()) {
      promptAction.showToast({ message: '请输入攻略标题' })
      return
    }
    if (!this.content.trim()) {
      promptAction.showToast({ message: '请输入攻略内容' })
      return
    }
    if (!this.cityId) {
      promptAction.showToast({ message: '请选择城市' })
      return
    }

    this.isLoading = true

    try {
      if (this.isEdit) {
        // 更新攻略
        const success = await RdbUtil.updateStrategy(this.strategyId, this.title, this.content)
        if (success) {
          promptAction.showToast({ message: '更新成功' })
          router.back()
        } else {
          promptAction.showToast({ message: '更新失败' })
        }
      } else {
        // 发布新攻略
        const strategyId = await RdbUtil.insertStrategy(
          this.title,
          this.content,
          this.cityId,
          this.currentUserId
        )
        
        if (strategyId) {
          promptAction.showToast({ message: '发布成功' })
          router.back()
        } else {
          promptAction.showToast({ message: '发布失败' })
        }
      }
    } catch (err) {
      console.error('提交攻略失败:', err)
      promptAction.showToast({ message: '操作失败' })
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Text('✕').fontSize(20)
          .width(24)
          .height(24)
          .onClick(() => {
            router.back()
          })

        Text(this.isEdit ? '编辑攻略' : '发布攻略')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button(this.isLoading ? '提交中...' : '发布')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .height(36)
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleSubmit()
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      Scroll() {
        Column({ space: 16 }) {
          // 选择城市
          Row() {
            Text('目的地')
              .fontSize(14)
              .fontColor('#999999')
              .width(80)

            Text(this.cityName)
              .fontSize(16)
              .fontColor(this.cityId ? '#333333' : '#999999')
              .layoutWeight(1)

            Text('→').fontSize(20)
              .width(20)
              .height(20)
          }
          .width('100%')
          .height(50)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onClick(() => {
            this.showCityDialog()
          })

          // 标题输入
          Column() {
            TextInput({ placeholder: '请输入攻略标题' })
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.title = value
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // 内容输入
          Column() {
            TextArea({ placeholder: '分享你的旅行体验...\n\n可以包含：\n• 景点推荐\n• 美食探店\n• 住宿建议\n• 交通攻略\n• 注意事项' })
              .fontSize(16)
              .backgroundColor(Color.Transparent)
              .height(400)
              .onChange((value: string) => {
                this.content = value
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // 提示信息
          Text('发布攻略即表示您同意遵守社区规范')
            .fontSize(12)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .padding({ top: 20, bottom: 20 })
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
