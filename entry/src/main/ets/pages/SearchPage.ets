import router from '@ohos.router'
import RdbUtil from '../utils/RdbUtil'
import { Province } from '../models/Province'
import { City } from '../models/City'
import { Strategy } from '../models/Strategy'
import { EmptyView } from '../components/EmptyView'
import { AmapService } from '../services/AmapService'

/**
 * 搜索页面
 */
@Entry
@Component
struct SearchPage {
  @State searchText: string = ''
  @State isSearching: boolean = false
  @State searchResults: SearchResult[] = []
  @State selectedTab: number = 0 // 0:全部 1:省份 2:城市 3:攻略

  async handleSearch() {
    if (!this.searchText.trim()) {
      return
    }

    this.isSearching = true
    this.searchResults = []

    try {
      const keyword = this.searchText.trim()
      // 1. 先用高德API搜索城市POI
      let pois = await AmapService.searchPOI(keyword, '', '100000')
      pois.forEach(poi => {
        const cityObj = new City(poi.id || '', poi.name || '', '', poi.address || '')
        this.searchResults.push({
          type: 'city',
          title: cityObj.cityName,
          subtitle: cityObj.cityIntro || '',
          data: cityObj
        })
      })
      // 2. 省份和攻略仍用本地
      const provinces = await RdbUtil.queryAllProvinces()
      provinces.forEach((p: Province) => {
        if (p.provinceName.includes(keyword)) {
          this.searchResults.push({
            type: 'province',
            title: p.provinceName,
            data: p
          })
        }
      })
      const strategies = await RdbUtil.queryAllStrategies()
      strategies.forEach((s: Strategy) => {
        if (s.title.includes(keyword) || s.content.includes(keyword)) {
          this.searchResults.push({
            type: 'strategy',
            title: s.title,
            subtitle: s.content.substring(0, 50) + '...',
            data: s
          })
        }
      })
      console.info(`搜索"${keyword}"找到${this.searchResults.length}条结果`)
    } catch (err) {
      console.error('搜索失败:', err)
    } finally {
      this.isSearching = false
    }
  }

  getFilteredResults(): SearchResult[] {
    if (this.selectedTab === 0) {
      return this.searchResults
    }
    const types = ['', 'province', 'city', 'strategy']
    return this.searchResults.filter(r => r.type === types[this.selectedTab])
  }

  handleItemClick(result: SearchResult) {
    if (result.type === 'province') {
      const province = result.data as Province
      router.pushUrl({
        url: 'pages/CityListPage',
        params: {
          provinceId: province.provinceId,
          provinceName: province.provinceName
        }
      })
    } else if (result.type === 'city') {
      const city = result.data as City
      router.pushUrl({
        url: 'pages/CityDetailPage',
        params: {
          cityId: city.cityId,
          cityName: city.cityName
        }
      })
    } else if (result.type === 'strategy') {
      const strategy = result.data as Strategy
      router.pushUrl({
        url: 'pages/StrategyDetailPage',
        params: {
          strategyId: strategy.strategyId
        }
      })
    }
  }

  build() {
    Column() {
      // 搜索栏
      Row() {
        Text('←').fontSize(20)
          .width(24)
          .height(24)
          .margin({ right: 12 })
          .onClick(() => {
            router.back()
          })

        TextInput({ placeholder: '搜索省份、城市或攻略', text: this.searchText })
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F5F5F5')
          .borderRadius(20)
          .onChange((value: string) => {
            this.searchText = value
          })
          .onSubmit(() => {
            this.handleSearch()
          })

        Button('搜索')
          .height(40)
          .fontSize(14)
          .margin({ left: 8 })
          .onClick(() => {
            this.handleSearch()
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)

      // 分类标签
      if (this.searchResults.length > 0) {
        Row({ space: 12 }) {
          Text('全部')
            .fontSize(14)
            .fontColor(this.selectedTab === 0 ? '#FF6B35' : '#666666')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor(this.selectedTab === 0 ? '#FFF5F0' : '#F5F5F5')
            .borderRadius(16)
            .onClick(() => {
              this.selectedTab = 0
            })

          Text('省份')
            .fontSize(14)
            .fontColor(this.selectedTab === 1 ? '#FF6B35' : '#666666')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor(this.selectedTab === 1 ? '#FFF5F0' : '#F5F5F5')
            .borderRadius(16)
            .onClick(() => {
              this.selectedTab = 1
            })

          Text('城市')
            .fontSize(14)
            .fontColor(this.selectedTab === 2 ? '#FF6B35' : '#666666')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor(this.selectedTab === 2 ? '#FFF5F0' : '#F5F5F5')
            .borderRadius(16)
            .onClick(() => {
              this.selectedTab = 2
            })

          Text('攻略')
            .fontSize(14)
            .fontColor(this.selectedTab === 3 ? '#FF6B35' : '#666666')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor(this.selectedTab === 3 ? '#FFF5F0' : '#F5F5F5')
            .borderRadius(16)
            .onClick(() => {
              this.selectedTab = 3
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      }

      // 搜索结果
      if (this.isSearching) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#FF6B35')
          Text('搜索中...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.searchResults.length > 0) {
        List({ space: 12 }) {
          ForEach(this.getFilteredResults(), (result: SearchResult) => {
            ListItem() {
              Column() {
                Row() {
                  Text(result.type === 'province' ? '📍' : result.type === 'city' ? '🏙️' : '📝')
                    .fontSize(20)
                    .margin({ right: 12 })

                  Column({ space: 4 }) {
                    Text(result.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')
                    
                    if (result.subtitle) {
                      Text(result.subtitle)
                        .fontSize(14)
                        .fontColor('#999999')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(8)
            }
            .onClick(() => {
              this.handleItemClick(result)
            })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding(16)
      } else if (this.searchText.trim()) {
        EmptyView({ message: '未找到相关内容', icon: '🔍' })
      } else {
        Column() {
          Text('🔍')
            .fontSize(60)
            .margin({ bottom: 16 })
          Text('输入关键词开始搜索')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

interface SearchResult {
  type: 'province' | 'city' | 'strategy'
  title: string
  subtitle?: string
  data: Province | City | Strategy
}
