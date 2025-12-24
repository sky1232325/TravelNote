import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import { City } from '../models/City'
import { EmptyView } from '../components/EmptyView'
import { LoadingView } from '../components/LoadingView'
import { AmapService } from '../services/AmapService'

/**
 * 城市列表页
 */
@Entry
@Component
struct CityListPage {
  @State provinceId: string = ''
  @State provinceName: string = ''
  @State cityList: City[] = []
  @State filteredList: City[] = []
  @State searchText: string = ''
  @State isLoading: boolean = true

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.provinceId = params['provinceId'] as string
    this.provinceName = params['provinceName'] as string

    await this.loadCities()
  }

  async loadCities() {
    try {
      // 优先用高德API获取城市列表
      const cityName = this.provinceName.replace('省', '').replace('市', '')
      let pois = await AmapService.searchPOI(cityName, '', '100000') // 100000为住宿/城市类别
      if (pois && pois.length > 0) {
        // 用高德POI组装 City 实例（确保符合 City 类型）
        this.cityList = pois.map(poi => new City(poi.id || '', poi.name || '', this.provinceId || '', poi.address || ''))
        this.filteredList = this.cityList
        this.isLoading = false
        return
      }
      // 若高德无数据则降级用本地
      this.cityList = await RdbUtil.queryCitiesByProvinceId(this.provinceId)
      this.filteredList = this.cityList
      this.isLoading = false
    } catch (err) {
      console.error('加载城市数据失败:', err)
      this.isLoading = false
    }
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

        Text(this.provinceName)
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
      Search({ placeholder: '搜索城市' })
        .width('90%')
        .height(40)
        .margin({ top: 12, bottom: 12 })
        .onChange((value: string) => {
          this.searchText = value
          this.filterCities()
        })

      if (this.isLoading) {
        LoadingView({ message: '加载中...' })
      } else if (this.hasData()) {
        // 城市列表
        List({ space: 0 }) {
          ForEach(this.filteredList, (city: City) => {
            ListItem() {
              Row() {
                Text('📱')
                  .width(40)
                  .height(40)
                  .borderRadius(8)
                  .margin({ right: 12 })

                Column({ space: 4 }) {
                  Text(city.cityName)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')

                  if (city.cityIntro) {
                    Text(city.cityIntro)
                      .fontSize(12)
                      .fontColor('#999999')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('→').fontSize(20)
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(72)
              .padding({ left: 16, right: 16 })
              .backgroundColor(Color.White)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/CityDetailPage',
                params: {
                  cityId: city.cityId,
                  cityName: city.cityName
                }
              })
            })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .divider({ strokeWidth: 1, color: '#F5F5F5' })
      } else {
        EmptyView({ message: '该省份暂无城市数据' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
