/**
 * 通用对话框组件
 * 用于展示确认、提示等对话框
 */
@CustomDialog
export struct CommonDialog {
  controller: CustomDialogController
  title: string = '提示'
  message: string = ''
  confirmText: string = '确定'
  cancelText: string = '取消'
  showCancel: boolean = true
  onConfirm?: () => void
  onCancel?: () => void

  build() {
    Column() {
      // 标题
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 20, bottom: 16 })

      // 消息内容
      Text(this.message)
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .lineHeight(22)
        .margin({ bottom: 24, left: 20, right: 20 })

      // 按钮区域
      Row() {
        if (this.showCancel) {
          Button(this.cancelText)
            .fontSize(16)
            .fontColor('#666666')
            .backgroundColor('#F5F5F5')
            .layoutWeight(1)
            .height(44)
            .onClick(() => {
              if (this.onCancel) {
                this.onCancel()
              }
              this.controller.close()
            })

          Divider()
            .vertical(true)
            .height(44)
            .width(1)
            .color('#E5E5E5')
        }

        Button(this.confirmText)
          .fontSize(16)
          .fontColor('#FF6B35')
          .backgroundColor('#F5F5F5')
          .layoutWeight(1)
          .height(44)
          .onClick(() => {
            if (this.onConfirm) {
              this.onConfirm()
            }
            this.controller.close()
          })
      }
      .width('100%')
    }
    .width('80%')
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}
