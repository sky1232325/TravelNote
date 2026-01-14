import RdbUtil from './RdbUtil'
import PreferencesUtilInstance, { PreferencesUtil } from './PreferencesUtil'
import { Strategy } from '../models/Strategy'
import { Photo } from '../models/Photo'

interface DemoUser {
  username: string
  password: string
  phone?: string
}

interface DemoStrategy {
  cityId: string
  username: string
  title: string
  content: string
  likeCount?: number
  likeUsernames?: string[]
  collectUsernames?: string[]
}

interface DemoPhoto {
  cityId: string
  username: string
  photoPath: string
  description: string
}

// 演示用户数据
const DEMO_USERS: DemoUser[] = [
  { username: 'travel_editor', password: 'Travel#2024', phone: '13800001111' },
  { username: 'city_nomad', password: 'Nomad#2024', phone: '13900002222' },
  { username: 'foodie_mapper', password: 'Foodie#2024', phone: '13700003333' }
]

// 演示旅游攻略
const DEMO_STRATEGIES: DemoStrategy[] = [
  {
    cityId: 'c0101',
    username: 'travel_editor',
    title: '北京三日Citywalk：胡同到国博的慢旅路线',
    content: 'Day1 什刹海-南锣鼓巷-鼓楼日落；Day2 故宫-景山-国博看大运河展；Day3 798美术馆体验。',
    likeCount: 248,
    likeUsernames: ['city_nomad'],
    collectUsernames: ['foodie_mapper']
  },
  {
    cityId: 'c0901',
    username: 'city_nomad',
    title: '上海周末：外滩到徐汇滨江的建筑漫游',
    content: '上午苏州河骑行到外滩，午后走访武康大楼、永平里；傍晚西岸美术馆草坪看日落。',
    likeCount: 186,
    likeUsernames: ['travel_editor'],
    collectUsernames: ['foodie_mapper']
  },
  {
    cityId: 'c2301',
    username: 'foodie_mapper',
    title: '成都48小时：火锅、川菜与Citywalk',
    content: '太古里步行圈美食体验：锅盔、赖汤圆、川菜、串串；逛宽窄巷子、人民公园盖碗茶。',
    likeCount: 203,
    likeUsernames: ['travel_editor', 'city_nomad'],
    collectUsernames: ['travel_editor']
  },
  {
    cityId: 'c1101',
    username: 'city_nomad',
    title: '杭州西湖反向走：避开游客的清晨路线',
    content: '6:30孤山听鸟，走到曲院风荷，穿过杨公堤去满陇桂雨，龙井村品茶。整条路无商业气息。',
    likeCount: 164,
    likeUsernames: ['travel_editor', 'foodie_mapper'],
    collectUsernames: ['travel_editor']
  }
]

// 演示照片数据
const DEMO_PHOTOS: DemoPhoto[] = [
  {
    cityId: 'c0101',
    username: 'city_nomad',
    photoPath: 'https://images.unsplash.com/photo-1505671585180-15474dc17173?auto=format&fit=crop&w=800&q=80',
    description: '北京城墙日落'
  },
  {
    cityId: 'c0901',
    username: 'foodie_mapper',
    photoPath: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=800&q=80',
    description: '上海外滩夜景'
  },
  {
    cityId: 'c2301',
    username: 'travel_editor',
    photoPath: 'https://images.unsplash.com/photo-1505764706515-aa95265c5abc?auto=format&fit=crop&w=800&q=80',
    description: '成都宽窄巷子'
  },
  {
    cityId: 'c1101',
    username: 'travel_editor',
    photoPath: 'https://images.unsplash.com/photo-1501004318641-b39e6451bec6?auto=format&fit=crop&w=800&q=80',
    description: '杭州西湖晨景'
  }
]

/**
 * 播种演示数据到本地数据库
 * 仅在首次启动时执行，避免重复插入
 */
export async function seedDemoData(): Promise<void> {
  const preferences: PreferencesUtil = PreferencesUtilInstance
  const alreadyInserted = await preferences.getDemoDataInsertedFlag()
  
  if (alreadyInserted) {
    console.info('DemoDataSeeder: 演示数据已存在，跳过')
    return
  }

  const userIdMap = new Map<string, string>()

  // 插入演示用户
  for (const user of DEMO_USERS) {
    let dbUser = await RdbUtil.queryUserByUsername(user.username)
    if (!dbUser) {
      await RdbUtil.insertUser(user.username, user.password, user.phone || '')
      dbUser = await RdbUtil.queryUserByUsername(user.username)
    }

    if (dbUser) {
      userIdMap.set(user.username, dbUser.userId)
    }
  }

  // 插入演示策略（攻略）
  const existingStrategies = await RdbUtil.queryAllStrategies()
  const existingTitles = new Set(existingStrategies.map((s: Strategy) => s.title))

  for (const strategy of DEMO_STRATEGIES) {
    if (existingTitles.has(strategy.title)) {
      continue
    }

    const authorId = userIdMap.get(strategy.username)
    if (!authorId) continue

    const strategyId = await RdbUtil.insertStrategy(
      strategy.title,
      strategy.content,
      strategy.cityId,
      authorId
    )

    if (!strategyId) continue

    // 处理点赞
    if (strategy.likeUsernames && strategy.likeUsernames.length > 0) {
      for (const liker of strategy.likeUsernames) {
        const likerId = userIdMap.get(liker)
        if (likerId) {
          await RdbUtil.toggleStrategyLike(strategyId, likerId)
        }
      }
    }

    if (strategy.likeCount && strategy.likeCount > 0) {
      const extraLikes = strategy.likeCount - (strategy.likeUsernames?.length || 0)
      if (extraLikes > 0) {
        await RdbUtil.updateStrategyLikeCount(strategyId, extraLikes)
      }
    }

    // 处理收藏
    if (strategy.collectUsernames && strategy.collectUsernames.length > 0) {
      for (const collector of strategy.collectUsernames) {
        const collectorId = userIdMap.get(collector)
        if (collectorId) {
          await RdbUtil.toggleStrategyCollect(strategyId, collectorId)
        }
      }
    }
  }

  // 插入演示照片
  const existingPhotoPaths = new Set<string>()
  for (const userId of userIdMap.values()) {
    const photos = await RdbUtil.queryPhotosByUserId(userId)
    photos.forEach((p: Photo) => existingPhotoPaths.add(p.photoPath))
  }

  for (const photo of DEMO_PHOTOS) {
    if (existingPhotoPaths.has(photo.photoPath)) {
      continue
    }

    const ownerId = userIdMap.get(photo.username)
    if (!ownerId) continue

    await RdbUtil.insertPhoto(photo.photoPath, photo.description, photo.cityId, ownerId)
  }

  // 标记演示数据已插入
  await preferences.saveDemoDataInsertedFlag(true)
  console.info('DemoDataSeeder: 演示数据播种完成')
}

/**
 * 清除演示数据标志，用于强制重新加载演示数据（仅用于开发调试）
 */
export async function clearDemoDataFlag(): Promise<void> {
  const preferences: PreferencesUtil = PreferencesUtilInstance
  await preferences.saveDemoDataInsertedFlag(false)
  console.info('DemoDataSeeder: 演示数据标志已清除')
}
