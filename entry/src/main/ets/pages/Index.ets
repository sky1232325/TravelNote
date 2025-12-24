import router from '@ohos.router'

/**
 * 入口页面 - 自动跳转到欢迎页
 */
@Entry
@Component
struct Index {
  build() {
    Column() {
      // 显示Logo
      Text('📱')
        .fontSize(100)
        .margin({ bottom: 20 })
      
      Text('TravelNote')
        .fontSize(28)
        .fontColor('#FF6B35')
        .fontWeight(FontWeight.Bold)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F5F5')
  }
}