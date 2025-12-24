import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import picker from '@ohos.file.picker'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { CityDialog } from '../components/CityDialog'
import { City } from '../models/City'

/**
 * 图片上传页
 */
@Entry
@Component
struct PhotoUploadPage {
  @State cityId: string = ''
  @State cityName: string = '选择城市'
  @State description: string = ''
  @State selectedPhotos: string[] = []
  @State isLoading: boolean = false
  @State currentUserId: string = ''
  @State allCities: City[] = []
  cityDialogController: CustomDialogController | null = null

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.cityId = params['cityId'] as string || ''
    this.cityName = params['cityName'] as string || '选择城市'

    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    // 加载所有城市
    await this.loadAllCities()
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

  // 选择图片
  async selectPhotos() {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions()
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE
      photoSelectOptions.maxSelectNumber = 9 - this.selectedPhotos.length

      const photoPicker = new picker.PhotoViewPicker()
      const photoSelectResult = await photoPicker.select(photoSelectOptions)
      
      if (photoSelectResult && photoSelectResult.photoUris) {
        this.selectedPhotos = this.selectedPhotos.concat(photoSelectResult.photoUris)
      }
    } catch (err) {
      console.error('选择图片失败:', err)
      promptAction.showToast({ message: '选择图片失败' })
    }
  }

  // 删除图片
  removePhoto(index: number) {
    this.selectedPhotos.splice(index, 1)
  }

  // 上传图片
  async handleUpload() {
    // 输入校验
    if (!this.cityId) {
      promptAction.showToast({ message: '请选择城市' })
      return
    }
    if (this.selectedPhotos.length === 0) {
      promptAction.showToast({ message: '请至少选择一张图片' })
      return
    }

    this.isLoading = true

    try {
      // 批量插入图片
      for (const photoPath of this.selectedPhotos) {
        await RdbUtil.insertPhoto(photoPath, this.description, this.cityId, this.currentUserId)
      }

      promptAction.showToast({ message: '上传成功' })
      router.back()
    } catch (err) {
      console.error('上传图片失败:', err)
      promptAction.showToast({ message: '上传失败' })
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

        Text('上传图片')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button(this.isLoading ? '上传中...' : '发表')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .height(36)
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleUpload()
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

          // 图片网格
          Column() {
            Grid() {
              ForEach(this.selectedPhotos, (photo: string, index: number) => {
                GridItem() {
                  Stack({ alignContent: Alignment.TopEnd }) {
                    Image(photo)
                      .width('100%')
                      .height('100%')
                      .borderRadius(8)

                    // 删除按钮
                    Text('✕').fontSize(20)
                      .width(24)
                      .height(24)
                      .backgroundColor('rgba(0,0,0,0.5)')
                      .borderRadius(12)
                      .margin(4)
                      .onClick(() => {
                        this.removePhoto(index)
                      })
                  }
                  .width('100%')
                  .height('100%')
                }
              })

              // 添加图片按钮
              if (this.selectedPhotos.length < 9) {
                GridItem() {
                  Column() {
                    Text('➕').fontSize(20)
                      .width(40)
                      .height(40)
                    
                    Text(`${this.selectedPhotos.length}/9`)
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ top: 8 })
                  }
                  .width('100%')
                  .height('100%')
                  .justifyContent(FlexAlign.Center)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .onClick(() => {
                    this.selectPhotos()
                  })
                }
              }
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsGap(8)
            .columnsGap(8)
            .width('100%')
            .height(Math.ceil((this.selectedPhotos.length + 1) / 3) * 120)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // 描述输入
          Column() {
            TextArea({ placeholder: '添加图片描述（可选）' })
              .fontSize(14)
              .backgroundColor(Color.Transparent)
              .height(100)
              .onChange((value: string) => {
                this.description = value
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // 提示信息
          Text('最多可上传9张图片')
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
