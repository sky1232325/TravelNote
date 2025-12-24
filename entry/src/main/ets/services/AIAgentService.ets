import AIService from './AIService';
import RdbUtil from '../utils/RdbUtil';
import PreferencesUtil from '../utils/PreferencesUtil';
import DataSourceManager from './DataSourceManager';
import router from '@ohos.router';
import { City } from '../models/City';
import { Strategy } from '../models/Strategy';
import { POI } from '../models/POI';

/**
 * AI可执行的操作类型
 */
export enum AgentActionType {
  PUBLISH_STRATEGY = 'publish_strategy',
  ADD_SCHEDULE = 'add_schedule',
  OPTIMIZE_POST = 'optimize_post',
  SEARCH_CITY = 'search_city',
  RECOMMEND_ROUTE = 'recommend_route',
  QUERY_STRATEGY = 'query_strategy',
  NAVIGATE_TO_PAGE = 'navigate_to_page',
}

/**
 * 消息对象
 */
export class ChatMessage {
  role: string = '';
  content: string = '';

  constructor(role: string, content: string) {
    this.role = role;
    this.content = content;
  }
}

/**
 * AI Agent操作参数
 */
export class AgentAction {
  type: AgentActionType = AgentActionType.PUBLISH_STRATEGY;
  params: Record<string, string> = {};
  description: string = '';
  needsConfirmation: boolean = false;

  constructor(type: AgentActionType, params: Record<string, string>, description: string, needsConfirmation: boolean) {
    this.type = type;
    this.params = params;
    this.description = description;
    this.needsConfirmation = needsConfirmation;
  }
}

/**
 * AI Agent执行结果
 */
export class AgentResult {
  success: boolean = false;
  message: string = '';
  data?: Record<string, Object> = undefined;
  action?: AgentAction = undefined;

  constructor(success: boolean, message: string, data?: Record<string, Object>, action?: AgentAction) {
    this.success = success;
    this.message = message;
    this.data = data;
    this.action = action;
  }
}

/**
 * AI Agent服务
 * 让AI不仅能回答问题，还能执行实际操作
 */
export class AIAgentService {
  
  /**
   * 系统提示词 - 定义AI Agent的能力
   */
  private static readonly AGENT_SYSTEM_PROMPT = `你是MiMo，一个智能旅游助手Agent，不仅可以回答问题，还能帮助用户执行操作。

你可以执行以下操作：

1. **发表攻略** (publish_strategy)
   - 当用户说"帮我写一篇XX的攻略"、"发表一篇关于XX的游记"
   - 参数：title(标题), content(内容), cityName(城市名)
   
2. **添加日程** (add_schedule)
   - 当用户说"添加日程"、"记录我的行程"、"提醒我XX"
   - 参数：title(标题), time(时间), location(地点), notes(备注)
   
3. **优化发文** (optimize_post)
   - 当用户说"优化这段文字"、"润色一下"、"改写这段内容"
   - 参数：originalText(原文), style(风格，如：专业/轻松/文艺)

4. **搜索城市** (search_city)
   - 当用户说"搜索XX城市"、"查找XX"
   - 参数：cityName(城市名)

5. **推荐路线** (recommend_route)
   - 当用户说"推荐XX天的路线"、"规划行程"
   - 参数：destination(目的地), days(天数)

6. **查询攻略** (query_strategy)
   - 当用户说"看看XX的攻略"、"有没有XX的游记"
   - 参数：cityName(城市名)

7. **导航页面** (navigate_to_page)
   - 当用户说"打开XX页面"、"去XX"
   - 参数：pageName(页面名称：主页/社区/我的/搜索/城市列表)

**重要规则：**
- 当识别到用户意图需要执行操作时，必须在回复的最后添加操作标记
- 操作标记格式：[ACTION:操作类型|参数1=值1|参数2=值2]
- 先回答用户的问题，再添加操作标记
- 如果需要更多信息才能执行，先询问用户

**示例：**
用户："帮我写一篇杭州西湖的攻略"
回复："好的，我来为您创建一篇杭州西湖的攻略。

杭州西湖是中国最著名的景点之一，以秀美的湖光山色闻名。主要景点包括：
- 断桥残雪：冬季赏雪的好去处
- 雷峰塔：可以俯瞰西湖全景
- 三潭印月：西湖的标志性景观
...

[ACTION:publish_strategy|title=杭州西湖游玩攻略|cityName=杭州|content=详细内容...]"

用户："优化这段话：今天去了西湖很漂亮"
回复："我来帮您优化这段文字，让它更生动优雅。

优化后：今日踏访西湖，只见碧波荡漾，柳絮飘飞，湖光山色美不胜收，令人流连忘返。

[ACTION:optimize_post|originalText=今天去了西湖很漂亮|style=文艺]"

现在开始，请识别用户意图并适时执行操作。`;

