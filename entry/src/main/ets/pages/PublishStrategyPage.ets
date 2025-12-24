import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { Province } from '../models/Province'
import { City } from '../models/City'

/**
 * 按钮接口（用于showActionMenu）
 */
interface ActionButton {
  text: string
  color: string
}

/**
 * 发布攻略页面
 */
@Entry
@Component
struct PublishStrategyPage {
  @State title: string = ''
  @State content: string = ''
  @State selectedProvinceId: string = ''
  @State selectedCityId: string = ''
  @State provinces: Province[] = []
  @State cities: City[] = []
  @State isPublishing: boolean = false

  async aboutToAppear() {
    await this.loadProvinces()
  }

  async loadProvinces() {
    try {
      this.provinces = await RdbUtil.queryAllProvinces()
    } catch (err) {
      console.error('加载省份失败:', err)
    }
  }

  async loadCities(provinceId: string) {
    try {
      this.cities = await RdbUtil.queryCitiesByProvinceId(provinceId)
    } catch (err) {
      console.error('加载城市失败:', err)
    }
  }

  async publishStrategy() {
    // 验证输入
    if (!this.title.trim()) {
      promptAction.showToast({ message: '请输入攻略标题', duration: 2000 })
      return
    }
    if (!this.content.trim()) {
      promptAction.showToast({ message: '请输入攻略内容', duration: 2000 })
      return
    }
    if (!this.selectedCityId) {
      promptAction.showToast({ message: '请选择城市', duration: 2000 })
      return
    }

    this.isPublishing = true

    try {
      // 获取当前用户ID
      const loginState = await PreferencesUtil.getLoginState()
      if (!loginState.userId) {
        promptAction.showToast({ message: '请先登录', duration: 2000 })
        this.isPublishing = false
        return
      }

      // 插入攻略
      const strategyId = await RdbUtil.insertStrategy(
        this.title.trim(),
        this.content.trim(),
        this.selectedCityId,
        loginState.userId
      )

      if (strategyId) {
        promptAction.showToast({ message: '发布成功！', duration: 2000 })
        setTimeout(() => {
          router.back()
        }, 500)
      } else {
        promptAction.showToast({ message: '发布失败，请重试', duration: 2000 })
      }
    } catch (err) {
      console.error('发布攻略失败:', err)
      promptAction.showToast({ message: '发布失败：' + err, duration: 2000 })
    } finally {
      this.isPublishing = false
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#333333')
          .onClick(() => {
            router.back()
          })

        Text('发布攻略')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('发布')
          .fontSize(16)
          .fontColor(this.isPublishing ? '#999999' : '#FF6B35')
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            if (!this.isPublishing) {
              this.publishStrategy()
            }
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      Scroll() {
        Column({ space: 16 }) {
          // 标题输入
          Column({ space: 8 }) {
            Text('攻略标题')
              .fontSize(14)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)

            TextInput({ placeholder: '请输入攻略标题（必填）', text: this.title })
              .fontSize(16)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .padding(12)
              .onChange((value: string) => {
                this.title = value
              })
          }
          .width('100%')

          // 选择省份
          Column({ space: 8 }) {
            Text('选择省份')
              .fontSize(14)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)

            Button(this.selectedProvinceId ? 
              this.provinces.find((p: Province) => p.provinceId === this.selectedProvinceId)?.provinceName || '请选择省份' 
              : '请选择省份')
              .width('100%')
              .height(48)
              .backgroundColor(Color.White)
              .fontColor('#333333')
              .fontSize(16)
              .borderRadius(8)
              .onClick(() => {
                // 显示省份选择器
                if (this.provinces.length === 0) {
                  promptAction.showToast({ message: '暂无省份数据', duration: 2000 })
                  return
                }
                
                // 构建按钮数组（最多6个）
                const buttonList: ActionButton[] = []
                const maxButtons = Math.min(this.provinces.length, 6)
                for (let i = 0; i < maxButtons; i++) {
                  buttonList.push({ text: this.provinces[i].provinceName, color: '#333333' })
                }
                
                // 确保至少有一个按钮
                if (buttonList.length === 0) {
                  return
                }
                
                promptAction.showActionMenu({
                  title: '选择省份',
                  buttons: buttonList as [ActionButton, ActionButton?, ActionButton?, ActionButton?, ActionButton?, ActionButton?]
                }).then((result: promptAction.ActionMenuSuccessResponse) => {
                  if (result.index >= 0 && result.index < this.provinces.length) {
                    this.selectedProvinceId = this.provinces[result.index].provinceId
                    this.selectedCityId = '' // 清空已选城市
                    this.cities = []
                    this.loadCities(this.selectedProvinceId)
                  }
                })
              })
          }
          .width('100%')

          // 选择城市
          if (this.selectedProvinceId) {
            Column({ space: 8 }) {
              Text('选择城市')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)

              Button(this.selectedCityId ? 
                this.cities.find((c: City) => c.cityId === this.selectedCityId)?.cityName || '请选择城市' 
                : '请选择城市')
                .width('100%')
                .height(48)
                .backgroundColor(Color.White)
                .fontColor('#333333')
                .fontSize(16)
                .borderRadius(8)
                .onClick(() => {
                  if (this.cities.length === 0) {
                    promptAction.showToast({ message: '该省份暂无城市数据', duration: 2000 })
                    return
                  }
                  
                  // 构建按钮数组（最多6个）
                  const buttonList: ActionButton[] = []
                  const maxButtons = Math.min(this.cities.length, 6)
                  for (let i = 0; i < maxButtons; i++) {
                    buttonList.push({ text: this.cities[i].cityName, color: '#333333' })
                  }
                  
                  // 确保至少有一个按钮
                  if (buttonList.length === 0) {
                    return
                  }
                  
                  promptAction.showActionMenu({
                    title: '选择城市',
                    buttons: buttonList as [ActionButton, ActionButton?, ActionButton?, ActionButton?, ActionButton?, ActionButton?]
                  }).then((result: promptAction.ActionMenuSuccessResponse) => {
                    if (result.index >= 0 && result.index < this.cities.length) {
                      this.selectedCityId = this.cities[result.index].cityId
                    }
                  })
                })
            }
            .width('100%')
          }

          // 内容输入
          Column({ space: 8 }) {
            Text('攻略内容')
              .fontSize(14)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)

            TextArea({ placeholder: '分享你的旅行经历和建议...\n\n可以包括：\n• 交通方式\n• 住宿推荐\n• 美食推荐\n• 景点攻略\n• 注意事项', text: this.content })
              .fontSize(16)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .padding(12)
              .height(300)
              .onChange((value: string) => {
                this.content = value
              })
          }
          .width('100%')

          // 提示信息
          Text('📝 分享你的旅行故事，帮助更多人发现美好！')
            .fontSize(12)
            .fontColor('#999999')
            .padding(8)
            .backgroundColor('#FFF9F0')
            .borderRadius(4)
            .width('100%')
        }
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
