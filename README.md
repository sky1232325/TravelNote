# TravelNote - 鸿蒙原生旅行记录APP

## 项目简介

TravelNote是一款基于鸿蒙系统ArkTS开发的原生旅行记录应用，提供完整的旅行记录、攻略分享、足迹可视化等功能。

### 核心功能

- **用户系统**：用户注册、登录、状态保持
- **目的地浏览**：全国省份城市数据、详细介绍
- **攻略分享**：发布、编辑、删除个人攻略，查看他人攻略
- **图片管理**：上传旅行照片，支持宫格和轮播两种展示模式

# TravelNote

TravelNote 是一个基于 HarmonyOS (ArkTS) 的旅行笔记应用，包含 AI 助手与规划中的高德地图 POI 数据接入能力。高德 POI 的完整集成仍在进行中，当前以本地数据与缓存为主，并在未来迭代中逐步开放实时 POI 增强能力。

---

## 主要功能（当前/愿景）
- 城市/景点/美食列表与详情（当前以本地数据库与缓存为主；高德 POI 实时接入为规划项）
- POI 搜索（本地搜索已就绪；高德 place/text 为后续增强目标）
- POI 详情页：图片、评分、电话、营业时间、简介（静态地图与一键导航属于后续功能）
- AI 路线与推荐（可用本地数据进行推荐；与高德数据的联动为后续目标）
- 本地数据库缓存（三天默认过期）与偏好/收藏（`PreferencesUtil`）

---

## 目录（重要文件）
- `entry/src/main/ets/services/AmapService.ets` — 高德 API 客户端（实现草案/工具函数，POI 集成仍在完善中）
- `entry/src/main/ets/services/DataSourceManager.ets` — 数据源管理（缓存优先）
- `entry/src/main/ets/utils/DataCacheUtil.ets` — 缓存工具（3天过期策略）
- `entry/src/main/ets/pages/CityDetailPage.ets` — 城市详情页（展示本地/缓存数据；高德数据为后续增强）
- `entry/src/main/ets/pages/POIDetailPage.ets` — POI 详情页（当前展示本地/缓存信息；地图与导航为进行中功能）
- `entry/src/main/ets/utils/PreferencesUtil.ets` — 偏好管理（包含收藏 POI 方法）

---

## 开发与编译

项目在 Windows 下使用 DevEco Studio / hvigor 构建。推荐的本地构建步骤：

```powershell
cd D:\ophm\TravelNote
# 使用 DevEco Studio 提供的 node 与 hvigor
&"D:\Program Files\Huawei\DevEco Studio\tools\node\node.exe" "D:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js" --mode module -p module=entry@default -p product=default assembleHap
```

常见构建问题：
- 若报 `Invalid value of 'DEVECO_SDK_HOME'`，需在系统环境变量中正确配置 `DEVECO_SDK_HOME` 指向 DevEco SDK 路径。
- ArkTS 编译器对类型非常严格：避免使用未声明的对象字面量、`any`/`unknown`，静态方法内不要使用 `this` 等。

---

## Amap（高德）配置与说明（规划）
- 高德 API Key 配置文件：`entry/src/main/ets/config/ApiConfig.ets`（已预置配置项）。
- 注意：高德 POI 的完整实时接入和在所有页面的稳定呈现仍在开发中。若设置 `ApiConfig.AMAP_KEY`，部分功能（如静态地图或周边搜索）可能工作，但整体集成仍需测试与完善。

---

## 本地缓存与收藏
- 使用 `DataCacheUtil` 为 POI 搜索/详情提供本地缓存（默认 3 天过期）。
- 收藏功能保存在 `PreferencesUtil` 的 `favorites` 字段，可通过 `addFavoritePOI` / `removeFavoritePOI` / `isFavoritePOI` 操作。

---

## 测试建议
- 基于当前实现，请主要验证本地/缓存数据流程：在真机或模拟器上运行 CityDetailPage，确认本地城市与攻略展示正常。
- 测试收藏按钮：在 POI 详情页切换收藏状态并重启应用确认持久化。
- 检查网络不通时能否回退到本地缓存（`DataSourceManager` 的缓存策略）。
- 高德 API 的端到端测试属于下一步，需在稳定实现后执行。

---