  /**
   * 智能对话 - 支持Agent功能
   */
  static async agentChat(userMessage: string, conversationHistory?: ChatMessage[]): Promise<AgentResult> {
    try {
      const systemMsg = new ChatMessage('system', AIAgentService.AGENT_SYSTEM_PROMPT);
      const messages: ChatMessage[] = [systemMsg];

      // 添加历史对话（最多保留最近5轮）
      if (conversationHistory && conversationHistory.length > 0) {
        const recentHistory = conversationHistory.slice(-10);
        messages.push(...recentHistory);
      }

      // 添加当前用户消息
      const userMsg = new ChatMessage('user', userMessage);
      messages.push(userMsg);

      // 转换为AI服务所需格式
      const aiMessages: ChatMessage[] = [];
      for (let i = 0; i < messages.length; i++) {
        const msg = new ChatMessage(messages[i].role, messages[i].content);
        aiMessages.push(msg);
      }

      // 调用AI服务
      const response = await AIService.chat(aiMessages, 2048);

      // 解析响应，提取操作标记
      const result = AIAgentService.parseAgentResponse(response);

      return result;
    } catch (error) {
      console.error('Agent对话失败:', error);
      return new AgentResult(false, '抱歉，AI服务暂时不可用，请稍后重试。');
    }
  }

  /**
   * 解析AI响应，提取操作指令
   */
  private static parseAgentResponse(response: string): AgentResult {
    const actionPattern = /\[ACTION:([\w_]+)\|(.*?)\]/;
    const match = response.match(actionPattern);

    if (!match) {
      return new AgentResult(true, response);
    }

    const actionType = match[1] as string;
    const paramsStr = match[2];
    const params: Record<string, string> = {};

    const paramPairs = paramsStr.split('|');
    for (let i = 0; i < paramPairs.length; i++) {
      const pair = paramPairs[i];
      const eqIndex = pair.indexOf('=');
      if (eqIndex > 0) {
        const key = pair.substring(0, eqIndex);
        const value = pair.substring(eqIndex + 1);
        params[key] = value;
      }
    }

    const message = response.replace(actionPattern, '').trim();

    const actionTypeEnum = AIAgentService.stringToActionType(actionType);
    const action = new AgentAction(
      actionTypeEnum,
      params,
      AIAgentService.getActionDescription(actionTypeEnum, params),
      AIAgentService.needsConfirmation(actionTypeEnum)
    );

    return new AgentResult(true, message, undefined, action);
  }

  /**
   * 字符串转ActionType
   */
  private static stringToActionType(typeStr: string): AgentActionType {
    switch (typeStr) {
      case 'publish_strategy':
        return AgentActionType.PUBLISH_STRATEGY;
      case 'add_schedule':
        return AgentActionType.ADD_SCHEDULE;
      case 'optimize_post':
        return AgentActionType.OPTIMIZE_POST;
      case 'search_city':
        return AgentActionType.SEARCH_CITY;
      case 'recommend_route':
        return AgentActionType.RECOMMEND_ROUTE;
      case 'query_strategy':
        return AgentActionType.QUERY_STRATEGY;
      case 'navigate_to_page':
        return AgentActionType.NAVIGATE_TO_PAGE;
      default:
        return AgentActionType.PUBLISH_STRATEGY;
    }
  }

