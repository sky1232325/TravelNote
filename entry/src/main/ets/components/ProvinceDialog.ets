/**
 * 省份选择对话框组件
 */
import { Province } from '../models/Province'

@CustomDialog
export struct ProvinceDialog {
  controller: CustomDialogController
  @State provinceList: Province[] = []
  @State filteredList: Province[] = []
  @State searchText: string = ''
  onProvinceSelected?: (province: Province) => void

  aboutToAppear() {
    this.filteredList = this.provinceList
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

  build() {
    Column() {
      // 标题
      Text('选择省份')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 12 })

      // 搜索框
      Search({ placeholder: '搜索省份' })
        .width('90%')
        .height(40)
        .margin({ bottom: 12 })
        .onChange((value: string) => {
          this.searchText = value
          this.filterProvinces()
        })

      Divider()
        .color('#E5E5E5')

      // 省份列表
      List({ space: 0 }) {
        ForEach(this.filteredList, (province: Province) => {
          ListItem() {
            Text(province.provinceName)
              .fontSize(16)
              .fontColor('#333333')
              .width('100%')
              .height(50)
              .padding({ left: 20, right: 20 })
              .textAlign(TextAlign.Start)
          }
          .onClick(() => {
            if (this.onProvinceSelected) {
              this.onProvinceSelected(province)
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
