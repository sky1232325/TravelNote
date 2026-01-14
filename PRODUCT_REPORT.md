# TravelNote 产品报告

## 一、产品功能介绍

### 1.1 核心功能

**TravelNote** 是一个基于 HarmonyOS 的城市旅游社交应用，集城市探索、足迹记录、内容分享与社交互动为一体。

#### 1.1.1 主要功能模块

##### **首页 - 城市浏览与探索**
- 全国主要城市展示（含省份分类）
- 城市详情页：天气、POI 景点、美食、住宿等信息
- 高德地图 API 集成：实时位置获取、周边 POI 查询
- AI 助手：基于城市上下文的智能推荐

##### **足迹 - 旅行轨迹记录**
- 足迹地图展示：用户访问过的城市在地图上标注
- 足迹详情：包含拍照日期、城市信息、相关策略链接
- 照片库：用户上传的城市照片管理

##### **旅行 - 攻略内容平台**
- 攻略浏览：按城市查看其他用户发布的旅游攻略
- 攻略详情：包含文字描述、点赞、收藏、评论互动
- 发布攻略：用户可创建/编辑自己的旅游策略
- 内容管理：我的攻略、我的收藏、我的点赞统一管理

##### **社区 - 用户互动**
- 用户发现：浏览社区内活跃用户
- 用户主页：查看用户发布的攻略和足迹
- 社交互动：点赞、收藏、关注（架构支持）

##### **个人中心**
- 用户认证：登录/注册
- 个人资料：用户信息编辑、头像上传
- 账号管理：设置、隐私、退出登录
- 数据统计：发布数、粉丝数（数据模型支持）

#### 1.1.2 AI 增强功能

**AI Agent 服务**：集成小米 MiMo AI，支持：
- 城市智能推荐：基于用户兴趣推荐目的地
- 攻略智能生成：辅助用户创建攻略内容
- 自然语言对话：智能客服、旅游咨询

---

## 二、程序概要设计

### 2.1 架构概述

```
┌─────────────────────────────────────────────────────────┐
│              User Interface Layer (UI)                    │
│  Pages: Welcome, Login, MainPage, CityDetail, Strategy..│
└────────────────┬────────────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────────────┐
│           Business Logic Layer (Services)                │
│  DataSourceManager, AIService, AIAgentService, AmapService
└────────────────┬────────────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────────────┐
│              Data Access Layer (Storage)                 │
│  RdbUtil (Relational DB), PreferencesUtil (KV Storage)  │
└─────────────────────────────────────────────────────────┘
```

### 2.2 核心页面流程

```
WelcomePage (启动)
    ↓
LoginPage/RegisterPage (认证)
    ↓
MainPage (主界面-四 Tab 导航)
    ├─ HomeTab → CityListPage → CityDetailPage
    ├─ FootPrintPage → 地图 + 足迹详情
    ├─ TravelTab → CommunityTab (攻略列表) → StrategyDetailPage
    └─ MineTab → ProfilePage, MyCollectsPage, MyLikesPage
```

### 2.3 数据模型

**用户相关**
- `User`: id, username, password, nickname, avatar, bio
- 认证状态：通过 PreferencesUtil 本地存储

**城市与地理**
- `Province`: id, name, shortName
- `City`: id, name, province, latitude, longitude, description
- `POI`: id, name, type (景点/美食/住宿等), city, address, rating

**内容与社交**
- `Strategy`: id, title, content, author, city, createTime, likeCount, collectCount
- `Photo`: id, path, description, city, uploadTime, user
- `FootPrint`: id, user, city, visitDate, photoCount
- `StrategyLike`: strategyId, userId
- `StrategyCollect`: strategyId, userId

### 2.4 关键服务层

| 服务类 | 职责 | 核心方法 |
|--------|------|---------|
| **DataSourceManager** | 数据库和本地存储的统一管理 | initDB(), getCity(), insertStrategy(), etc |
| **AIService** | 与 AI API 通信 | configure(), chat(), generateStrategyContent() |
| **AIAgentService** | AI Agent 业务逻辑 | recommendCities(), generateTravelStrategy() |
| **AmapService** | 高德地图 API 集成 | getNearbyPOI(), searchCity() |
| **RdbUtil** | 关系数据库操作 | 增删改查封装 |
| **PreferencesUtil** | 键值对存储 | saveUser(), getUser() |

---

## 三、软件架构图

### 3.1 系统逻辑架构

