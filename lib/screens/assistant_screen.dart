import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/bazi_api_service.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  BaziInfo? _baziInfo;
  String? _dayMaster;
  int _currentAge = 0;
  bool _hasValidBazi = false;

  @override
  void initState() {
    super.initState();
    _loadBaziData();
  }

  Future<void> _loadBaziData() async {
    try {
      _baziInfo = await StorageService.getCurrentBazi();
      if (_baziInfo != null) {
        // 计算当前年龄
        final birthDate = DateTime.parse(_baziInfo!.birthDate);
        _currentAge = DateTime.now().year - birthDate.year;
        
        // 获取日主信息（通过API计算）
        final birthTime = _baziInfo!.birthTime;
        final isMale = _baziInfo!.gender == 'male';
        
        try {
          final apiResponse = await BaziApiService.calculateBazi(
            birthDate: birthDate,
            birthTime: birthTime,
            isMale: isMale,
          );
          _dayMaster = apiResponse.dayMaster;
          setState(() {
            _hasValidBazi = true;
          });
        } catch (e) {
          print('获取八字信息失败: $e');
          setState(() {
            _hasValidBazi = false;
          });
        }
      } else {
        setState(() {
          _hasValidBazi = false;
        });
      }
    } catch (e) {
      print('加载八字数据错误: $e');
      setState(() {
        _hasValidBazi = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('辅助功能'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppStyles.backgroundGradient,
        ),
        child: !_hasValidBazi ? _buildNoBaziView() : _buildFunctionsList(),
      ),
    );
  }

  Widget _buildNoBaziView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            size: 64,
            color: AppColors.textLight,
          ),
          const SizedBox(height: AppStyles.spacingM),
          const Text(
            '请先输入八字信息',
            style: AppStyles.bodyLarge,
          ),
          const SizedBox(height: AppStyles.spacingS),
          const Text(
            '需要先在主页面输入您的八字信息才能使用辅助功能',
            style: AppStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppStyles.spacingL),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('返回主页'),
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionsList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 当前八字信息卡片
          _buildBaziInfoCard(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 功能列表
          _buildFunctionCard(
            title: '人生境况分析',
            subtitle: '根据您的标签选择提供个性化分析',
            icon: Icons.psychology,
            color: AppColors.primary,
            onTap: _analyzeLifeSituation,
          ),
          const SizedBox(height: AppStyles.spacingM),
          
          _buildFunctionCard(
            title: '未来五年预测',
            subtitle: '分析未来五年流年运势趋势',
            icon: Icons.timeline,
            color: AppColors.secondary,
            onTap: _generateForecast,
          ),
          const SizedBox(height: AppStyles.spacingM),
          
          _buildFunctionCard(
            title: '文学人物比喻',
            subtitle: '用文学作品人物形容您的八字特征',
            icon: Icons.auto_stories,
            color: AppColors.accent,
            onTap: _generateCharacterAnalogy,
          ),
        ],
      ),
    );
  }

  Widget _buildBaziInfoCard() {
    return Container(
      decoration: AppStyles.cardDecoration,
      padding: const EdgeInsets.all(AppStyles.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppStyles.spacingS),
              const Text(
                '当前八字信息',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingM),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '姓名：${_baziInfo?.name ?? '未填写'}',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '性别：${_baziInfo?.gender == 'male' ? '男' : '女'}',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '年龄：$_currentAge岁',
                      style: AppStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '出生日期：${_baziInfo?.birthDate ?? ''}',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '出生时间：${_baziInfo?.birthTime ?? ''}',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '日主：${_dayMaster ?? '未知'}',
                      style: AppStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppStyles.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppStyles.spacingM),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppStyles.radiusS),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppStyles.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textLight,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _analyzeLifeSituation() {
    showDialog(
      context: context,
      builder: (context) => _LifeSituationDialog(
        baziInfo: _baziInfo!,
        dayMaster: _dayMaster!,
        currentAge: _currentAge,
      ),
    );
  }

  void _generateForecast() {
    showDialog(
      context: context,
      builder: (context) => _ForecastDialog(
        baziInfo: _baziInfo!,
        dayMaster: _dayMaster!,
      ),
    );
  }

  void _generateCharacterAnalogy() {
    showDialog(
      context: context,
      builder: (context) => _CharacterAnalogyDialog(
        baziInfo: _baziInfo!,
        dayMaster: _dayMaster!,
      ),
    );
  }
}

/// 人生境况分析对话框
class _LifeSituationDialog extends StatefulWidget {
  final BaziInfo baziInfo;
  final String dayMaster;
  final int currentAge;

  const _LifeSituationDialog({
    required this.baziInfo,
    required this.dayMaster,
    required this.currentAge,
  });

  @override
  State<_LifeSituationDialog> createState() => __LifeSituationDialogState();
}

class __LifeSituationDialogState extends State<_LifeSituationDialog> {
  final Set<String> _selectedTags = <String>{};
  final TextEditingController _careerController = TextEditingController();
  String _analysisResult = '';
  bool _isAnalyzing = false;