## 下一步愿景
- 完整实现高德 POI 的实时接入：稳定的 `searchPOI` / `getPOIDetail` / `searchAround` 流程，并在页面中无缝回退到本地缓存。
- 在地图视图中展示 POI 分布（地图标注与聚合），并支持一键导航与路径导出。
- AI 推荐导出为可视地图路线，支持在高德地图中打开或分享。
- 性能优化：图片懒加载、列表虚拟化、请求批处理与节流。

---

若需我把以上建议逐项实现（例如地图视图或分享功能），回复要实现的功能项即可。谢谢。
- **开发工具**：DevEco Studio
- **数据存储**：
  - 关系型数据库（RDB）：存储用户、省份、城市、攻略、图片等数据
  - Preferences：存储登录状态、数据初始化标识等轻量级数据
- **UI框架**：鸿蒙原生UI组件

### 项目结构

```
entry/src/main/
├── ets/
│   ├── models/              # 数据模型
│   │   ├── User.ets         # 用户模型
│   │   ├── Province.ets     # 省份模型
│   │   ├── City.ets         # 城市模型
│   │   ├── Strategy.ets     # 攻略模型
│   │   ├── Photo.ets        # 图片模型
│   │   ├── StrategyLike.ets # 点赞模型
│   │   ├── StrategyCollect.ets # 收藏模型
│   │   └── FootPrint.ets    # 足迹模型
│   │
│   ├── utils/               # 工具类
│   │   ├── RdbUtil.ets      # 数据库操作工具
│   │   └── PreferencesUtil.ets # 首选项工具
│   │
│   ├── components/          # 通用组件
│   │   ├── EmptyView.ets    # 空数据提示组件
│   │   ├── LoadingView.ets  # 加载组件
│   │   ├── CommonDialog.ets # 通用对话框
│   │   ├── ProvinceDialog.ets # 省份选择对话框
│   │   └── CityDialog.ets   # 城市选择对话框
│   │
│   └── pages/               # 页面
│       ├── Index.ets        # 入口页
│       ├── WelcomePage.ets  # 欢迎页
│       ├── LoginPage.ets    # 登录页
│       ├── RegisterPage.ets # 注册页
│       ├── MainPage.ets     # 主页框架
│       ├── HomeTab.ets      # 主页Tab
│       ├── CommunityTab.ets # 社区Tab（预留）
│       ├── TravelTab.ets    # 出行Tab
│       ├── MineTab.ets      # 我的Tab
│       ├── ProvinceListPage.ets # 省份列表页
│       ├── CityListPage.ets # 城市列表页
│       ├── CityDetailPage.ets # 城市详情页
│       ├── StrategyDetailPage.ets # 攻略详情页
│       ├── StrategyEditPage.ets # 攻略编辑页
│       ├── PhotoUploadPage.ets # 图片上传页
│       ├── PhotoViewPage.ets # 图片查看页
│       ├── FootPrintPage.ets # 足迹页
│       ├── MyLikesPage.ets  # 我的点赞页
│       ├── MyCollectsPage.ets # 我的收藏页
│       └── SettingsPage.ets # 设置页
│
└── resources/               # 资源文件
    └── base/
        ├── element/
        │   └── string.json  # 字符串资源
        └── profile/
            └── main_pages.json # 页面路由配置
```

## 数据库设计

### 主要数据表

1. **USER** - 用户表
   - userId: 用户ID（主键）
   - username: 用户名（唯一）
   - password: 密码
   - createTime: 注册时间
   - phone: 手机号

2. **PROVINCE** - 省份表
   - provinceId: 省份ID（主键）
   - provinceName: 省份名称

3. **CITY** - 城市表
   - cityId: 城市ID（主键）
   - cityName: 城市名称
   - provinceId: 所属省份ID（外键）
   - cityIntro: 城市简介

4. **STRATEGY** - 攻略表
   - strategyId: 攻略ID（主键）
   - title: 标题
   - content: 内容
   - cityId: 关联城市ID（外键）
   - userId: 作者ID（外键）
   - createTime: 发布时间
   - likeCount: 点赞数

5. **PHOTO** - 图片表
   - photoId: 图片ID（主键）
   - photoPath: 图片路径
   - description: 描述
   - cityId: 关联城市ID（外键）
   - userId: 用户ID（外键）
   - createTime: 上传时间