```
┌──────────────────────────────────────────────────────────┐
│                   Presentation Layer                      │
│  ┌─────────────┬──────────────┬──────────┬─────────────┐  │
│  │  Home Tab   │ FootPrint Tab│ Travel Tab│  Mine Tab   │  │
│  │ (探索城市)   │ (足迹地图)    │(社区分享) │  (个人中心) │  │
│  └─────────────┴──────────────┴──────────┴─────────────┘  │
└──────────────────┬───────────────────────────────────────┘
                   │
┌──────────────────▼───────────────────────────────────────┐
│                  Business Logic Layer                     │
│  ┌──────────────┐  ┌──────────┐  ┌─────────────────┐    │
│  │ DataSource   │  │ AI       │  │ Amap POI        │    │
│  │ Manager      │  │ Service  │  │ Service         │    │
│  └──────────────┘  └──────────┘  └─────────────────┘    │
│  ┌──────────────────────────────────────────────────┐    │
│  │        AI Agent Service (推荐、生成、对话)          │    │
│  └──────────────────────────────────────────────────┘    │
└──────────────────┬───────────────────────────────────────┘
                   │
┌──────────────────▼───────────────────────────────────────┐
│                  Data Access Layer                       │
│  ┌─────────────────┐       ┌──────────────────┐         │
│  │  RDB Util       │       │ Preferences Util │         │
│  │ (关系数据库)     │       │  (本地 KV 存储)   │         │
│  └─────────────────┘       └──────────────────┘         │
│  ┌─────────────────────────────────────────────┐         │
│  │  HarmonyOS Relational Database + Preferences│         │
│  └─────────────────────────────────────────────┘         │
└──────────────────────────────────────────────────────────┘
```

### 3.2 数据流示例：用户查看城市攻略

```
用户点击城市
    ↓
CityDetailPage 加载
    ↓
DataSourceManager.getCityStrategies(cityId)
    ↓
RdbUtil 查询本地数据库
    ↓
返回攻略列表，渲染UI
    ↓
用户点赞攻略
    ↓
调用 insertStrategyLike(strategyId, userId)
    ↓
更新本地 DB，刷新 UI
```

### 3.3 核心交互流程

**用户上传照片并发布攻略**

```
PhotoUploadPage
    ↓ 选择图片 + 输入描述
    ↓
上传至本地存储 (Photo 表)
    ↓
PublishStrategyPage
    ↓ 输入标题、内容或点击 "AI 辅助"
    ↓ (可选) AIService.generateContent() 获取建议
    ↓
用户编辑、确认
    ↓
插入 Strategy 表 + 关联 Photo
    ↓
跳转到 StrategyDetailPage 展示
```

---

## 四、技术亮点

### 4.1 **HarmonyOS 原生框架 + ArkTS 完整应用**

**价值**：
- 国产操作系统最佳实践应用
- 原生高性能 UI 框架，启动快
- 完整生命周期管理

**实现**：
- 使用 HarmonyOS UIAbility 作为应用生命周期容器
- ArkTS 强类型特性确保代码安全性
- 自定义组件 (CustomComponent) 实现高复用性

**代码示例**：
```typescript
@Entry
@Component
struct CityListPage {
  @State cities: City[] = [];
  
  onPageShow(): void {
    // 页面显示时加载数据
    this.loadCities();
  }
  
  build() {
    // 响应式 UI 构建
    List({ scroller: this.scroller }) {
      ForEach(this.cities, (city: City) => {
        CityItem({ city: city })
      })
    }
  }
}
```

---

### 4.2 **AI Agent 智能推荐引擎**

**价值**：
- 个性化推荐城市和攻略内容
- AI 辅助生成旅游攻略
- 自然语言对话辅助用户

**实现原理**：
1. **集成小米 MiMo AI API**（云端推理）
2. **上下文增强**：将用户已访问城市、兴趣标签作为 prompt 前置条件
3. **流式对话**：支持流式输出，优化用户体验

**核心代码**：
```typescript
export default class AIAgentService {
  // 推荐城市
  static async recommendCities(userProfile: UserProfile): Promise<City[]> {
    const prompt = `基于用户已访问城市: ${userProfile.visitedCities}，
                   兴趣: ${userProfile.interests}，
                   推荐5个未访问的中国城市，考虑季节、交通便利度`;
    const response = await AIService.simpleChat(prompt);
    // 解析 AI 响应，返回城市列表
    return parseAIResponse(response);
  }

  // 攻略生成
  static async generateStrategyOutline(city: City, theme: string): Promise<string> {
    const prompt = `为${city.name}生成一篇${theme}主题的3天旅游攻略，
                   包括景点推荐、餐饮、住宿建议。格式为 Markdown`;
    return AIService.chat(prompt);
  }
}
```

**适用场景**：
- 新用户冷启动推荐
- 攻略创作助手
- 旅游咨询对话

---

### 4.3 **高德地图 POI 动态加载与离线支持**

**价值**：
- 实时周边景点、餐饮发现
- 支持离线地图缓存
- 精确位置信息

**实现原理**：
1. **按需加载 POI**：用户进入城市详情时，调用高德 API 加载附近 20 个 POI
2. **智能缓存**：缓存 3 天内的 POI 数据，减少 API 调用
3. **多类型分类**：景点、美食、住宿、购物、娱乐分类展示

