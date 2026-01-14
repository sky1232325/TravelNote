import AIService from '../services/AIService';
import AIAgentService, { AgentAction, AgentResult, ChatMessage } from '../services/AIAgentService';

class ConversationItem {
  id: string = '';
  role: string = '';
  content: string = '';
  type: 'question' | 'answer' | 'action' | 'system' = 'answer';
  action?: AgentAction;
  actionResult?: AgentResult;

  constructor(
    id: string,
    role: string,
    content: string,
    type: 'question' | 'answer' | 'action' | 'system',
    action?: AgentAction,
    actionResult?: AgentResult
  ) {
    this.id = id;
    this.role = role;
    this.content = content;
    this.type = type;
    this.action = action;
    this.actionResult = actionResult;
  }
}

/**
 * AI对话框组件 - 支持Agent功能
 * 可以执行实际操作，不仅仅是回答问题
 */
@CustomDialog
export struct AIDialog {
  @State currentQuestion: string = '';
  @State loading: boolean = false;
  @State aiResponse: string = '';
  @State conversationHistory: Array<ConversationItem> = [];
  @State errorMessage: string = '';
  @State pendingAction: AgentAction | null = null;
  @State showActionConfirm: boolean = false;
  // CustomDialog 组件必须包含名为 controller 的属性，类型为 CustomDialogController
  controller?: CustomDialogController;
  private scroller: Scroller = new Scroller();
  private quickPrompts: string[] = ['推荐三天行程', '生成城市攻略', '帮我做日程表', '优化这段文案', '找周边好吃的'];
  private readonly accent: string = '#FF6B35';
  private readonly surface: string = '#0F172A';
  private readonly bubbleUser: string = '#1F2937';
  private readonly bubbleAI: string = '#162033';

  aboutToAppear(): void {
    // 初始化欢迎消息
    const welcomeItem = new ConversationItem(
      'welcome',
      'assistant',
      '您好！我是MiMo，您的智能旅游助手Agent 🤖\n\n我不仅可以回答问题，还能帮您执行操作：\n\n📝 **发表攻略** - "帮我写一篇杭州的攻略"\n📅 **添加日程** - "添加明天去西湖的日程"\n✨ **优化文字** - "优化这段话：今天很开心"\n🔍 **搜索城市** - "搜索成都"\n🗺️ **推荐路线** - "推荐北京3天路线"\n📖 **查询攻略** - "看看上海的攻略"\n\n请随时向我提问或让我帮您做事！',
      'answer'
    );
    this.conversationHistory = [welcomeItem];
  }

  /**
   * 关闭对话框
   */
  onClose(): void {
    try {
      this.controller?.close();
    } catch (error) {
      console.error('关闭对话框失败:', error);
    }
  }

  /**
   * 发送问题 - 使用Agent功能
   */
  sendQuestion(): void {
    const question = this.currentQuestion.trim();
    if (!question || this.loading) {
      return;
    }

    // 保存问题并清空输入框
    const userQuestion = question;
    this.currentQuestion = '';
    this.errorMessage = '';
    this.loading = true;

    // 添加用户问题到历史
    const questionItem = new ConversationItem(
      `q_${Date.now()}`,
      'user',
      userQuestion,
      'question'
    );
    this.conversationHistory = [...this.conversationHistory, questionItem];

    // 滚动到底部
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);

    // 构建对话历史（用于上下文理解）
    const historyForAI: ChatMessage[] = [];
    for (let i = 0; i < this.conversationHistory.length; i++) {
      const item = this.conversationHistory[i];
      if (item.type === 'question' || item.type === 'answer') {
        historyForAI.push(new ChatMessage(item.role, item.content));
      }
    }

