import http from '@ohos.net.http';

interface ChatMessage {
  role: string;
  content: string;
}

interface ThinkingOption {
  type: 'disabled' | 'enabled';
}

interface ExtraBody {
  thinking: ThinkingOption;
}

interface RequestBody {
  model: string;
  messages: ChatMessage[];
  max_completion_tokens: number;
  temperature: number;
  top_p: number;
  stream: boolean;
  stop: null | string[];
  frequency_penalty: number;
  presence_penalty: number;
  extra_body: ExtraBody;
}

interface ChoiceMessage {
  content: string;
}

interface Choice {
  message: ChoiceMessage;
}

interface ChatApiResponse {
  choices?: Choice[];
}

/**
 * AI服务 - 集成小米MiMo AI
 * 以静态类形式暴露，便于直接调用：AIService.simpleChat(...)
 */
export default class AIService {
  private static apiKey: string = '';
  private static baseUrl: string = 'https://api.xiaomimimo.com/v1';
  // ArkTS 严格类型：保留常量以便未来接入真实网络层
  private static readonly DEFAULT_CONNECT_TIMEOUT: number = 60000;
  private static readonly DEFAULT_READ_TIMEOUT: number = 60000;

  /** 配置 API Key，可在应用启动时调用 */
  static configure(apiKey: string) {
    AIService.apiKey = apiKey;
  }

  /**
   * 发送聊天消息到AI
   */
  static async chat(
    messages: ChatMessage[],
    maxTokens: number = 1024
  ): Promise<string> {
    const requestBody: RequestBody = {
      model: 'mimo-v2-flash',
      messages: messages,
      max_completion_tokens: maxTokens,
      temperature: 0.3,
      top_p: 0.95,
      stream: false,
      stop: null,
      frequency_penalty: 0,
      presence_penalty: 0,
      extra_body: {
        thinking: { type: 'disabled' }
      }
    };

    const response = await AIService.sendRequest(requestBody);
    return AIService.parseResponse(response);
  }

  /**
   * 简单聊天（系统 + 用户）
   */
  static async simpleChat(
    userMessage: string,
    systemMessage: string = '你是MiMo，一个由小米开发的AI助手。'
  ): Promise<string> {
    const messages: ChatMessage[] = [
      { role: 'system', content: systemMessage },
      { role: 'user', content: userMessage }
    ];
    return AIService.chat(messages);
  }

  /** 旅游推荐 */
  static async getTravelRecommendation(location: string): Promise<string> {
    const userMessage = `请为我推荐${location}的旅游景点、美食和住宿建议。`;
    const systemMessage = '你是一个专业的旅游顾问，帮助用户规划旅行。请提供有用、详细的建议。';
    return AIService.simpleChat(userMessage, systemMessage);
  }

  /** 生成旅游策略/攻略 */
  static async generateTravelStrategy(destination: string, days: number): Promise<string> {
    const userMessage = `请为我生成一份${days}天的${destination}旅游攻略，包括景点推荐、用餐建议和行程安排。`;
    const systemMessage = '你是专业旅游策划师，生成详细、实用的旅游攻略。';
    return AIService.simpleChat(userMessage, systemMessage);
  }

  /** 发送HTTP请求 */
  private static async sendRequest(requestBody: RequestBody): Promise<string> {
    // 如果没有配置API Key，返回提示信息
    if (!AIService.apiKey || AIService.apiKey.trim() === '') {
      const mock: ChatApiResponse = {
        choices: [
          { 
            message: { 
              content: '您好！我是MiMo AI助手。\n\n当前使用演示模式，如需使用完整AI功能，请配置API Key。\n\n配置方法：在应用启动时调用 AIService.configure("your-api-key")\n\n您可以访问 https://api.xiaomimimo.com 获取API Key。' 
            } as ChoiceMessage 
          } as Choice
        ]
      };
      return JSON.stringify(mock);
    }

    try {
      // 创建HTTP请求
      const httpRequest = http.createHttp();
      
      // 发送POST请求到MiMo API
      const response = await httpRequest.request(
        `${AIService.baseUrl}/chat/completions`,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${AIService.apiKey}`
          },
          extraData: JSON.stringify(requestBody),
          connectTimeout: AIService.DEFAULT_CONNECT_TIMEOUT,
          readTimeout: AIService.DEFAULT_READ_TIMEOUT
        }
      );

      // 销毁请求对象
      httpRequest.destroy();

      // 检查响应状态
      if (response.responseCode === 200) {
        return response.result as string;
      } else {
        console.error('MiMo API请求失败:', response.responseCode, response.result);
        throw new Error(`API请求失败: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('发送HTTP请求失败:', error);
      // 返回友好的错误提示
      const errorMock: ChatApiResponse = {
        choices: [
          { 
            message: { 
              content: '抱歉，AI服务暂时无法连接。请检查网络连接或稍后重试。\n\n错误信息：' + (error as Error).message 
            } as ChoiceMessage 
          } as Choice
        ]
      };
      return JSON.stringify(errorMock);
    }
  }

  /** 解析API响应 */
  private static parseResponse(responseStr: string): string {
    let response: ChatApiResponse;
    try {
      response = JSON.parse(responseStr) as ChatApiResponse;
    } catch (_e) {
      throw new Error('响应解析失败');
    }
    if (response.choices && response.choices.length > 0) {
      const choice: Choice = response.choices[0];
      if (choice.message && choice.message.content) {
        return choice.message.content;
      }
    }
    throw new Error('无效的API响应格式');
  }

  /** 销毁HTTP连接 */
  static destroy() {
    // 预留方法以保持对外 API 一致性（当前无持久连接可销毁）
  }
}