  /**
   * 执行Agent操作
   */
  static async executeAction(action: AgentAction): Promise<AgentResult> {
    try {
      switch (action.type) {
        case AgentActionType.PUBLISH_STRATEGY:
          return await AIAgentService.executePublishStrategy(action.params);

        case AgentActionType.ADD_SCHEDULE:
          return await AIAgentService.executeAddSchedule(action.params);

        case AgentActionType.OPTIMIZE_POST:
          return await AIAgentService.executeOptimizePost(action.params);

        case AgentActionType.SEARCH_CITY:
          return await AIAgentService.executeSearchCity(action.params);

        case AgentActionType.RECOMMEND_ROUTE:
          return await AIAgentService.executeRecommendRoute(action.params);

        case AgentActionType.QUERY_STRATEGY:
          return await AIAgentService.executeQueryStrategy(action.params);

        case AgentActionType.NAVIGATE_TO_PAGE:
          return await AIAgentService.executeNavigateToPage(action.params);

        default:
          const errorResult = new AgentResult(
            false,
            `未知的操作类型: ${action.type}`,
            undefined,
            undefined
          );
          return errorResult;
      }
    } catch (error) {
      console.error('执行操作失败:', error);
      const errorResult = new AgentResult(
        false,
        `执行操作失败: ${(error as Error).message}`,
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：发表攻略
   */
  private static async executePublishStrategy(params: Record<string, string>): Promise<AgentResult> {
    const title = params['title'];
    const content = params['content'];
    const cityName = params['cityName'];

    if (!title || !content || !cityName) {
      const errorResult = new AgentResult(
        false,
        '缺少必要参数：标题、内容或城市名称',
        undefined,
        undefined
      );
      return errorResult;
    }

    try {
      // 获取当前用户
      const loginState = await PreferencesUtil.getLoginState();
      if (!loginState.isLogin) {
        const errorResult = new AgentResult(
          false,
          '请先登录后再发表攻略',
          undefined,
          undefined
        );
        return errorResult;
      }

      // 查找城市ID
      const cities = await RdbUtil.queryCitiesByProvinceId('');
      let cityId: string = '';
      for (let i = 0; i < cities.length; i++) {
        if (cities[i].cityName === cityName) {
          cityId = cities[i].cityId.toString();
          break;
        }
      }

      if (cityId === '') {
        const errorResult = new AgentResult(
          false,
          `未找到城市: ${cityName}`,
          undefined,
          undefined
        );
        return errorResult;
      }

      // 插入攻略
      const strategyId = await RdbUtil.insertStrategy(
        title,
        content,
        cityId,
        loginState.userId
      );

      if (strategyId) {
        const dataMap: Record<string, string> = {
          'strategyId': strategyId.toString(),
          'title': title
        };
        const successResult = new AgentResult(
          true,
          `✅ 攻略《${title}》已成功发表！`,
          dataMap,
          undefined
        );
        return successResult;
      } else {
        const errorResult = new AgentResult(
          false,
          '发表攻略失败，请稍后重试',
          undefined,
          undefined
        );
        return errorResult;
      }
    } catch (error) {
      console.error('发表攻略失败:', error);
      const errorResult = new AgentResult(
        false,
        `发表失败: ${(error as Error).message}`,
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：添加日程
   */
  private static async executeAddSchedule(params: Record<string, string>): Promise<AgentResult> {
    const title = params['title'];
    const time = params['time'];
    const location = params['location'];
    const notes = params['notes'] || '';

    // TODO: 实现日程管理功能
    // 这里返回模拟结果
    const dataMap: Record<string, string> = {
      'title': title,
      'time': time,
      'location': location,
      'notes': notes
    };
    const result = new AgentResult(
      true,
      `📅 日程已添加：\n标题：${title}\n时间：${time}\n地点：${location}\n备注：${notes}`,
      dataMap,
      undefined
    );
    return result;
  }

  /**
   * 执行：优化发文
   */
  private static async executeOptimizePost(params: Record<string, string>): Promise<AgentResult> {
    const originalText = params['originalText'];
    const style = params['style'] || '专业';

    try {
      // 使用AI优化文本
      const prompt = `请帮我优化以下文字，风格：${style}\n\n原文：${originalText}\n\n请直接返回优化后的文字，不要额外说明。`;
      const optimizedText = await AIService.simpleChat(prompt, '你是一个专业的文字编辑，擅长润色和改写。');

      const dataMap: Record<string, string> = {
        'originalText': originalText,
        'optimizedText': optimizedText,
        'style': style
      };
      const result = new AgentResult(
        true,
        `✨ 文字已优化（${style}风格）：\n\n${optimizedText}`,
        dataMap,
        undefined
      );
      return result;
    } catch (error) {
      const errorResult = new AgentResult(
        false,
        '文字优化失败，请稍后重试',
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：搜索城市
   */
  private static async executeSearchCity(params: Record<string, string>): Promise<AgentResult> {
    const cityName = params['cityName'];

    try {
      const cities = await RdbUtil.queryCitiesByProvinceId('');
      const matchedCities: City[] = [];
      for (let i = 0; i < cities.length; i++) {
        const city = cities[i];
        if (city.cityName.includes(cityName) || cityName.includes(city.cityName)) {
          matchedCities.push(city);
        }
      }

      if (matchedCities.length === 0) {
        const errorResult = new AgentResult(
          false,
          `未找到与"${cityName}"相关的城市`,
          undefined,
          undefined
        );
        return errorResult;
      }

      // 导航到城市列表页面
      router.pushUrl({
        url: 'pages/CityListPage',
        params: { searchKeyword: cityName }
      });

      const dataMap: Record<string, string> = {
        'cityCount': matchedCities.length.toString(),
        'cityName': cityName
      };
      const result = new AgentResult(
        true,
        `🔍 找到 ${matchedCities.length} 个相关城市，正在为您打开...`,
        dataMap,
        undefined
      );
      return result;
    } catch (error) {
      const errorResult = new AgentResult(
        false,
        '搜索失败，请稍后重试',
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：推荐路线（使用真实POI数据）
   */
  private static async executeRecommendRoute(params: Record<string, string>): Promise<AgentResult> {
    const destination = params['destination'];
    const daysStr = params['days'];
    const days = parseInt(daysStr);

    try {
      // 1. 获取真实景点和美食数据
      const attractions = await DataSourceManager.getCityAttractions(destination);
      const foods = await DataSourceManager.getCityFood(destination);

      // 2. 如果有真实数据，基于真实数据生成路线
      if (attractions.length > 0 || foods.length > 0) {
        let attractionInfo = '';
        
        // 构建景点信息
        if (attractions.length > 0) {
          attractionInfo += '📍 热门景点：\n';
          const maxAttractions = Math.min(10, attractions.length);
          for (let i = 0; i < maxAttractions; i++) {
            const poi = attractions[i];
            const rating = poi.rating > 0 ? `${poi.rating}分` : '暂无评分';
            attractionInfo += `${i + 1}. ${poi.name}（${rating}）- ${poi.address}\n`;
          }
        }

        // 构建美食信息
        if (foods.length > 0) {
          attractionInfo += '\n🍽️ 推荐美食：\n';
          const maxFoods = Math.min(5, foods.length);
          for (let i = 0; i < maxFoods; i++) {
            const poi = foods[i];
            const price = poi.price || '人均未知';
            attractionInfo += `${i + 1}. ${poi.name}（${price}）- ${poi.address}\n`;
          }
        }

        // 3. 让AI基于真实数据生成路线
        const prompt = `请为${destination}设计${days}天旅游路线。\n\n以下是真实的景点和美食信息：\n\n${attractionInfo}\n\n要求：\n1. 合理安排每天的游览景点和用餐地点\n2. 考虑地理位置，减少往返\n3. 包含休息时间\n4. 格式清晰，分天说明`;
        
        const route = await AIService.simpleChat(prompt, '你是专业的旅游规划师，擅长根据实际情况设计旅游路线。');

        const dataMap: Record<string, string> = {
          'destination': destination,
          'days': daysStr,
          'route': route,
          'attractionCount': attractions.length.toString(),
          'foodCount': foods.length.toString()
        };
        
        const result = new AgentResult(
          true,
          `🗺️ ${destination} ${days}天路线推荐（基于${attractions.length}个景点和${foods.length}家美食）：\n\n${route}`,
          dataMap,
          undefined
        );
        return result;
      } else {
        // 4. 没有真实数据时，使用AI纯推荐
        const route = await AIService.generateTravelStrategy(destination, days);
        const dataMap: Record<string, string> = {
          'destination': destination,
          'days': daysStr,
          'route': route
        };
        const result = new AgentResult(
          true,
          `🗺️ ${destination} ${days}天路线推荐：\n\n${route}\n\n💡 提示：配置高德API Key可获取更精准的路线推荐`,
          dataMap,
          undefined
        );
        return result;
      }
    } catch (error) {
      // Fallback to AI-only mode
      const route = await AIService.generateTravelStrategy(destination, days);
      const dataMap: Record<string, string> = {
        'destination': destination,
        'days': daysStr,
        'route': route
      };
      const errorResult = new AgentResult(
        true,
        `🗺️ ${destination} ${days}天路线推荐：\n\n${route}`,
        dataMap,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：查询攻略
   */
  private static async executeQueryStrategy(params: Record<string, string>): Promise<AgentResult> {
    const cityName = params['cityName'];

    try {
      // 查找城市
      const cities = await RdbUtil.queryCitiesByProvinceId('');
      let foundCity: City | null = null;
      for (let i = 0; i < cities.length; i++) {
        if (cities[i].cityName === cityName) {
          foundCity = cities[i];
          break;
        }
      }

      if (!foundCity) {
        const errorResult = new AgentResult(
          false,
          `未找到城市: ${cityName}`,
          undefined,
          undefined
        );
        return errorResult;
      }

      // 查询攻略
      const strategies = await RdbUtil.queryStrategiesByCityId(foundCity.cityId);

      if (strategies.length === 0) {
        const result = new AgentResult(
          true,
          `暂无${cityName}的攻略，您可以成为第一个发表攻略的人！`,
          undefined,
          undefined
        );
        return result;
      }

      // 导航到城市详情页
      router.pushUrl({
        url: 'pages/CityDetailPage',
        params: { city: foundCity }
      });

      const dataMap: Record<string, string> = {
        'cityName': cityName,
        'strategyCount': strategies.length.toString()
      };
      const result = new AgentResult(
        true,
        `📖 找到 ${strategies.length} 篇${cityName}的攻略，正在为您打开...`,
        dataMap,
        undefined
      );
      return result;
    } catch (error) {
      const errorResult = new AgentResult(
        false,
        '查询攻略失败，请稍后重试',
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 执行：导航到页面
   */
  private static async executeNavigateToPage(params: Record<string, string>): Promise<AgentResult> {
    const pageName = params['pageName'];

    const pageMap: Record<string, string> = {
      '主页': 'pages/IndexPage',
      '社区': 'pages/CommunityTab',
      '我的': 'pages/ProfileTab',
      '搜索': 'pages/SearchPage',
      '城市列表': 'pages/CityListPage',
      '省份列表': 'pages/ProvinceListPage',
    };

    const pageUrl = pageMap[pageName];
    if (!pageUrl) {
      const errorResult = new AgentResult(
        false,
        `未找到页面: ${pageName}`,
        undefined,
        undefined
      );
      return errorResult;
    }

    try {
      router.pushUrl({ url: pageUrl });
      const result = new AgentResult(
        true,
        `📱 正在打开${pageName}页面...`,
        undefined,
        undefined
      );
      return result;
    } catch (error) {
      const errorResult = new AgentResult(
        false,
        '页面导航失败，请稍后重试',
        undefined,
        undefined
      );
      return errorResult;
    }
  }

  /**
   * 获取操作描述
   */
  private static getActionDescription(type: AgentActionType, params: Record<string, string>): string {
    switch (type) {
      case AgentActionType.PUBLISH_STRATEGY:
        return `发表攻略：${params['title']}`;
      case AgentActionType.ADD_SCHEDULE:
        return `添加日程：${params['title']}`;
      case AgentActionType.OPTIMIZE_POST:
        return `优化文字（${params['style']}风格）`;
      case AgentActionType.SEARCH_CITY:
        return `搜索城市：${params['cityName']}`;
      case AgentActionType.RECOMMEND_ROUTE:
        return `推荐${params['destination']}的${params['days']}天路线`;
      case AgentActionType.QUERY_STRATEGY:
        return `查询${params['cityName']}的攻略`;
      case AgentActionType.NAVIGATE_TO_PAGE:
        return `打开${params['pageName']}页面`;
      default:
        return '未知操作';
    }
  }

  /**
   * 判断操作是否需要用户确认
   */
  private static needsConfirmation(type: AgentActionType): boolean {
    // 发表攻略需要确认，其他操作自动执行
    return type === AgentActionType.PUBLISH_STRATEGY || type === AgentActionType.ADD_SCHEDULE;
  }
}

export default AIAgentService;