    // 调用AI Agent服务
    AIAgentService.agentChat(userQuestion, historyForAI)
      .then((result: AgentResult) => {
        // 添加AI回复到历史
        const answerItem = new ConversationItem(
          `a_${Date.now()}`,
          'assistant',
          result.message,
          'answer'
        );
        this.conversationHistory = [...this.conversationHistory, answerItem];
        this.loading = false;

        // 如果有操作需要执行
        if (result.action) {
          if (result.action.needsConfirmation) {
            // 需要用户确认的操作
            this.pendingAction = result.action;
            this.showActionCard(result.action);
          } else {
            // 自动执行的操作
            this.executeAgentAction(result.action);
          }
        }

        // 滚动到底部
        setTimeout(() => {
          this.scroller.scrollEdge(Edge.Bottom);
        }, 100);
      })
      .catch((error: Error) => {
        this.errorMessage = '抱歉，AI服务暂时不可用，请稍后重试。';
        const errorItem = new ConversationItem(
          `e_${Date.now()}`,
          'assistant',
          this.errorMessage,
          'answer'
        );
        this.conversationHistory = [...this.conversationHistory, errorItem];
        this.loading = false;
        console.error('AI请求失败:', error);
      });
  }

  /**
   * 显示操作确认卡片
   */
  showActionCard(action: AgentAction): void {
    const actionCard = new ConversationItem(
      `action_${Date.now()}`,
      'system',
      `🎯 检测到操作请求：${action.description}`,
      'action',
      action
    );
    this.conversationHistory = [...this.conversationHistory, actionCard];

    // 滚动到底部
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  /**
   * 执行Agent操作
   */
  executeAgentAction(action: AgentAction): void {
    // 显示执行中状态
    const executingItem = new ConversationItem(
      `exec_${Date.now()}`,
      'system',
      `⚙️ 正在执行：${action.description}...`,
      'system'
    );
    this.conversationHistory = [...this.conversationHistory, executingItem];

    // 执行操作
    AIAgentService.executeAction(action)
      .then((result: AgentResult) => {
        // 显示执行结果
        const resultItem = new ConversationItem(
          `result_${Date.now()}`,
          'system',
          result.message,
          'system',
          undefined,
          result
        );
        this.conversationHistory = [...this.conversationHistory, resultItem];

        // 滚动到底部
        setTimeout(() => {
          this.scroller.scrollEdge(Edge.Bottom);
        }, 100);
      })
      .catch((error: Error) => {
        const errorItem = new ConversationItem(
          `error_${Date.now()}`,
          'system',
          `❌ 操作失败：${(error as Error).message}`,
          'system'
        );
        this.conversationHistory = [...this.conversationHistory, errorItem];
      });
  }

  /**
   * 确认执行操作
   */
  confirmAction(action: AgentAction): void {
    this.executeAgentAction(action);
    this.pendingAction = null;
  }

  /**
   * 取消操作
   */
  cancelAction(): void {
    const cancelItem = new ConversationItem(
      `cancel_${Date.now()}`,
      'system',
      '❌ 操作已取消',
      'system'
    );
    this.conversationHistory = [...this.conversationHistory, cancelItem];
    this.pendingAction = null;
  }

  clearConversation(): void {
    const resetItem = new ConversationItem(
      `reset_${Date.now()}`,
      'assistant',
      '对话已清空。您可以继续提问或让我帮您执行操作！',
      'answer'
    );
    this.conversationHistory = [resetItem];
    this.currentQuestion = '';
    this.errorMessage = '';
    this.pendingAction = null;
  }

  build() {
    Column() {
      // 顶部英雄区
      Column() {
        Row() {
          Column() {
            Text('MiMo 旅行对话')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('智能行程 · 攻略生成 · 行动助手')
              .fontSize(12)
              .fontColor('rgba(255,255,255,0.72)')
              .margin({ top: 6 })
          }
          .layoutWeight(1)

          Button({ type: ButtonType.Circle }) {
            Text('×')
              .fontSize(22)
              .fontColor('#E2E8F0')
          }
          .width(36)
          .height(36)
          .backgroundColor('rgba(255,255,255,0.08)')
          .borderRadius(18)
          .onClick(() => this.onClose())
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          Text('在线')
            .fontSize(12)
            .fontColor(this.accent)
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor('rgba(255,107,53,0.12)')
            .borderRadius(16)
          Text('支持自动执行、草稿生成、行程规划')
            .fontSize(12)
            .fontColor('rgba(255,255,255,0.7)')
        }
        .margin({ top: 14 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 16 })
      .backgroundColor(this.surface)
      .borderRadius({ topLeft: 16, topRight: 16 })

      // 快捷提示
      if (this.quickPrompts.length > 0) {
        Scroll() {
          Row({ space: 10 }) {
            ForEach(this.quickPrompts, (prompt: string) => {
              Button(prompt)
                .fontSize(12)
                .fontColor('#E2E8F0')
                .backgroundColor('rgba(255,255,255,0.06)')
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .borderRadius(18)
                .onClick(() => {
                  this.currentQuestion = prompt;
                  this.sendQuestion();
                })
            })
          }
        }
        .scrollBar(BarState.Off)
        .width('100%')
        .padding({ left: 18, right: 18, top: 10, bottom: 6 })
        .backgroundColor(this.surface)
      }
      // 对话区域
      List({ scroller: this.scroller }) {
        ForEach(this.conversationHistory, (item: ConversationItem) => {
          ListItem() {
            if (item.type === 'action') {
              Column() {
                Row() {
                  Text('🎯 操作确认')
                    .fontSize(13)
                    .fontColor(this.accent)
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .backgroundColor('rgba(255,107,53,0.12)')
                    .borderRadius(12)
                  if (item.action) {
                    Text(item.action.description)
                      .fontSize(14)
                      .fontColor('#E2E8F0')
                      .layoutWeight(1)
                      .margin({ left: 10 })
                  }
                }
                .alignItems(VerticalAlign.Center)

                Row({ space: 12 }) {
                  Button('取消')
                    .fontSize(14)
                    .fontColor('#E2E8F0')
                    .backgroundColor('rgba(255,255,255,0.06)')
                    .height(38)
                    .layoutWeight(1)
                    .onClick(() => this.cancelAction())

                  if (item.action) {
                    Button('确认执行')
                      .fontSize(14)
                      .fontColor(Color.White)
                      .backgroundColor(this.accent)
                      .height(38)
                      .layoutWeight(1)
                      .onClick(() => this.confirmAction(item.action!))
                  }
                }
                .margin({ top: 12 })
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#111827')
              .borderRadius(12)
            } else if (item.type === 'system') {
              Row() {
                Text(item.content)
                  .fontSize(13)
                  .fontColor('#9CA3AF')
                  .backgroundColor('rgba(255,255,255,0.06)')
                  .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .borderRadius(10)
                  .maxLines(999)
                  .textAlign(TextAlign.Center)
                  .constraintSize({ maxWidth: '82%' })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })
              .justifyContent(FlexAlign.Center)
            } else {
              Row() {
                if (item.type !== 'question') {
                  Text('🤖')
                    .fontSize(16)
                    .margin({ right: 8 })
                }

                Column() {
                  Text(item.type === 'question' ? '你' : 'MiMo')
                    .fontSize(11)
                    .fontColor('rgba(255,255,255,0.65)')
                    .margin({ bottom: 4 })
                    .textAlign(item.type === 'question' ? TextAlign.End : TextAlign.Start)

                  Text(item.content)
                    .fontSize(15)
                    .fontColor('#E5E7EB')
                    .backgroundColor(item.type === 'question' ? this.bubbleUser : this.bubbleAI)
                    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
                    .borderRadius(14)
                    .maxLines(999)
                    .textOverflow({ overflow: TextOverflow.Clip })
                    .constraintSize({ maxWidth: '78%' })
                }
                .alignItems(item.type === 'question' ? HorizontalAlign.End : HorizontalAlign.Start)
                .layoutWeight(1)

                if (item.type === 'question') {
                  Text('🧭')
                    .fontSize(14)
                    .margin({ left: 8 })
                }
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .justifyContent(item.type === 'question' ? FlexAlign.End : FlexAlign.Start)
            }
          }
        }, (item: ConversationItem) => item.id)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)
      .backgroundColor('#0B1220')

      // 加载指示器
      if (this.loading) {
        Row() {
          LoadingProgress()
            .width(24)
            .height(24)
            .color(this.accent)
          Text('AI 正在思考...')
            .fontSize(14)
            .fontColor('#E5E7EB')
            .margin({ left: 8 })
        }
        .padding({ left: 16, top: 8, bottom: 8 })
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .backgroundColor('#0B1220')
      }

      // 输入区域
      Column() {
        Row({ space: 8 }) {
          Button('清空对话')
            .fontSize(13)
            .fontColor('#E5E7EB')
            .backgroundColor('rgba(255,255,255,0.06)')
            .height(34)
            .padding({ left: 12, right: 12 })
            .onClick(() => this.clearConversation())

          Text(`${this.conversationHistory.length} 条消息`)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .layoutWeight(1)

          if (this.loading) {
            Text('思考中')
              .fontSize(12)
              .fontColor(this.accent)
          }
        }
        .width('100%')
        .margin({ bottom: 8 })

        Row() {
          TextInput({
            placeholder: '提问、要路线、让它执行动作...',
            text: this.currentQuestion
          })
            .layoutWeight(1)
            .height(46)
            .fontSize(15)
            .padding({ left: 16, right: 16 })
            .borderRadius(22)
            .backgroundColor('rgba(255,255,255,0.06)')
            .fontColor('#E5E7EB')
            .placeholderColor('rgba(226,232,240,0.6)')
            .onChange((value: string) => this.onInputChange(value))
            .onSubmit(() => {
              if (!this.loading && this.currentQuestion.trim()) {
                this.sendQuestion();
              }
            })

          Button({ type: ButtonType.Circle }) {
            Text('➤')
              .fontSize(16)
              .fontColor(Color.White)
          }
          .width(46)
          .height(46)
          .margin({ left: 10 })
          .backgroundColor(this.loading || !this.currentQuestion.trim() ? 'rgba(255,255,255,0.12)' : this.accent)
          .enabled(!this.loading && this.currentQuestion.trim().length > 0)
          .onClick(() => this.sendQuestion())
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 14 })
      .backgroundColor('#0B1220')
    }
    .width('100%')
    .height('86%')
    .backgroundColor('#0B1220')
    .borderRadius({ topLeft: 18, topRight: 18 })
  }

  onInputChange(value: string): void {
    this.currentQuestion = value ?? '';
  }
}
