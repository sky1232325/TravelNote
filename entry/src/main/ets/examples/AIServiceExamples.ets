/**
 * AI功能使用示例
 * 
 * 本文件展示了如何在TravelNote应用中使用AI功能
 * 删除此文件不会影响应用正常运行
 */

// ==================== 示例1：在页面中使用AI ====================

// 在任何.ets页面中，导入AIService
import AIService from '../services/AIService'

// 方式1：获取旅游推荐
async function example1_getTravelRecommendation() {
  try {
    const recommendation = await AIService.getTravelRecommendation('桂林')
    console.log('旅游推荐:', recommendation)
    // 返回示例:
    // "桂林以其山水秀美著称，主要景点包括：
    // 1. 漓江 - 享受竹筏漂流，沿途风景壮美
    // 2. 阳朔 - 攀岩、漂流等户外活动
    // 3. 象鼻山 - 标志性景观..."
  } catch (error) {
    console.error('获取推荐失败:', error)
  }
}

// 方式2：生成旅游攻略
async function example2_generateTravelStrategy() {
  try {
    const strategy = await AIService.generateTravelStrategy('成都', 3)
    console.log('旅游攻略:', strategy)
    // 返回示例:
    // "3天成都之旅行程安排：
    // 第一天：宽窄巷子 → 人民公园 → 武侯祠
    // 第二天：大熊猫繁育基地 → 都江堰
    // 第三天：青城山 → 返回城区..."
  } catch (error) {
    console.error('生成攻略失败:', error)
  }
}

// 方式3：简单聊天
async function example3_simpleChat() {
  try {
    const response = await AIService.simpleChat(
      '请推荐一些重庆的特色美食',
      '你是美食评论家，对中国菜系很了解'
    )
    console.log('AI回复:', response)
  } catch (error) {
    console.error('聊天失败:', error)
  }
}

// 方式4：多轮对话（完整API）
async function example4_multiTurnChat() {
  try {
    const messages = [
      {
        role: 'system',
        content: '你是一个专业的旅游规划师，熟悉中国各地的文化和景点'
      },
      {
        role: 'user',
        content: '我想去西安旅游，有什么必去的地方吗？'
      }
    ]

    const response = await AIService.chat(messages, 1024)
    console.log('第一轮回复:', response)

    // 继续对话，添加AI的回复
    messages.push({
      role: 'assistant',
      content: response
    })

    // 第二轮提问
    messages.push({
      role: 'user',
      content: '那么古都西安有什么历史文化景点呢？'
    })

    const response2 = await AIService.chat(messages)
    console.log('第二轮回复:', response2)
  } catch (error) {
    console.error('多轮对话失败:', error)
  }
}

// ==================== 示例2：在组件中集成AI对话框 ====================

import { AIDialog } from '../components/AIDialog'

// 在@Component中使用
@Component
export struct MyTravelPage {
  aiDialogController: CustomDialogController | null = null

  openAIDialog() {
    // 创建AI对话框
    this.aiDialogController = new CustomDialogController({
      builder: AIDialog(),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true,
      width: '90%',
      height: '80%'
    })

    // 打开对话框
    this.aiDialogController?.open()
  }

  build() {
    Column() {
      Button('打开AI助手', { type: ButtonType.Capsule })
        .onClick(() => this.openAIDialog())
    }
  }
}

// ==================== 示例3：处理错误和加载状态 ====================

@Component
export struct AIFeatureExample {
  @State loading: boolean = false
  @State result: string = ''
  @State error: string = ''

  async queryAI(query: string) {
    this.loading = true
    this.error = ''
    this.result = ''

    try {
      this.result = await AIService.simpleChat(query)
    } catch (error) {
      this.error = `查询失败: ${error}`
      console.error('AI查询错误:', error)
    } finally {
      this.loading = false
    }
  }

  build() {
    Column() {
      if (this.loading) {
        LoadingProgress()
          .width(30)
          .height(30)
          .margin({ bottom: 10 })
      }

      if (this.error) {
        Text(this.error)
          .fontColor(Color.Red)
          .fontSize(14)
          .margin({ bottom: 10 })
      }

      if (this.result) {
        Text(this.result)
          .fontSize(14)
          .lineHeight(1.6)
          .padding(10)
          .backgroundColor(Color.White)
          .borderRadius(8)
      }

      Button('查询AI', { type: ButtonType.Capsule })
        .onClick(() => this.queryAI('推荐北京周边景点'))
    }
  }
}

