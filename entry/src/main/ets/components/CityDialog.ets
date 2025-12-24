/**
 * 城市选择对话框组件
 */
import { City } from '../models/City'

@CustomDialog
export struct CityDialog {
  controller: CustomDialogController
  @State cityList: City[] = []
  @State filteredList: City[] = []
  @State searchText: string = ''
  onCitySelected?: (city: City) => void

  aboutToAppear() {
    this.filteredList = this.cityList
  }

  // 搜索过滤
  filterCities() {
    if (this.searchText.trim() === '') {
      this.filteredList = this.cityList
    } else {
      this.filteredList = this.cityList.filter(c => 
        c.cityName.includes(this.searchText)
      )
    }
  }

  build() {
    Column() {
      // 标题
      Text('选择城市')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 12 })

      // 搜索框
      Search({ placeholder: '搜索城市' })
        .width('90%')
        .height(40)
        .margin({ bottom: 12 })
        .onChange((value: string) => {
          this.searchText = value
          this.filterCities()
        })

      Divider()
        .color('#E5E5E5')

      // 城市列表
      List({ space: 0 }) {
        ForEach(this.filteredList, (city: City) => {
          ListItem() {
            Text(city.cityName)
              .fontSize(16)
              .fontColor('#333333')
              .width('100%')
              .height(50)
              .padding({ left: 20, right: 20 })
              .textAlign(TextAlign.Start)
          }
          .onClick(() => {
            if (this.onCitySelected) {
              this.onCitySelected(city)
            }
            this.controller.close()
          })
        })
      }
      .width('100%')
      .height('60%')
      .divider({ strokeWidth: 1, color: '#F5F5F5' })

      // 取消按钮
      Button('取消')
        .fontSize(16)
        .fontColor('#666666')
        .backgroundColor('#F5F5F5')
        .width('90%')
        .height(44)
        .margin({ top: 12, bottom: 16 })
        .onClick(() => {
          this.controller.close()
        })
    }
    .width('85%')
    .constraintSize({ maxHeight: '80%' })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}