6. **STRATEGY_LIKES** - 点赞表
   - likeId: 点赞ID（主键）
   - strategyId: 攻略ID（外键）
   - userId: 用户ID（外键）
   - isLiked: 是否点赞
   - likeTime: 点赞时间

7. **STRATEGY_COLLECT** - 收藏表
   - collectId: 收藏ID（主键）
   - strategyId: 攻略ID（外键）
   - userId: 用户ID（外键）
   - isCollected: 是否收藏
   - collectTime: 收藏时间

## 核心功能实现

### 1. 用户认证

- 注册：用户名唯一性校验、密码强度校验
- 登录：用户名密码验证、登录状态保持
- 记住密码：可选保存密码功能

### 2. 数据初始化

首次启动时自动初始化全国省份和主要城市数据，通过Preferences标识避免重复插入。

### 3. 攻略管理

- **发布攻略**：选择城市、输入标题和内容
- **编辑攻略**：仅作者可编辑
- **删除攻略**：仅作者可删除，需二次确认
- **点赞/收藏**：支持点赞和收藏攻略，实时更新状态

### 4. 图片管理

- **上传图片**：从相册选择最多9张图片，关联城市
- **查看图片**：支持宫格和轮播两种模式切换
- **图片描述**：可为图片添加描述文字

### 5. 足迹可视化

- 按省份分组展示用户去过的城市
- 显示每个城市的攻略数量（用🚩表示）和图片数量
- 按攻略数量降序排列城市

### 6. 多表联查

使用SQL JOIN实现复杂查询：
- 攻略列表：关联用户表获取作者信息
- 点赞列表：关联攻略表和用户表
- 足迹统计：多表联合统计用户内容

## 使用说明

### 环境要求

- DevEco Studio 4.0+
- HarmonyOS SDK API 9+
- 鸿蒙模拟器或真机

### 运行步骤

1. 使用DevEco Studio打开项目
2. 等待依赖同步完成
3. 选择目标设备（模拟器或真机）
4. 点击运行按钮

### 首次使用

1. 启动APP，进入欢迎页
2. 点击"注册"按钮创建账号
3. 输入用户名（6-20位）和密码（至少6位，包含字母和数字）
4. 注册成功后返回登录页
5. 输入用户名和密码登录
6. 首次登录会自动初始化省份城市数据

### 主要功能操作

**浏览城市**
- 主页点击热门目的地，或点击"更多"查看所有省份
- 选择省份后查看该省份的城市列表
- 点击城市进入城市详情页

**发布攻略**
- 在城市详情页点击"发布攻略"
- 选择城市（如果从城市详情页进入则自动填充）
- 输入标题和内容
- 点击"发布"按钮

**上传图片**
- 在城市详情页点击"上传图片"
- 点击"+"号从相册选择图片（最多9张）
- 可选添加图片描述
- 点击"发表"按钮

**查看足迹**
- 在主页或个人中心点击"我的足迹"
- 按省份分组查看去过的城市
- 点击城市可跳转到城市详情页

## 技术亮点

1. **完整的数据库设计**：7张关联表，支持复杂的业务逻辑
2. **多表联查优化**：使用SQL JOIN减少查询次数
3. **状态管理**：Preferences和RDB结合，合理分配数据存储
4. **空数据处理**：所有列表页面都有友好的空数据提示
5. **权限管理**：规范申请和使用系统权限
6. **UI/UX设计**：统一的视觉风格和交互体验

## 未来规划

### 功能扩展
- [ ] 社区互动：旅行动态、评论功能
- [ ] 智能推荐：基于用户兴趣的个性化推荐
- [ ] 离线功能：支持离线查看攻略
- [ ] 地图集成：景点定位、路线导航

### 技术升级
- [ ] 分布式能力：多设备数据同步
- [ ] 性能优化：图片懒加载、列表虚拟化
- [ ] 云端同步：支持云端数据备份

## 开发者信息

- **项目名称**：TravelNote
- **版本**：v1.0.0
- **开发平台**：HarmonyOS
- **开发语言**：ArkTS

## 许可证

本项目仅供学习和参考使用。

---

**记录每一段精彩旅程 🚩**
