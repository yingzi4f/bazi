import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bazi_info.dart';
import 'deepseek_prompts.dart';
import 'bazi_api_service.dart';
import 'shishen_calculator.dart';
import 'storage_service.dart';

class DeepSeekApiService {
  static const String baseUrl = 'https://api.deepseek.com/v1';
  static const String model = 'deepseek-chat';

  String? _apiKey;
  String? _currentConversationId;
  List<Map<String, String>> _conversationHistory = [];

  // 单例模式
  static final DeepSeekApiService _instance = DeepSeekApiService._internal();
  factory DeepSeekApiService() => _instance;
  DeepSeekApiService._internal();

  /// 过滤Markdown符号（# 和 *）
  String _filterMarkdownSymbols(String text) {
    return text
        .replaceAll(RegExp(r'#{1,6}\s*'), '') // 移除标题符号 (#, ##, ### 等)
        .replaceAll(RegExp(r'\*{1,3}'), '') // 移除星号 (*, **, ***)
        .replaceAll(RegExp(r'\n\s*\n'), '\n') // 合并多个换行为单个换行
        .trim(); // 移除首尾空白
  }

  /// 从设置中加载API密钥
  Future<void> loadApiKeyFromSettings() async {
    try {
      final settings = await StorageService.getAppSettings();
      _apiKey = settings['apiKey'] as String?;
    } catch (error) {
      print('无法从设置中加载API密钥: $error');
    }
  }

  /// 设置API密钥
  void setApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  /// 检查是否配置了API密钥
  bool hasApiKey() {
    return _apiKey != null && _apiKey!.trim().isNotEmpty;
  }

