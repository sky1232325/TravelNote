import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import RdbUtil from '../utils/RdbUtil'
import PreferencesUtil from '../utils/PreferencesUtil'
import { Strategy } from '../models/Strategy'
import { CommonDialog } from '../components/CommonDialog'

/**
 * 攻略详情页
 */
@Entry
@Component
struct StrategyDetailPage {
  @State strategyId: string = ''
  @State strategy: Strategy | null = null
  @State currentUserId: string = ''
  @State isLiked: boolean = false
  @State isCollected: boolean = false
  dialogController: CustomDialogController | null = null

  async aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Object>
    this.strategyId = params['strategyId'] as string

    // 获取当前用户ID
    const loginState = await PreferencesUtil.getLoginState()
    this.currentUserId = loginState.userId

    await this.loadStrategyDetail()
  }

  async loadStrategyDetail() {
    try {
      this.strategy = await RdbUtil.queryStrategyById(this.strategyId)
      if (this.strategy) {
        // 检查点赞和收藏状态
        this.isLiked = await RdbUtil.checkStrategyLiked(this.strategyId, this.currentUserId)
        this.isCollected = await RdbUtil.checkStrategyCollected(this.strategyId, this.currentUserId)
      }
    } catch (err) {
      console.error('加载攻略详情失败:', err)
    }
  }

  // 点赞
  async handleLike() {
    try {
      const newStatus = await RdbUtil.toggleStrategyLike(this.strategyId, this.currentUserId)
      this.isLiked = newStatus
      
      // 重新加载攻略以更新点赞数
      await this.loadStrategyDetail()
      
      promptAction.showToast({
        message: newStatus ? '点赞成功' : '取消点赞'
      })
    } catch (err) {
      console.error('点赞操作失败:', err)
      promptAction.showToast({ message: '操作失败' })
    }
  }

  // 收藏
  async handleCollect() {
    try {
      const newStatus = await RdbUtil.toggleStrategyCollect(this.strategyId, this.currentUserId)
      this.isCollected = newStatus
      
      promptAction.showToast({
        message: newStatus ? '收藏成功' : '取消收藏'
      })
    } catch (err) {
      console.error('收藏操作失败:', err)
      promptAction.showToast({ message: '操作失败' })
    }
  }

  // 删除攻略
  async handleDelete() {
    this.dialogController = new CustomDialogController({
      builder: CommonDialog({
        title: '删除确认',
        message: '确定要删除这篇攻略吗？',
        showCancel: true,
        onConfirm: async () => {
          try {
            const success = await RdbUtil.deleteStrategy(this.strategyId)
            if (success) {
              promptAction.showToast({ message: '删除成功' })
              router.back()
            } else {
              promptAction.showToast({ message: '删除失败' })
            }
          } catch (err) {
            console.error('删除攻略失败:', err)
            promptAction.showToast({ message: '删除失败' })
          }
        }
      }),
      autoCancel: true
    })
    this.dialogController.open()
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

        Text('攻略详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 如果是作者，显示编辑和删除按钮
        if (this.strategy && this.strategy.userId === this.currentUserId) {
          Row({ space: 12 }) {
            Text('✏️').fontSize(20)
              .width(24)
              .height(24)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/StrategyEditPage',
                  params: {
                    strategyId: this.strategyId,
                    isEdit: true
                  }
                })
              })

            Text('🗑️').fontSize(20)
              .width(24)
              .height(24)
              .onClick(() => {
                this.handleDelete()
              })
          }
        } else {
          Blank()
            .width(24)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      if (this.strategy) {
        Scroll() {
          Column() {
            // 标题
            Text(this.strategy.title)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 16 })

            // 作者信息
            Row() {
              Text('📱')
                .width(40)
                .height(40)
                .borderRadius(20)
                .margin({ right: 12 })

              Column({ space: 4 }) {
                Text(this.strategy.username || '匿名用户')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')

                Text(new Date(this.strategy.createTime).toLocaleDateString())
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .margin({ bottom: 24 })

            Divider()
              .color('#E5E5E5')
              .margin({ bottom: 24 })

            // 内容
            Text(this.strategy.content)
              .fontSize(16)
              .fontColor('#666666')
              .lineHeight(28)
              .width('100%')
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
        }
        .layoutWeight(1)

        // 底部操作栏
        Row() {
          // 点赞按钮
          Column() {
            Text(this.isLiked ? '❤️' : '🤍')
              .fontSize(24)
              .fontColor(this.isLiked ? '#FF6B35' : '#999999')
            
            Text(this.strategy.likeCount.toString())
              .fontSize(12)
              .fontColor(this.isLiked ? '#FF6B35' : '#999999')
              .margin({ top: 4 })
          }
          .padding(12)
          .onClick(() => {
            this.handleLike()
          })

          // 收藏按钮
          Column() {
            Text(this.isCollected ? '📁' : '📁')
              .fontSize(24)
              .fontColor(this.isCollected ? '#FF6B35' : '#999999')
            
            Text(this.isCollected ? '已收藏' : '收藏')
              .fontSize(12)
              .fontColor(this.isCollected ? '#FF6B35' : '#999999')
              .margin({ top: 4 })
          }
          .padding(12)
          .onClick(() => {
            this.handleCollect()
          })

          Blank()

          // 如果不是作者，显示联系作者按钮
          if (this.strategy.userId !== this.currentUserId) {
            Button('联系作者')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor('#FF6B35')
              .height(40)
              .padding({ left: 24, right: 24 })
              .onClick(() => {
                promptAction.showToast({ message: '功能开发中' })
              })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor(Color.White)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