  final List<String> _availableTags = [
    '已婚', '未婚', '异性恋', '性少数', '有子', '无子',
    '在职', '创业', '学生', '退休', '待业',
    '城市', '农村', '独居', '与家人同住',
  ];

  @override
  void dispose() {
    _careerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '人生境况分析',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('请选择您的标签：', style: AppStyles.labelStyle),
                    const SizedBox(height: AppStyles.spacingS),
                    Wrap(
                      spacing: AppStyles.spacingS,
                      runSpacing: AppStyles.spacingS,
                      children: _availableTags.map((tag) => FilterChip(
                        label: Text(tag),
                        selected: _selectedTags.contains(tag),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                      )).toList(),
                    ),
                    
                    const SizedBox(height: AppStyles.spacingM),
                    const Text('职业（可选）：', style: AppStyles.labelStyle),
                    const SizedBox(height: AppStyles.spacingS),
                    TextField(
                      controller: _careerController,
                      decoration: AppStyles.inputDecoration.copyWith(
                        hintText: '请输入您的职业',
                      ),
                    ),
                    
                    const SizedBox(height: AppStyles.spacingL),
                    if (_analysisResult.isNotEmpty) ...[
                      const Text('分析结果：', style: AppStyles.labelStyle),
                      const SizedBox(height: AppStyles.spacingS),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(AppStyles.radiusS),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _analysisResult,
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: AppStyles.spacingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isAnalyzing || _selectedTags.isEmpty ? null : _performAnalysis,
                child: _isAnalyzing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: AppStyles.spacingS),
                          Text('分析中...'),
                        ],
                      )
                    : const Text('开始分析'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _performAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _analysisResult = '';
    });

    try {
      final apiService = await ApiServiceManager.getApiInstance();
      
      final result = await apiService.analyzeLifeSituation(
        age: widget.currentAge,
        selectedTags: _selectedTags.toList(),
        customCareer: _careerController.text.trim().isEmpty ? null : _careerController.text.trim(),
      );
      
      setState(() {
        _analysisResult = result;
      });
    } catch (e) {
      setState(() {
        _analysisResult = '分析失败：$e';
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }
}

/// 未来五年预测对话框
class _ForecastDialog extends StatefulWidget {
  final BaziInfo baziInfo;
  final String dayMaster;

  const _ForecastDialog({
    required this.baziInfo,
    required this.dayMaster,
  });

  @override
  State<_ForecastDialog> createState() => __ForecastDialogState();
}

class __ForecastDialogState extends State<_ForecastDialog> {
  String _forecastResult = '';
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateForecast();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '未来五年预测',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),
            
            Expanded(
              child: _isGenerating
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: AppStyles.spacingM),
                          Text('正在生成预测...'),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(AppStyles.radiusS),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _forecastResult.isEmpty ? '预测结果将显示在这里' : _forecastResult,
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    ),
            ),
            
            if (!_isGenerating && _forecastResult.isNotEmpty) ...[
              const SizedBox(height: AppStyles.spacingM),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generateForecast,
                  child: const Text('重新生成'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _generateForecast() async {
    setState(() {
      _isGenerating = true;
      _forecastResult = '';
    });

    try {
      final apiService = await ApiServiceManager.getApiInstance();
      
      final result = await apiService.generateForecast(widget.dayMaster);
      
      setState(() {
        _forecastResult = result;
      });
    } catch (e) {
      setState(() {
        _forecastResult = '预测生成失败：$e';
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }
}

/// 文学人物比喻对话框
class _CharacterAnalogyDialog extends StatefulWidget {
  final BaziInfo baziInfo;
  final String dayMaster;

  const _CharacterAnalogyDialog({
    required this.baziInfo,
    required this.dayMaster,
  });

  @override
  State<_CharacterAnalogyDialog> createState() => __CharacterAnalogyDialogState();
}

class __CharacterAnalogyDialogState extends State<_CharacterAnalogyDialog> {
  String _analogyResult = '';
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateAnalogy();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '文学人物比喻',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),
            
            Expanded(
              child: _isGenerating
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: AppStyles.spacingM),
                          Text('正在寻找合适的文学人物...'),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(AppStyles.radiusS),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _analogyResult.isEmpty ? '人物比喻将显示在这里' : _analogyResult,
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    ),
            ),
            
            if (!_isGenerating && _analogyResult.isNotEmpty) ...[
              const SizedBox(height: AppStyles.spacingM),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generateAnalogy,
                  child: const Text('重新生成'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _generateAnalogy() async {
    setState(() {
      _isGenerating = true;
      _analogyResult = '';
    });

    try {
      final apiService = await ApiServiceManager.getApiInstance();
      
      final result = await apiService.generateCharacterAnalogy();
      
      setState(() {
        _analogyResult = result;
      });
    } catch (e) {
      setState(() {
        _analogyResult = '人物比喻生成失败：$e';
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }
}