  /// 检查是否启用了离线模式
  Future<bool> isOfflineMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('offlineMode') ?? false;
    } catch (error) {
      return false;
    }
  }

  /// 测试网络连接
  Future<bool> testNetworkConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/models'),
            headers: {'Authorization': 'Bearer $_apiKey'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200 ||
          response.statusCode == 401; // 401表示API密钥问题，但网络连接正常
    } catch (error) {
      print('网络连接测试失败: $error');
      return false;
    }
  }

  /// 网络诊断
  Future<Map<String, dynamic>> diagnoseNetwork() async {
    final result = <String, dynamic>{
      'canReachDeepSeek': false,
      'canReachGoogle': false,
      'error': null,
    };

    try {
      // 测试DeepSeek连接
      final deepseekResponse = await http
          .get(
            Uri.parse('$baseUrl/models'),
            headers: {'Authorization': 'Bearer test'},
          )
          .timeout(const Duration(seconds: 5));
      result['canReachDeepSeek'] = true;
    } catch (error) {
      result['deepseekError'] = error.toString();
    }

    try {
      // 测试Google连接（检查基本网络）
      final googleResponse = await http
          .get(Uri.parse('https://www.google.com'))
          .timeout(const Duration(seconds: 5));
      result['canReachGoogle'] = googleResponse.statusCode == 200;
    } catch (error) {
      result['googleError'] = error.toString();
    }

    return result;
  }

  /// 创建新的对话会话
  String createNewConversation() {
    _currentConversationId = DateTime.now().millisecondsSinceEpoch.toString();
    _conversationHistory.clear();
    return _currentConversationId!;
  }

  /// 添加消息到对话历史
  void addMessage(String role, String content) {
    _conversationHistory.add({'role': role, 'content': content});
  }

  /// 发送请求到DeepSeek API
  Future<String> sendRequest(
    List<Map<String, String>> messages, {
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async {
    // 检查是否启用离线模式
    if (await isOfflineMode()) {
      throw Exception('离线模式已启用，将使用模拟数据');
    }

    // 重新加载API密钥
    await loadApiKeyFromSettings();

    if (!hasApiKey()) {
      throw Exception('API密钥未设置，请在设置页面配置API密钥');
    }

    return await _makeApiRequest(
      messages,
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }

  /// 测试API连接（不检查设置，直接使用当前实例的API密钥）
  Future<String> testApiConnection(
    List<Map<String, String>> messages, {
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async {
    if (!hasApiKey()) {
      throw Exception('API密钥未设置');
    }

    // 验证消息格式
    if (messages.isEmpty) {
      throw Exception('测试消息不能为空');
    }

    for (final message in messages) {
      if (!message.containsKey('role') || !message.containsKey('content')) {
        throw Exception('消息格式错误：缺少role或content字段');
      }
    }

    try {
      print('开始API测试，使用密钥: ${_apiKey!.substring(0, 8)}...');
      final startTime = DateTime.now();

      final result = await _makeApiRequest(
        messages,
        temperature: temperature,
        maxTokens: maxTokens,
      );

      final duration = DateTime.now().difference(startTime);
      print('API测试成功，耗时: ${duration.inMilliseconds}ms');

      return result;
    } catch (error) {
      print('API测试失败: $error');

      // 在Web环境中，提供更友好的错误信息
      final errorStr = error.toString();
      if (errorStr.contains('ClientException') || errorStr.contains('CORS')) {
        throw Exception('浏览器安全限制（CORS）。这是正常现象，实际使用时API调用会正常工作。');
      } else if (errorStr.contains('TimeoutException') ||
          errorStr.contains('timeout')) {
        throw Exception('API调用超时（30秒）。可能需要科学上网工具或稍后重试。');
      } else if (errorStr.contains('SocketException')) {
        throw Exception('网络连接失败。请检查网络连接或使用科学上网工具。');
      }
      rethrow;
    }
  }

  /// 实际的API请求方法，带重试机制
  Future<String> _makeApiRequest(
    List<Map<String, String>> messages, {
    double temperature = 0.7,
    int maxTokens = 2000,
    int maxRetries = 3,
  }) async {
    final requestData = {
      'model': model,
      'messages': messages,
      'temperature': temperature,
      'max_tokens': maxTokens,
      'stream': false,
    };

    // 验证API密钥格式
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('API密钥为空');
    }

    Exception? lastError;

    // 重试机制：依次尝试不同的超时时间
    final timeouts = [45, 60, 90]; // 45秒, 60秒, 90秒

    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        print('API请求尝试 ${attempt + 1}/$maxRetries，超时设置: ${timeouts[attempt]}秒');

        final response = await http
            .post(
              Uri.parse('$baseUrl/chat/completions'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $_apiKey',
                'User-Agent': 'BazismApp/1.0',
              },
              body: jsonEncode(requestData),
            )
            .timeout(Duration(seconds: timeouts[attempt]));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic> &&
              data['choices'] != null &&
              data['choices'] is List &&
              data['choices'].isNotEmpty) {
            final choice = data['choices'][0];
            if (choice is Map<String, dynamic> &&
                choice['message'] is Map<String, dynamic> &&
                choice['message']['content'] is String) {
              final assistantMessage = choice['message']['content'] as String;
              final filteredMessage = _filterMarkdownSymbols(assistantMessage);
              addMessage('assistant', filteredMessage);
              print('API请求成功，尝试 ${attempt + 1}/$maxRetries');
              return filteredMessage;
            } else {
              throw Exception('API响应格式错误：消息内容格式不正确');
            }
          } else {
            throw Exception('API响应格式错误：缺少choices字段或为空');
          }
        } else if (response.statusCode == 429) {
          // 速率限制，等待重试
          if (attempt < maxRetries - 1) {
            print('遇到速率限制，等待 ${(attempt + 1) * 2} 秒后重试');
            await Future.delayed(Duration(seconds: (attempt + 1) * 2));
            continue;
          }
        } else if (response.statusCode >= 500) {
          // 服务器错误，可以重试
          if (attempt < maxRetries - 1) {
            print('服务器错误 ${response.statusCode}，等待 ${attempt + 1} 秒后重试');
            await Future.delayed(Duration(seconds: attempt + 1));
            continue;
          }
        }

        // 处理HTTP错误
        String errorDetail = '';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map<String, dynamic> && errorData['error'] != null) {
            errorDetail = errorData['error']['message'] ?? response.body;
          } else {
            errorDetail = response.body;
          }
        } catch (e) {
          errorDetail = response.body;
        }
        throw Exception('HTTP ${response.statusCode}: $errorDetail');
      } catch (error) {
        lastError = error is Exception ? error : Exception(error.toString());

        print('API请求失败，尝试 ${attempt + 1}/$maxRetries: $error');

        // 如果是最后一次尝试，直接抛出错误
        if (attempt == maxRetries - 1) {
          break;
        }

        // 判断是否需要重试
        if (error.toString().contains('TimeoutException')) {
          print('超时错误，将在 ${attempt + 2} 秒后重试');
          await Future.delayed(Duration(seconds: attempt + 2));
          continue;
        } else if (error.toString().contains('SocketException')) {
          print('网络连接错误，将在 ${(attempt + 1) * 3} 秒后重试');
          await Future.delayed(Duration(seconds: (attempt + 1) * 3));
          continue;
        } else if (error.toString().contains('HandshakeException')) {
          print('SSL握手失败，将在 ${attempt + 1} 秒后重试');
          await Future.delayed(Duration(seconds: attempt + 1));
          continue;
        } else {
          // 其他类型的错误不重试
          break;
        }
      }
    }

    // 所有重试都失败了，处理最终错误
    final errorStr = lastError.toString();
    print('DeepSeek API最终失败: $lastError');

    if (errorStr.contains('SocketException')) {
      throw Exception('网络连接失败：经过多次重试仍无法连接到DeepSeek服务器，请检查网络连接或使用科学上网工具');
    } else if (errorStr.contains('TimeoutException')) {
      throw Exception('请求超时：经过多次重试连接DeepSeek服务器仍超时，建议稍后再试');
    } else if (errorStr.contains('HandshakeException')) {
      throw Exception('SSL连接失败：无法建立安全连接，请检查网络设置或使用科学上网工具');
    } else if (errorStr.contains('ClientException')) {
      throw Exception('客户端错误：${errorStr}');
    } else if (errorStr.contains('429')) {
      throw Exception('API调用频率超限，请稍后重试');
    } else if (errorStr.contains('401') || errorStr.contains('403')) {
      throw Exception('API密钥无效或权限不足，请检查API密钥设置');
    } else {
      throw lastError!;
    }
  }

  /// 获取八字分析
  Future<String> getBaziAnalysis(BaziApiResponse baziResponse) async {
    // 如果没有当前对话，创建新对话
    if (_currentConversationId == null) {
      createNewConversation();
    }

    final prompt = DeepSeekPrompts.buildBaziAnalysisPrompt(
      yearPillar: baziResponse.yearPillar,
      monthPillar: baziResponse.monthPillar,
      dayPillar: baziResponse.dayPillar,
      hourPillar: baziResponse.hourPillar,
      gender: baziResponse.sex == 1 ? 'male' : 'female',
      yearGanStars: [baziResponse.ss.isNotEmpty ? baziResponse.ss[0] : ''],
      yearZhiStars: baziResponse.cgss.isNotEmpty ? baziResponse.cgss[0] : [],
      monthGanStars: [baziResponse.ss.length > 1 ? baziResponse.ss[1] : ''],
      monthZhiStars: baziResponse.cgss.length > 1 ? baziResponse.cgss[1] : [],
      dayZhiStars: baziResponse.cgss.length > 2 ? baziResponse.cgss[2] : [],
      hourGanStars: [baziResponse.ss.length > 3 ? baziResponse.ss[3] : ''],
      hourZhiStars: baziResponse.cgss.length > 3 ? baziResponse.cgss[3] : [],
    );

    // 设置系统提示
    if (_conversationHistory.isEmpty) {
      addMessage('system', DeepSeekPrompts.systemPrompt);
    }

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 获取大运分析
  Future<String> getDayunAnalysis(BaziApiResponse baziResponse) async {
    // 构建大运信息列表
    List<DayunInfo> dayunList = [];
    for (int i = 0; i < baziResponse.dayun.length && i < 8; i++) {
      final dayunPillar = baziResponse.dayun[i];
      final startAge = baziResponse.qiyunsui + (i * 10);
      final endAge = startAge + 9;

      final dayunInfo = ShishenCalculator.calculateDayunShishen(
        dayMaster: baziResponse.dayMaster,
        dayunPillar: dayunPillar,
        index: i + 1,
        startAge: startAge,
        endAge: endAge,
      );

      dayunList.add(dayunInfo);
    }

    final prompt = DeepSeekPrompts.buildDayunAnalysisPrompt(
      dayunList: dayunList,
    );

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 分析大运
  Future<String> analyzeDayun(List<DayunData> dayunData) async {
    final userPrompt = '请分析我的大运信息。';

    addMessage('user', userPrompt);

    return await sendRequest(_conversationHistory);
  }

  /// 人生境况分析
  Future<String> analyzeLifeSituation({
    required int age,
    required List<String> selectedLabels,
    required String? customCareer,
  }) async {
    final prompt = DeepSeekPrompts.buildLifeSituationPrompt(
      age: age,
      selectedTags: selectedLabels,
      customCareer: customCareer,
    );

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 流年预测
  Future<String> generateForecast(String dayMaster) async {
    // 生成未来5年流年信息
    final currentYear = DateTime.now().year;
    List<LiunianInfo> liunianList = [];

    for (int i = 0; i < 5; i++) {
      final year = currentYear + i;
      final liunianInfo = ShishenCalculator.calculateLiunianShishen(
        dayMaster: dayMaster,
        year: year,
      );
      liunianList.add(liunianInfo);
    }

    final prompt = DeepSeekPrompts.buildForecastPrompt(
      liunianList: liunianList,
    );

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 人物比喻
  Future<String> generateCharacterAnalogy() async {
    final prompt = DeepSeekPrompts.buildLiteraryCharacterPrompt();

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 自定义分析
  Future<String> customAnalysis(
    String customPrompt, {
    Map<String, dynamic>? context,
  }) async {
    final prompt = DeepSeekPrompts.buildCustomFunctionPrompt(
      customPrompt: customPrompt,
    );

    addMessage('user', prompt);
    return await sendRequest(_conversationHistory);
  }

  /// 自定义插件分析
  Future<String> runCustomPlugin(
    CustomPlugin plugin,
    BaziApiResponse baziResponse,
  ) async {
    // 构建包含八字信息的完整提示词
    final baziInfo = '''
八字四柱信息：
年柱：${baziResponse.yearPillar}
月柱：${baziResponse.monthPillar}  
日柱：${baziResponse.dayPillar}
时柱：${baziResponse.hourPillar}

性别：${baziResponse.sex == 1 ? '男' : '女'}
日主：${baziResponse.dayMaster}
阴历日期：${baziResponse.lunarDate}

十神信息：
年柱十神：${baziResponse.ss.isNotEmpty ? baziResponse.ss[0] : ''}
月柱十神：${baziResponse.ss.length > 1 ? baziResponse.ss[1] : ''}
日柱十神：${baziResponse.ss.length > 2 ? baziResponse.ss[2] : ''}
时柱十神：${baziResponse.ss.length > 3 ? baziResponse.ss[3] : ''}

地支藏干十神：
年支：${baziResponse.cgss.isNotEmpty ? baziResponse.cgss[0].join('、') : ''}
月支：${baziResponse.cgss.length > 1 ? baziResponse.cgss[1].join('、') : ''}
日支：${baziResponse.cgss.length > 2 ? baziResponse.cgss[2].join('、') : ''}
时支：${baziResponse.cgss.length > 3 ? baziResponse.cgss[3].join('、') : ''}
''';

    final fullPrompt = '''
${plugin.prompt}

基于以下八字信息进行分析：
$baziInfo

请结合八字命理知识，按照上述要求进行详细分析。
''';

    addMessage('user', fullPrompt);
    return await sendRequest(_conversationHistory);
  }

  /// 获取当前对话历史
  Map<String, dynamic> getConversationHistory() {
    return {
      'conversationId': _currentConversationId,
      'history': _conversationHistory,
    };
  }

  /// 恢复对话历史
  void restoreConversation(
    String conversationId,
    List<Map<String, String>> history,
  ) {
    _currentConversationId = conversationId;
    _conversationHistory = history;
  }
}

// 第一个MockApiService类已删除，使用下面完整的实现

/// 模拟API服务（用于离线模式或测试）
class MockApiService {
  String? _currentConversationId;
  final List<Map<String, String>> _conversationHistory = [];

  /// 过滤Markdown符号（# 和 *）
  String _filterMarkdownSymbols(String text) {
    return text
        .replaceAll(RegExp(r'#{1,6}\s*'), '') // 移除标题符号 (#, ##, ### 等)
        .replaceAll(RegExp(r'\*{1,3}'), '') // 移除星号 (*, **, ***)
        .replaceAll(RegExp(r'\n\s*\n'), '\n') // 合并多个换行为单个换行
        .trim(); // 移除首尾空白
  }

  String? startConversation() {
    _currentConversationId = DateTime.now().millisecondsSinceEpoch.toString();
    _conversationHistory.clear();
    return _currentConversationId!;
  }

  Future<String> getBaziAnalysis(BaziApiResponse baziResponse) async {
    await Future.delayed(const Duration(seconds: 2));
    final genderText = baziResponse.sex == 1 ? '男' : '女';
    final result = '此八字${genderText}命，年柱${baziResponse.yearPillar}，月柱${baziResponse.monthPillar}，日柱${baziResponse.dayPillar}，时柱${baziResponse.hourPillar}。整体而言，命格平衡，运势平稳，建议稳扎稳打发展事业。';
    return _filterMarkdownSymbols(result);
  }

  Future<String> getDayunAnalysis(BaziApiResponse baziResponse) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final result = '大运分析：此命格大运轮转有序，前期稳健发展，中期迎来转机，后期渐入佳境。各阶段皆有机遇，需把握时机。';
    return _filterMarkdownSymbols(result);
  }

  Future<String> analyzeDayun(List<DayunData> dayunData) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final result = '0-9岁：此运印星当令，学业顺利，家庭环境良好。10-19岁：比劫旺盛，人际关系复杂，需注意处理。20-29岁：食神生财，事业发展机会较多。';
    return _filterMarkdownSymbols(result);
  }

  Future<String> analyzeLifeSituation({
    required int age,
    required List<String> selectedLabels,
    required String? customCareer,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    final tagsText = selectedLabels.join('、');
    final result = '根据您的八字和人生标签（$tagsText）分析，目前${age}岁的人生阶段适合静心学习和积累。建议在感情方面保持开放态度，在事业上可以考虑与文化、教育相关的领域。您的八字显示有贵人运，多与有智慧的人交往会对您有益。';
    return _filterMarkdownSymbols(result);
  }

  Future<String> generateForecast(String dayMaster) async {
    await Future.delayed(const Duration(seconds: 2));
    final currentYear = DateTime.now().year;
    final result = '''${currentYear}年：事业运势上升，有新的发展机会，但需要注意健康。
${currentYear + 1}年：感情运势较好，单身者有望遇到合适对象。
${currentYear + 2}年：财运稳定，投资需谨慎，以稳为主。
${currentYear + 3}年：人际关系复杂，需要处理好与同事朋友的关系。
${currentYear + 4}年：整体运势向好，是实现目标的关键年份。''';
    return _filterMarkdownSymbols(result);
  }

  Future<String> generateCharacterAnalogy() async {
    await Future.delayed(const Duration(seconds: 2));
    final result = '您的八字特征很像《红楼梦》中的林黛玉。同样具有细腻敏感的内心世界，对美的追求很高，有着独特的艺术气质。您的印星旺盛，如黛玉般才华横溢，但有时也会因为过于敏感而多愁善感。建议像黛玉学诗作画一样，将您的才华运用到创作和文化领域中。';
    return _filterMarkdownSymbols(result);
  }

  Future<String> customAnalysis(
    String customPrompt, {
    Map<String, dynamic>? context,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    final result = '基于您自定义的分析要求：$customPrompt\n\n根据您的八字配置和自定义分析要求，此人的命格特征显示出独特的个性和发展潜力。建议在相关领域深入发展，把握机遇，注意平衡各方面的关系。具体的发展方向需要结合实际情况进行调整。';
    return _filterMarkdownSymbols(result);
  }

  /// 自定义插件分析 (模拟)
  Future<String> runCustomPlugin(
    CustomPlugin plugin,
    BaziApiResponse baziResponse,
  ) async {
    await Future.delayed(const Duration(seconds: 3));
    final genderText = baziResponse.sex == 1 ? '男' : '女';
    final result = '''插件"${plugin.name}"分析结果：

根据您的自定义分析要求，结合八字四柱信息（年柱${baziResponse.yearPillar}、月柱${baziResponse.monthPillar}、日柱${baziResponse.dayPillar}、时柱${baziResponse.hourPillar}）进行分析。

此${genderText}命日主为${baziResponse.dayMaster}，整体命格显示出以下特征：

1. 性格特点：命格平衡，个性稳重，具有一定的领导能力。
2. 事业发展：适合在稳定的环境中发展，可考虑管理或专业技术类工作。
3. 感情运势：感情较为稳定，有望获得美满的婚姻生活。
4. 财运分析：财运平稳，通过努力工作可获得稳定收入。
5. 健康状况：整体健康状况良好，需注意劳逸结合。

建议：发挥自身优势，在选定的领域深耕细作，必有所成。

注：这是基于您的自定义插件"${plugin.name}"的模拟分析结果。''';
    return _filterMarkdownSymbols(result);
  }
}

/// 智能选择API实例
class ApiServiceManager {
  static Future<dynamic> getApiInstance() async {
    try {
      // 使用StorageService读取设置
      final settings = await StorageService.getAppSettings();

      // 获取API密钥和离线模式设置
      final apiKey = settings['apiKey'] as String?;
      final offlineMode = settings['offlineMode'] as bool? ?? false;

      print(
        'ApiServiceManager - 读取设置: apiKey=${apiKey != null ? '${apiKey.substring(0, 8)}...' : 'null'}, offlineMode=$offlineMode',
      );

      // 如果有有效的API密钥且未启用离线模式，优先使用真实API
      if (!offlineMode && apiKey != null && apiKey.trim().isNotEmpty) {
        final service = DeepSeekApiService();
        service.setApiKey(apiKey.trim());
        print('ApiServiceManager - 使用DeepSeekApiService');
        return service;
      }

      // 否则返回模拟API
      print('ApiServiceManager - 使用MockApiService');
      return MockApiService();
    } catch (error) {
      print('无法读取设置，使用模拟API: $error');
      return MockApiService();
    }
  }

  /// 强制使用真实API（用于测试）
  static DeepSeekApiService createRealApiInstance(String apiKey) {
    final service = DeepSeekApiService();
    service.setApiKey(apiKey);
    return service;
  }

  /// 检查当前是否使用真实API
  static Future<bool> isUsingRealApi() async {
    try {
      // 使用StorageService读取设置
      final settings = await StorageService.getAppSettings();
      final apiKey = settings['apiKey'] as String?;
      final offlineMode = settings['offlineMode'] as bool? ?? false;

      return !offlineMode && apiKey != null && apiKey.trim().isNotEmpty;
    } catch (error) {
      return false;
    }
  }
}
