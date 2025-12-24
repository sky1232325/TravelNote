/**
 * 加载提示组件
 * 用于数据加载时展示加载动画
 */
@Component
export struct LoadingView {
  @Prop message: string = '加载中...'

  build() {
    Column() {
      LoadingProgress()
        .width(60)
        .height(60)
        .color('#FF6B35')
        .margin({ bottom: 16 })

      Text(this.message)
        .fontSize(14)
        .fontColor('#666666')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#F5F5F5')
  }
}
