import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/bazi_api_service.dart';
import 'simple_settings_screen.dart';
import '../widgets/save_case_dialog.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  BaziInfo? _baziInfo;
  BaziResult? _baziResult;
  bool _isLoading = true;
  String? _errorMessage;
  String _briefAnalysis = '';
  List<String> _dayunAnalyses = [];
  bool _isAnalyzing = false;
  bool _isUsingRealApi = false;

  // 存储所有AI分析结果用于保存
  final Map<String, String> _aiAnalysisResults = {};

  // 展开/折叠状态
  bool _isBriefAnalysisExpanded = false;
  bool _isDayunTableExpanded = false;
  bool _isDayunAnalysisExpanded = false;
  bool _isLiuNianExpanded = false;

  @override
  void initState() {
    super.initState();
    // 只加载用户输入的八字信息，不立即调用API
    _initializeFromStorage();
  }

  Future<void> _initializeFromStorage() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // 从存储中获取八字信息
      _baziInfo = await StorageService.getCurrentBazi();
      if (_baziInfo == null) {
        setState(() {
          _errorMessage = '未找到八字信息，请重新输入八字';
          _isLoading = false;
        });
        return;
      }

      // 检查是否已有计算结果缓存
      final existingResult = await _loadCachedResult();
      if (existingResult != null) {
        setState(() {
          _isLoading = false;
        });
        // 如果有缓存结果，自动开始AI分析
        _startAIAnalysis(existingResult);
      } else {
        // 没有缓存，需要调用API计算八字
        await _loadBaziData();
      }
    } catch (e) {
      setState(() {
        _errorMessage = '初始化失败：$e';
        _isLoading = false;
      });
    }
  }

  Future<BaziApiResponse?> _loadCachedResult() async {
    // 这里可以实现结果缓存逻辑，避免重复API调用
    // 目前暂时返回null，表示没有缓存
    return null;
  }

  Future<void> _loadBaziData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // 从存储中获取八字信息
      _baziInfo = await StorageService.getCurrentBazi();
      if (_baziInfo == null) {
        throw Exception('未找到八字信息');
      }

      // 解析日期和时间
      final birthDate = DateTime.parse(_baziInfo!.birthDate);
      final birthTime = _baziInfo!.birthTime;
      final isMale = _baziInfo!.gender == 'male';

      print('开始调用八字API...');
      print('出生日期: ${_baziInfo!.birthDate}');
      print('出生时间: $birthTime');
      print('性别: ${isMale ? '男' : '女'}');

      // 调用API获取八字数据
      final apiResponse = await BaziApiService.calculateBazi(
        birthDate: birthDate,
        birthTime: birthTime,
        isMale: isMale,
      );

      // 转换为BaziResult
      final baziData = apiResponse.toBaziData();
      final dayunData = apiResponse.toDayunDataList();

      _baziResult = BaziResult(
        baziData: baziData,
        dayunData: dayunData,
        dayMaster: apiResponse.dayMaster,
      );

      print('=== API八字计算结果 ===');
      print(
        '八字: ${baziData.yearPillar.pillar} ${baziData.monthPillar.pillar} ${baziData.dayPillar.pillar} ${baziData.hourPillar.pillar}',
      );
      print('日主: ${apiResponse.dayMaster}');
      print('阴历日期: ${apiResponse.lunarDate}');
      print('大运数量: ${dayunData.length}');

      setState(() {
        _isLoading = false;
      });

      // 开始AI分析
      _startAIAnalysis(apiResponse);
    } catch (e) {
      print('加载八字数据错误: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = '加载八字数据失败: $e';
      });
    }
  }

  Future<void> _startAIAnalysis(BaziApiResponse apiResponse) async {
    if (_baziResult == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // 获取详细的设置信息进行调试
      final settings = await StorageService.getAppSettings();
      final apiKey = settings['apiKey'] as String?;
      final offlineMode = settings['offlineMode'] as bool? ?? false;

      print('=== API服务调试信息 ===');
      print(
        'API密钥: ${apiKey != null ? '${apiKey.substring(0, 8)}...' : 'null'}',
      );
      print('离线模式: $offlineMode');
      print('API密钥长度: ${apiKey?.length ?? 0}');
      print('API密钥是否为空: ${apiKey?.trim().isEmpty ?? true}');

      final apiService = await ApiServiceManager.getApiInstance();
      _isUsingRealApi = await ApiServiceManager.isUsingRealApi();

      print('使用的API服务: ${_isUsingRealApi ? 'DeepSeek真实API' : '模拟API'}');
      print('API服务类型: ${apiService.runtimeType}');
      print('========================');

      // 获取八字简评
      _briefAnalysis = await apiService.getBaziAnalysis(apiResponse);
      if (_briefAnalysis.isNotEmpty) {
        _aiAnalysisResults['basic_analysis'] = _briefAnalysis;
      }

      // 获取大运分析
      final dayunAnalysis = await apiService.getDayunAnalysis(apiResponse);
      _dayunAnalyses = [dayunAnalysis]; // 现在返回单个分析而不是列表
      if (dayunAnalysis.isNotEmpty) {
        _aiAnalysisResults['dayun_analysis'] = dayunAnalysis;
      }
    } catch (e) {
      print('AI分析错误: $e');

      // 提供更详细的错误信息
      String errorMessage = 'AI分析失败';
      final errorStr = e.toString();

      if (errorStr.contains('TimeoutException') ||
          errorStr.contains('timeout')) {
        errorMessage = 'AI分析超时，请稍后重试';
      } else if (errorStr.contains('SocketException') ||
          errorStr.contains('Connection refused')) {
        errorMessage = 'AI分析网络连接失败，请检查网络或使用科学上网工具';
      } else if (errorStr.contains('401') ||
          errorStr.contains('Invalid API key')) {
        errorMessage = 'API密钥无效，请在设置中检查API密钥';
      } else if (errorStr.contains('403')) {
        errorMessage = 'API密钥权限不足或已过期';
      } else if (errorStr.contains('429')) {
        errorMessage = 'API调用频率超限，请稍后重试';
      } else if (errorStr.contains('CORS') ||
          errorStr.contains('ClientException')) {
        errorMessage = 'AI分析受浏览器安全限制，建议使用移动端应用';
      } else {
        errorMessage =
            'AI分析失败：${errorStr.length > 100 ? errorStr.substring(0, 100) + '...' : errorStr}';
      }

      _briefAnalysis = errorMessage;
      _dayunAnalyses = [];
    }

    setState(() {
      _isAnalyzing = false;
    });
  }

  /// 重新获取AI分析
  Future<void> _refreshAIAnalysis() async {
    if (_baziInfo == null || _isAnalyzing) return;

    // 显示确认对话框
    final shouldRefresh = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusM),
            ),
            title: Row(
              children: [
                Icon(Icons.refresh, color: AppColors.primary),
                const SizedBox(width: AppStyles.spacingS),
                const Text('更新AI分析'),
              ],
            ),
            content: const Text(
              '确定要重新获取AI分析结果吗？\n\n这将重新调用DeepSeek API获取最新的八字简评和大运分析。',
              style: AppStyles.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: AppStyles.primaryButtonStyle,
                child: const Text('确定更新'),
              ),
            ],
          ),
    );

    if (shouldRefresh != true || !mounted) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // 解析日期和时间
      final birthDate = DateTime.parse(_baziInfo!.birthDate);
      final birthTime = _baziInfo!.birthTime;
      final isMale = _baziInfo!.gender == 'male';

      print('开始重新调用八字API...');

      // 重新调用API获取八字数据
      final apiResponse = await BaziApiService.calculateBazi(
        birthDate: birthDate,
        birthTime: birthTime,
        isMale: isMale,
      );

      // 清除现有的AI分析结果
      _briefAnalysis = '';
      _dayunAnalyses.clear();
      _aiAnalysisResults.clear();

      // 重新获取API服务实例和分析
      final settings = await StorageService.getAppSettings();
      final apiKey = settings['apiKey'] as String?;
      final offlineMode = settings['offlineMode'] as bool? ?? false;

      print('=== AI分析更新调试信息 ===');
      print('API密钥状态: ${apiKey != null ? '已设置' : '未设置'}');
      print('离线模式: $offlineMode');

      final apiService = await ApiServiceManager.getApiInstance();
      _isUsingRealApi = await ApiServiceManager.isUsingRealApi();

      print('使用的API服务: ${_isUsingRealApi ? 'DeepSeek真实API' : '模拟API'}');

      // 获取八字简评
      _briefAnalysis = await apiService.getBaziAnalysis(apiResponse);
      if (_briefAnalysis.isNotEmpty) {
        _aiAnalysisResults['basic_analysis'] = _briefAnalysis;
      }

      // 获取大运分析
      final dayunAnalysis = await apiService.getDayunAnalysis(apiResponse);
      _dayunAnalyses = [dayunAnalysis];
      if (dayunAnalysis.isNotEmpty) {
        _aiAnalysisResults['dayun_analysis'] = dayunAnalysis;
      }

      setState(() {
        _isAnalyzing = false;
      });

      // 显示更新成功提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: AppStyles.spacingS),
                Text(_isUsingRealApi ? 'AI分析更新成功！' : '模拟数据更新成功！'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusS),
            ),
          ),
        );
      }
    } catch (e) {
      print('更新AI分析错误: $e');

      setState(() {
        _isAnalyzing = false;
      });

      // 提供详细的错误信息
      String errorMessage = 'AI分析更新失败';
      final errorStr = e.toString();

      if (errorStr.contains('TimeoutException') ||
          errorStr.contains('timeout')) {
        errorMessage = 'AI分析更新超时，请检查网络后重试';
      } else if (errorStr.contains('SocketException') ||
          errorStr.contains('Connection refused')) {
        errorMessage = 'AI分析更新网络连接失败，请检查网络设置';
      } else if (errorStr.contains('401') ||
          errorStr.contains('Invalid API key')) {
        errorMessage = 'API密钥无效，请在设置中检查API密钥';
      } else if (errorStr.contains('403')) {
        errorMessage = 'API密钥权限不足或已过期';
      } else if (errorStr.contains('429')) {
        errorMessage = 'API调用频率超限，请稍后重试';
      } else {
        errorMessage =
            'AI分析更新失败：${errorStr.length > 50 ? errorStr.substring(0, 50) + '...' : errorStr}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white, size: 20),
                const SizedBox(width: AppStyles.spacingS),
                Expanded(child: Text(errorMessage)),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusS),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('八字分析结果'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // 更新AI按钮
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isAnalyzing ? null : _refreshAIAnalysis,
            tooltip: '更新AI分析',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              print('🔧 设置按钮被点击');
              try {
                print('🔧 开始导航到设置页面');
                Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          print('🔧 正在构建设置页面');
                          return const SimpleSettingsScreen();
                        },
                      ),
                    )
                    .then((value) {
                      print('🔧 设置页面返回: $value');
                    })
                    .catchError((error) {
                      print('🔧 导航错误: $error');
                    });
              } catch (e) {
                print('🔧 设置按钮点击错误: $e');
              }
            },
            tooltip: '设置API密钥',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppStyles.backgroundGradient),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: AppStyles.spacingM),
            Text('正在计算八字...', style: AppStyles.bodyLarge),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: AppStyles.spacingM),
            Text(
              _errorMessage!,
              style: AppStyles.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppStyles.spacingL),
            ElevatedButton(onPressed: _loadBaziData, child: const Text('重试')),
          ],
        ),
      );
    }

    if (_baziResult == null) {
      return const Center(child: Text('未找到八字数据', style: AppStyles.bodyLarge));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 阴历日期显示
          _buildLunarDateHeader(),
          const SizedBox(height: AppStyles.spacingL),

          // 完整八字表格（包含主星、天干、地支、藏干、副星）
          _buildCompleteBaziTable(),
          const SizedBox(height: AppStyles.spacingL),

          // 八字简评
          _buildBriefAnalysis(),
          const SizedBox(height: AppStyles.spacingL),

          // 大运表格
          _buildDayunTable(),
          const SizedBox(height: AppStyles.spacingL),

          // 大运分析
          _buildDayunAnalysis(),
          const SizedBox(height: AppStyles.spacingL),

          // 流年表格
          _buildLiuNianTable(),
          const SizedBox(height: AppStyles.spacingL),

          // 保存案例按钮
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildLunarDateHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyles.spacingM),
      decoration: AppStyles.cardDecoration,
      child: Column(
        children: [
          Text(
            _baziResult!.baziData.lunarDate,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppStyles.spacingS),
          Text(
            '${_baziInfo?.name ?? '未命名'} ${_baziInfo?.gender == 'male' ? '男' : '女'}',
            style: AppStyles.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteBaziTable() {
    final pillars = _baziResult!.baziData.pillars;
    const columnLabels = ['年柱', '月柱', '日柱', '时柱'];

    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  '八字排盘',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Table(
            border: TableBorder.all(color: AppColors.border),
            columnWidths: const {
              0: FixedColumnWidth(60), // 左侧标签列固定宽度
            },
            children: [
              // 表头行
              TableRow(
                decoration: const BoxDecoration(
                  color: AppColors.backgroundLight,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...columnLabels.map(
                    (label) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              // 主星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '主星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.displayMainStar,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 天干行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '天干',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.tianGan,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _getTianGanColor(pillar.tianGan),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 地支行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '地支',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.diZhi,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _getDiZhiColor(pillar.diZhi),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 藏干行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '藏干',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children:
                            pillar.hiddenStems
                                .map(
                                  (stem) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 1,
                                    ),
                                    child: Text(
                                      stem,
                                      style: TextStyle(
                                        color: _getTianGanColor(stem),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ),
                ],
              ),
              // 副星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '副星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children:
                            pillar.displayHiddenStars
                                .map(
                                  (star) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 1,
                                    ),
                                    child: Text(
                                      star,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBriefAnalysis() {
    return Container(
      decoration: AppStyles.cardDecoration,
      child: ExpansionTile(
        initiallyExpanded: _isBriefAnalysisExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _isBriefAnalysisExpanded = expanded;
          });
        },
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.psychology, color: AppColors.accent),
            const SizedBox(width: AppStyles.spacingS),
            const Text(
              '八字简评',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _isUsingRealApi ? Colors.green : Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _isUsingRealApi ? 'AI分析' : '模拟数据',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child:
                _isAnalyzing
                    ? const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: AppStyles.spacingS),
                        Text('AI正在分析中...'),
                      ],
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // API状态提示
                        if (_briefAnalysis.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(
                              bottom: AppStyles.spacingM,
                            ),
                            padding: const EdgeInsets.all(AppStyles.spacingM),
                            decoration: BoxDecoration(
                              color:
                                  _isUsingRealApi
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                              border: Border.all(
                                color:
                                    _isUsingRealApi
                                        ? Colors.green
                                        : Colors.orange,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppStyles.radiusS,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isUsingRealApi
                                      ? Icons.check_circle
                                      : Icons.info,
                                  color:
                                      _isUsingRealApi
                                          ? Colors.green
                                          : Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: AppStyles.spacingS),
                                Expanded(
                                  child: Text(
                                    _isUsingRealApi
                                        ? '✅ 正在使用DeepSeek AI进行真实分析'
                                        : '⚠️ 当前显示的是模拟数据。要获得真实的AI分析，请在设置中配置DeepSeek API密钥。',
                                    style: AppStyles.bodySmall.copyWith(
                                      color:
                                          _isUsingRealApi
                                              ? Colors.green[800]
                                              : Colors.orange[800],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Text(
                          _briefAnalysis.isEmpty ? '暂无分析内容' : _briefAnalysis,
                          style: AppStyles.bodyMedium,
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayunTable() {
    final dayunData = _baziResult!.dayunData.take(12).toList(); // 显示前12步大运

    return Container(
      decoration: AppStyles.cardDecoration,
      child: ExpansionTile(
        initiallyExpanded: _isDayunTableExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _isDayunTableExpanded = expanded;
          });
        },
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.table_chart, color: AppColors.primary),
            const SizedBox(width: AppStyles.spacingS),
            const Text(
              '大运排盘',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '传统计算',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                border: TableBorder.all(color: AppColors.border),
                columns: const [
                  DataColumn(label: Text('大运')),
                  DataColumn(label: Text('年龄')),
                  DataColumn(label: Text('天干')),
                  DataColumn(label: Text('地支')),
                ],
                rows:
                    dayunData
                        .map(
                          (dayun) => DataRow(
                            cells: [
                              DataCell(Text(dayun.pillar)),
                              DataCell(Text(dayun.ageRange)),
                              DataCell(
                                Text(
                                  dayun.tianGan,
                                  style: TextStyle(
                                    color: _getTianGanColor(dayun.tianGan),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  dayun.diZhi,
                                  style: TextStyle(
                                    color: _getDiZhiColor(dayun.diZhi),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 旧的藏干详解表格方法已删除，现在使用 _buildCompleteBaziTable 统一显示

  // 重复的 _buildDayunTable 方法已删除

  Widget _buildDayunAnalysis() {
    return Container(
      decoration: AppStyles.cardDecoration,
      child: ExpansionTile(
        initiallyExpanded: _isDayunAnalysisExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _isDayunAnalysisExpanded = expanded;
          });
        },
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.timeline, color: Colors.deepOrange),
            const SizedBox(width: AppStyles.spacingS),
            const Text(
              '大运分析',
              style: TextStyle(
                color: Colors.deepOrange,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            if (_isAnalyzing)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.deepOrange),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _isUsingRealApi ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isUsingRealApi ? 'AI分析' : '模拟数据',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        children: [
          if (_dayunAnalyses.isEmpty && !_isAnalyzing)
            const Padding(
              padding: EdgeInsets.all(AppStyles.spacingM),
              child: Text('暂无大运分析内容'),
            )
          else
            ...(_dayunAnalyses.asMap().entries.map((entry) {
              final index = entry.key;
              final analysis = entry.value;
              final dayun = _baziResult!.dayunData[index];

              return ExpansionTile(
                title: Text('${dayun.pillar} (${dayun.ageRange})'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppStyles.spacingM),
                    child: Text(analysis, style: AppStyles.bodyMedium),
                  ),
                ],
              );
            }).toList()),
        ],
      ),
    );
  }

  Widget _buildLiuNianTable() {
    // 生成未来10年的流年数据
    final currentYear = DateTime.now().year;
    final liuNianData = List.generate(10, (index) {
      final year = currentYear + index;
      final ganzhi = _calculateYearGanZhi(year);
      return LiuNianData(year: year, ganzhi: ganzhi, wuxing: '', shishen: '');
    });

    return Container(
      decoration: AppStyles.cardDecoration,
      child: ExpansionTile(
        initiallyExpanded: _isLiuNianExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _isLiuNianExpanded = expanded;
          });
        },
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.accent),
            const SizedBox(width: AppStyles.spacingS),
            const Text(
              '流年预览',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '传统计算',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                border: TableBorder.all(color: AppColors.border),
                columns: const [
                  DataColumn(label: Text('年份')),
                  DataColumn(label: Text('干支')),
                ],
                rows:
                    liuNianData
                        .map(
                          (liunian) => DataRow(
                            cells: [
                              DataCell(Text(liunian.year.toString())),
                              DataCell(Text(liunian.ganzhi)),
                            ],
                          ),
                        )
                        .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _baziInfo == null ? null : _showSaveDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: AppStyles.spacingM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
          ),
        ),
        child: const Text(
          '保存案例',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Color _getTianGanColor(String tianGan) {
    final ganColors = {
      '甲': AppColors.wood,
      '乙': AppColors.wood,
      '丙': AppColors.fire,
      '丁': AppColors.fire,
      '戊': AppColors.earth,
      '己': AppColors.earth,
      '庚': AppColors.metal,
      '辛': AppColors.metal,
      '壬': AppColors.water,
      '癸': AppColors.water,
    };
    return ganColors[tianGan] ?? AppColors.textPrimary;
  }

  Color _getDiZhiColor(String diZhi) {
    final zhiColors = {
      '寅': AppColors.wood,
      '卯': AppColors.wood,
      '巳': AppColors.fire,
      '午': AppColors.fire,
      '辰': AppColors.earth,
      '戌': AppColors.earth,
      '丑': AppColors.earth,
      '未': AppColors.earth,
      '申': AppColors.metal,
      '酉': AppColors.metal,
      '亥': AppColors.water,
      '子': AppColors.water,
    };
    return zhiColors[diZhi] ?? AppColors.textPrimary;
  }

  String _calculateYearGanZhi(int year) {
    // 正确的天干地支顺序
    const tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
    const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

    // 使用正确的计算公式：(年份 - 3) % 10 和 (年份 - 3) % 12
    // 这是因为公元4年是甲子年，所以公元3年对应甲子的前一年癸亥
    final ganIndex = (year - 4) % 10;
    final zhiIndex = (year - 4) % 12;

    return '${tianGan[ganIndex]}${diZhi[zhiIndex]}';
  }

  /// 显示保存对话框
  Future<void> _showSaveDialog() async {
    if (_baziInfo == null) return;

    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => SaveCaseDialog(
            baziInfo: _baziInfo!,
            baziResult: _baziResult,
            aiAnalysisResults:
                _aiAnalysisResults.isEmpty ? null : _aiAnalysisResults,
          ),
    );

    // 如果保存成功，可以在这里做额外的处理
    if (result == true && mounted) {
      // 保存成功后的处理（如果需要的话）
    }
  }
}
