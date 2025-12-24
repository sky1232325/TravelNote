/**
 * 第三方应用数据接口
 */
interface AppInfo {
  name: string
  description: string
  packageName: string
}

/**
 * 出行Tab - 集成第三方APP入口
 */
@Component
export struct TravelTab {
  // 第三方应用列表
  @State apps: AppInfo[] = [
    { name: '美团', description: '酒店、门票、美食', packageName: 'com.sankuai.meituan' },
    { name: '携程旅行', description: '机票、酒店、火车票', packageName: 'ctrip.android.view' },
    { name: '12306', description: '火车票官方购票', packageName: 'com.MobileTicket' },
    { name: '高德地图', description: '导航、路线规划', packageName: 'com.autonavi.minimap' },
    { name: '去哪儿', description: '特价机票酒店', packageName: 'com.Qunar' },
    { name: '飞猪', description: '阿里旅行平台', packageName: 'com.taobao.trip' }
  ]

  build() {
    Column() {
      // 标题
      Row() {
        Text('出行服务')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)

      // 应用列表
      List({ space: 12 }) {
        ForEach(this.apps, (app: AppInfo) => {
          ListItem() {
            Row() {
              Column() {
                Text('📱')
                  .width(48)
                  .height(48)
                  .borderRadius(8)
              }
              .margin({ right: 16 })

              Column({ space: 4 }) {
                Text(app.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                
                Text(app.description)
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('→').fontSize(20)
                .width(20)
                .height(20)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(8)
          }
          .onClick(() => {
            // TODO: 调用系统Intent启动第三方应用
            console.info(`尝试打开应用: ${app.name}`)
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 12 })

      // 提示信息
      Text('点击应用图标可跳转到对应APP（需已安装）')
        .fontSize(12)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
