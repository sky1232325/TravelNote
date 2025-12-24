import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import { Photo } from '../models/Photo'
import { EmptyView } from '../components/EmptyView'

/**
 * 图片查看页
 */
@Entry
@Component
struct PhotoViewPage {
  @State cityId: string = ''
  @State photos: Photo[] = []
  @State currentIndex: number = 0
  @State viewMode: 'grid' | 'swiper' = 'swiper'

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.cityId = params['cityId'] as string
    this.currentIndex = params['photoIndex'] as number || 0

    await this.loadPhotos()
  }

  async loadPhotos() {
    try {
      this.photos = await RdbUtil.queryPhotosByCityId(this.cityId)
    } catch (err) {
      console.error('加载图片失败:', err)
    }
  }

  toggleViewMode() {
    this.viewMode = this.viewMode === 'grid' ? 'swiper' : 'grid'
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

        Text('图片')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('📱').fontSize(20)
          .width(24)
          .height(24)
          .onClick(() => {
            this.toggleViewMode()
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      if (this.photos.length > 0) {
        if (this.viewMode === 'swiper') {
          // 轮播模式
          Swiper() {
            ForEach(this.photos, (photo: Photo) => {
              Column() {
                Image(photo.photoPath)
                  .width('100%')
                  .height('80%')

                if (photo.description) {
                  Text(photo.description)
                    .fontSize(14)
                    .fontColor('#666666')
                    .textAlign(TextAlign.Center)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .padding(16)
                }
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            })
          }
          .index(this.currentIndex)
          .indicator(true)
          .onChange((index: number) => {
            this.currentIndex = index
          })
          .width('100%')
          .layoutWeight(1)
        } else {
          // 网格模式
          Grid() {
            ForEach(this.photos, (photo: Photo, index: number) => {
              GridItem() {
                Image(photo.photoPath)
                  .width('100%')
                  .height('100%')
                  .borderRadius(4)
              }
              .onClick(() => {
                this.currentIndex = index
                this.viewMode = 'swiper'
              })
            })
          }
          .columnsTemplate('1fr 1fr 1fr')
          .rowsGap(4)
          .columnsGap(4)
          .width('100%')
          .layoutWeight(1)
          .padding(4)
        }
      } else {
        EmptyView({ message: '暂无图片' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
