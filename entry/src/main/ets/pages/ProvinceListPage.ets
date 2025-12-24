import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import { Province } from '../models/Province'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'

/**
 * 省份列表页
 */
@Entry
@Component
struct ProvinceListPage {
  @State provinceList: Province[] = []
  @State filteredList: Province[] = []
  @State searchText: string = ''
  @State isLoading: boolean = true

  async aboutToAppear() {
    await this.loadProvinces()
  }

  async loadProvinces() {
    try {
      this.provinceList = await RdbUtil.queryAllProvinces()
      this.filteredList = this.provinceList
      this.isLoading = false
    } catch (err) {
      console.error('加载省份失败:', err)
      this.isLoading = false
    }
  }

  // 搜索过滤
  filterProvinces() {
    if (this.searchText.trim() === '') {
      this.filteredList = this.provinceList
    } else {
      this.filteredList = this.provinceList.filter(p =>
        p.provinceName.includes(this.searchText)
      )
    }
  }

  hasData(): boolean {
    return this.filteredList.length > 0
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

        Text('选择省份')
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

      // 搜索框
      Search({ placeholder: '搜索省份' })
        .width('90%')
        .height(40)
        .margin({ top: 12, bottom: 12 })
        .onChange((value: string) => {
          this.searchText = value
          this.filterProvinces()
        })

      if (this.isLoading) {
        LoadingView({ message: '加载中...' })
      } else if (this.hasData()) {
        // 省份列表
        List({ space: 0 }) {
          ForEach(this.filteredList, (province: Province) => {
            ListItem() {
              Row() {
                Text('📍')
                  .fontSize(32)
                  .borderRadius(8)
                  .margin({ right: 12 })

                Text(province.provinceName)
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text('→').fontSize(20)
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .backgroundColor(Color.White)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/CityListPage',
                params: {
                  provinceId: province.provinceId,
                  provinceName: province.provinceName
                }
              })
            })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .divider({ strokeWidth: 1, color: '#F5F5F5' })
      } else {
        EmptyView({ message: '未找到相关省份' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