```typescript
export default class AmapService {
  // 获取周边 POI
  static async getNearbyPOI(
    city: City,
    type: POIType
  ): Promise<POI[]> {
    const cacheKey = `poi_${city.id}_${type}`;
    
    // 检查缓存
    const cached = PreferencesUtilInstance.get(cacheKey);
    if (cached && !isExpired(cached)) {
      return JSON.parse(cached);
    }
    
    // 调用高德 API
    const pois = await this.callAmapAPI(
      `/v3/place/nearby`,
      {
        location: `${city.longitude},${city.latitude}`,
        keywords: mapPOIType(type),
        pagesize: 20
      }
    );
    
    // 存入缓存，设置过期时间
    PreferencesUtilInstance.put(cacheKey, JSON.stringify(pois), 3); // 3天过期
    return pois;
  }
}
```

---

### 4.4 **本地关系数据库 + KV 存储混合架构**

**价值**：
- 支持复杂查询（策略搜索、攻略排序）
- 快速 KV 存储（用户登录态、本地配置）
- 无网络依赖，离线可用

**实现**：
- **RDB**：存储结构化数据（User, City, Strategy, Photo 等）
- **Preferences**：存储键值对（登录令牌、用户偏好、API 配置）

```typescript
// 混合查询示例：获取用户收藏的城市策略
async getUserCollectedStrategies(userId: string): Promise<Strategy[]> {
  // 先从 RDB 查询收藏记录
  const collects = await RdbUtil.query(
    'StrategyCollect',
    { userId: userId }
  );
  
  const strategyIds = collects.map(c => c.strategyId);
  
  // 再查询策略详情
  const strategies = await RdbUtil.query(
    'Strategy',
    { id: { $in: strategyIds } }
  );
  
  return strategies;
}
```

---

### 4.5 **高效的消息驱动与状态管理**

**值**：
- 页面间数据共享无需传参
- 全局状态可追踪
- 减少 props drilling

**实现**：
使用 ArkTS `@AppStorage` 和 `@State` 装饰器实现响应式状态管理

```typescript
// 全局共享状态
AppStorage.SetOrCreate('currentUser', new User());
AppStorage.SetOrCreate('currentCity', null);

// 页面订阅状态变化
@Entry
@Component
struct CityDetailPage {
  @StorageLink('currentCity') currentCity?: City;
  
  build() {
    // currentCity 变化自动触发 UI 更新
    Text(this.currentCity?.name).fontSize(24)
  }
}
```

---

### 4.6 **自定义对话框与模态窗口系统**

**价值**：
- 统一的 UI 交互风格
- 模块化的弹窗组件
- 支持异步回调

**实现**：
```typescript
// 城市选择对话框 - 可复用组件
@Component
export struct ProvinceDialog {
  @Prop provinces: Province[];
  onConfirm?: (province: Province) => void;
  
  build() {
    Column() {
      // 列表展示
      List() { /* ... */ }
      // 确认/取消按钮
      Button('确定')
        .onClick(() => this.onConfirm?.(selected))
    }
  }
}

// 在任何页面使用
struct MyPage {
  @State showDialog = false;
  
  build() {
    // 绑定对话框
    if (this.showDialog) {
      ProvinceDialog({
        provinces: this.provinces,
        onConfirm: (p) => { /* 处理选择 */ }
      })
    }
  }
}
```

---

## 五、技术栈总结

| 层级 | 技术 | 版本/特点 |
|------|------|---------|
| **UI 框架** | HarmonyOS ArkUI | 原生高性能，声明式 |
| **编程语言** | ArkTS | 强类型 TypeScript 超集 |
| **存储** | Relational DB + Preferences | 结构化 + 配置存储 |
| **外部 API** | 高德地图 API v3 | 实时 POI 查询 |
| **AI 集成** | 小米 MiMo AI API | 推荐 + 生成 + 对话 |
| **图片处理** | HarmonyOS Image Kit | 本地图片选择 + 上传 |
| **权限管理** | 动态权限声明 | 定位、存储、网络 |

---

## 六、应用亮点总结

✨ **国产化优先**：完全基于 HarmonyOS，展示开源系统的完整生态  
✨ **AI 赋能内容**：智能推荐 + 辅助生成，提升用户创作效率  
✨ **地理位置服务**：融合高德 POI，提供实时周边发现  
✨ **社交与分享**：攻略发布、点赞收藏、用户互动的完整闭环  
✨ **离线可用**：本地数据库支持无网络访问  
✨ **高效性能**：原生编译，响应速度快

---

## 七、后续迭代方向（可选）

1. **社交深化**：用户关注、评论系统、内容审核
2. **数据可视化**：用户足迹热力图、城市数据看板
3. **内容推荐算法**：基于行为的协同过滤推荐
4. **离线地图**：集成离线地图包，完全离线可用
5. **云同步**：用户数据云端备份与多端同步
6. **内容审核**：UGC 内容的自动审核

---

**报告生成时间**：2026 年 1 月 14 日  
**项目类型**：HarmonyOS 原生应用  
**主要贡献者**：TravelNote 开发团队