// ==================== 示例4：缓存优化 ====================

class CachedAIService {
  private cache: Map<string, { result: string; timestamp: number }> = new Map()
  private cacheExpiry: number = 3600000 // 1小时

  async getTravelRecommendationCached(location: string): Promise<string> {
    const cached = this.cache.get(location)

    // 检查缓存是否有效
    if (cached && Date.now() - cached.timestamp < this.cacheExpiry) {
      console.log('使用缓存结果')
      return cached.result
    }

    // 从AI获取新结果
    const result = await AIService.getTravelRecommendation(location)

    // 保存到缓存
    this.cache.set(location, {
      result,
      timestamp: Date.now()
    })

    return result
  }

  clearCache(location?: string) {
    if (location) {
      this.cache.delete(location)
    } else {
      this.cache.clear()
    }
  }
}

// 使用缓存
const cachedService = new CachedAIService()
// 第一次调用会查询AI
const result1 = await cachedService.getTravelRecommendationCached('杭州')
// 第二次调用会使用缓存
const result2 = await cachedService.getTravelRecommendationCached('杭州')

// ==================== 示例5：请求超时处理 ====================

function withTimeout<T>(promise: Promise<T>, timeoutMs: number): Promise<T> {
  return Promise.race([
    promise,
    new Promise<T>((_, reject) =>
      setTimeout(
        () => reject(new Error(`请求超时 (${timeoutMs}ms)`)),
        timeoutMs
      )
    )
  ])
}

// 使用示例
async function queryWithTimeout() {
  try {
    const result = await withTimeout(
      AIService.simpleChat('推荐景点'),
      10000 // 10秒超时
    )
    console.log('结果:', result)
  } catch (error) {
    console.error('超时或错误:', error)
  }
}

// ==================== 示例6：请求限流 ====================

class RateLimitedAIService {
  private lastRequestTime: number = 0
  private minInterval: number = 1000 // 最小间隔1秒

  async simpleChat(message: string): Promise<string> {
    const now = Date.now()

    if (now - this.lastRequestTime < this.minInterval) {
      throw new Error('请求过于频繁，请稍后再试')
    }

    this.lastRequestTime = now
    return AIService.simpleChat(message)
  }
}

// ==================== 示例7：批量处理 ====================

async function batchTravelRecommendations(locations: string[]) {
  const results: Map<string, string> = new Map()

  for (const location of locations) {
    try {
      const recommendation = await AIService.getTravelRecommendation(location)
      results.set(location, recommendation)
      // 避免请求过快
      await new Promise(resolve => setTimeout(resolve, 500))
    } catch (error) {
      results.set(location, `获取失败: ${error}`)
    }
  }

  return results
}

// 使用示例
const locations = ['北京', '上海', '广州']
const recommendations = await batchTravelRecommendations(locations)
recommendations.forEach((rec, location) => {
  console.log(`${location}: ${rec}`)
})

// ==================== 常见的UI集成场景 ====================

@Component
export struct SmartTravelPlanner {
  @State selectedCity: string = ''
  @State days: number = 3
  @State strategy: string = ''
  @State isGenerating: boolean = false

  async generateStrategy() {
    if (!this.selectedCity) {
      return
    }

    this.isGenerating = true

    try {
      this.strategy = await AIService.generateTravelStrategy(
        this.selectedCity,
        this.days
      )
    } catch (error) {
      this.strategy = `生成失败: ${error}`
    } finally {
      this.isGenerating = false
    }
  }

  build() {
    Column({ space: 10 }) {
      Text('智能旅游规划')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)

      TextInput({ placeholder: '选择目的地' })
        .onChange(value => (this.selectedCity = value))

      Slider({ value: this.days, min: 1, max: 14, step: 1 })
        .onChange(value => (this.days = value as number))
      Text(`${this.days} 天`)

      if (this.isGenerating) {
        LoadingProgress()
          .width(30)
          .height(30)
      } else {
        Button('生成攻略', { type: ButtonType.Capsule })
          .onClick(() => this.generateStrategy())
      }

      if (this.strategy) {
        Scroll() {
          Text(this.strategy)
            .fontSize(14)
            .padding(10)
            .backgroundColor(Color.White)
            .borderRadius(8)
        }
        .layoutWeight(1)
      }
    }
    .padding(16)
  }
}
