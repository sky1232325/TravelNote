/**
 * AI Agent 功能演示
 * 
 * 本文件展示如何使用AI Agent功能
 */

import AIAgentService, { AgentResult, AgentAction } from '../services/AIAgentService'

// ==================== 示例1：智能对话 ====================

async function example1_AgentChat() {
  // 用户说：帮我写一篇杭州的攻略
  const result = await AIAgentService.agentChat('帮我写一篇杭州的攻略')
  
  console.log('AI回复:', result.message)
  
  if (result.action) {
    console.log('检测到操作:', result.action.description)
    console.log('需要确认:', result.action.needsConfirmation)
    
    if (result.action.needsConfirmation) {
      // 显示确认UI，等待用户确认
      // 用户点击确认后执行：
      const execResult = await AIAgentService.executeAction(result.action)
      console.log('执行结果:', execResult.message)
    } else {
      // 自动执行
      await AIAgentService.executeAction(result.action)
    }
  }
}

// ==================== 示例2：优化文字 ====================

async function example2_OptimizeText() {
  const result = await AIAgentService.agentChat('优化这段话：今天去了西湖很漂亮')
  
  console.log('优化后的文字:', result.message)
  // AI会自动执行优化操作，无需确认
}

// ==================== 示例3：搜索城市 ====================

async function example3_SearchCity() {
  const result = await AIAgentService.agentChat('搜索成都')
  
  // AI会自动打开城市列表页面
  console.log(result.message) // "🔍 找到 1 个相关城市，正在为您打开..."
}

// ==================== 示例4：推荐路线 ====================

async function example4_RecommendRoute() {
  const result = await AIAgentService.agentChat('推荐北京3天路线')
  
  console.log('路线推荐:', result.message)
  // AI会生成详细的3天路线规划
}

// ==================== 示例5：连续对话 ====================

async function example5_ContinuousChat() {
  // 第一轮对话
  let result1 = await AIAgentService.agentChat('推荐杭州的景点')
  console.log('第一轮:', result1.message)
  
  // 构建历史
  const history = [
    { role: 'user', content: '推荐杭州的景点' },
    { role: 'assistant', content: result1.message }
  ]
  
  // 第二轮对话 - AI会记住我们在讨论杭州
  let result2 = await AIAgentService.agentChat('帮我写一篇攻略', history)
  console.log('第二轮:', result2.message)
  // AI会知道您想写杭州的攻略
}

// ==================== 示例6：在组件中使用 ====================

import { AIDialog } from '../components/AIDialog'

@Component
struct AgentDemoPage {
  aiDialogController: CustomDialogController | null = null
  
  openAIAgent() {
    this.aiDialogController = new CustomDialogController({
      builder: AIDialog(),
      autoCancel: true,
      alignment: DialogAlignment.Bottom,
      customStyle: true
    })
    this.aiDialogController.open()
  }
  
  build() {
    Column() {
      Text('AI Agent演示')
        .fontSize(24)
        .margin(20)
      
      Button('打开AI Agent')
        .onClick(() => this.openAIAgent())
        .margin(10)
      
      Text('试试这些命令：')
        .fontSize(16)
        .margin({ top: 20, bottom: 10 })
      
      List() {
        ListItem() {
          Text('• "帮我写一篇杭州的攻略"')
            .fontSize(14)
            .fontColor('#666')
        }
        ListItem() {
          Text('• "优化这段话：今天很开心"')
            .fontSize(14)
            .fontColor('#666')
        }
        ListItem() {
          Text('• "搜索成都"')
            .fontSize(14)
            .fontColor('#666')
        }
        ListItem() {
          Text('• "推荐北京3天路线"')
            .fontSize(14)
            .fontColor('#666')
        }
        ListItem() {
          Text('• "看看上海的攻略"')
            .fontSize(14)
            .fontColor('#666')
        }
        ListItem() {
          Text('• "添加明天的日程"')
            .fontSize(14)
            .fontColor('#666')
        }
      }
      .width('90%')
    }
    .width('100%')
    .height('100%')
  }
}

// ==================== 示例7：直接执行操作 ====================

async function example7_DirectAction() {
  // 构造操作对象（通常由AI自动生成）
  const action: AgentAction = {
    type: 'search_city' as any,
    params: { cityName: '杭州' },
    description: '搜索城市：杭州',
    needsConfirmation: false
  }
  
  // 直接执行
  const result = await AIAgentService.executeAction(action)
  console.log(result.message)
}

// ==================== 示例8：错误处理 ====================

async function example8_ErrorHandling() {
  try {
    const result = await AIAgentService.agentChat('帮我写攻略')
    
    if (!result.success) {
      console.error('操作失败:', result.message)
      return
    }
    
    if (result.action) {
      const execResult = await AIAgentService.executeAction(result.action)
      
      if (!execResult.success) {
        console.error('执行失败:', execResult.message)
        // 显示错误提示给用户
      } else {
        console.log('成功:', execResult.message)
      }
    }
  } catch (error) {
    console.error('发生异常:', error)
  }
}

// ==================== 使用技巧 ====================

/*
1. 自然语言对话
   - 使用日常用语，AI会理解您的意图
   - 不需要特定格式或命令

2. 上下文理解
   - 传递对话历史，AI会记住之前的对话
   - 可以连续提问和操作

3. 操作确认
   - 重要操作（如发表攻略）会要求确认
   - 一般操作（如搜索）会自动执行

4. 错误处理
   - 始终检查 result.success
   - 捕获异常并提供友好提示

5. 混合使用
   - 可以同时提问和请求操作
   - AI会智能处理多个意图
*/

export { 
  example1_AgentChat,
  example2_OptimizeText,
  example3_SearchCity,
  example4_RecommendRoute,
  example5_ContinuousChat,
  example7_DirectAction,
  example8_ErrorHandling,
  AgentDemoPage
}
