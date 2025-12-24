/**
 * 空数据提示组件
 * 用于在列表为空时展示友好提示
 */
@Component
export struct EmptyView {
  @Prop message: string = '暂无数据'
  @Prop icon: string = '📱'

  build() {
    Column() {
      Text(this.icon)
        .fontSize(120)
        .opacity(0.4)
        .margin({ bottom: 16 })

      Text(this.message)
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
