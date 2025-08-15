import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/bazi_api_service.dart';
import '../widgets/save_analysis_dialog.dart';
import '../widgets/bazi_case_selector.dart';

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
  SavedBaziCase? _selectedCase; // 选中的八字案例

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
        decoration: const BoxDecoration(gradient: AppStyles.backgroundGradient),
        child: !_hasValidBazi ? _buildNoBaziView() : _buildFunctionsList(),
      ),
    );
  }

  Widget _buildNoBaziView() {
    return Padding(
      padding: const EdgeInsets.all(AppStyles.spacingL),
      child: Column(
        children: [
          // 当前没有八字的提示
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 64,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(height: AppStyles.spacingM),
                  const Text('当前没有八字信息', style: AppStyles.titleMedium),
                  const SizedBox(height: AppStyles.spacingS),
                  const Text(
                    '您可以回到主页输入新的八字，或者从保存的案例中载入',
                    style: AppStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppStyles.spacingL),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.home),
                        label: const Text('返回主页'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showLoadCaseDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryLight,
                        ),
                        icon: const Icon(Icons.folder_open),
                        label: const Text('载入案例'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppStyles.spacingL),
          // 保存的案例预览
          _buildSavedCasesPreview(),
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

          // 八字案例选择器
          BaziCaseSelector(
            selectedCase: _selectedCase,
            onCaseSelected: (case_) {
              setState(() {
                _selectedCase = case_;
              });
              if (case_ != null) {
                _loadSelectedCase(case_);
              }
            },
            hintText: '选择要载入的八字案例',
          ),
          const SizedBox(height: AppStyles.spacingL),

          // AI分析功能列表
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
              Icon(Icons.person, color: AppColors.primary),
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
                    Text('年龄：$_currentAge岁', style: AppStyles.bodyMedium),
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
                child: Icon(icon, color: color, size: 24),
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
      builder:
          (context) => _LifeSituationDialog(
            baziInfo: _baziInfo!,
            dayMaster: _dayMaster!,
            currentAge: _currentAge,
          ),
    );
  }

  void _generateForecast() {
    showDialog(
      context: context,
      builder:
          (context) =>
              _ForecastDialog(baziInfo: _baziInfo!, dayMaster: _dayMaster!),
    );
  }

  void _generateCharacterAnalogy() {
    showDialog(
      context: context,
      builder:
          (context) => _CharacterAnalogyDialog(
            baziInfo: _baziInfo!,
            dayMaster: _dayMaster!,
          ),
    );
  }

  /// 显示载入案例对话框
  Future<void> _showLoadCaseDialog() async {
    final savedCases = await StorageService.getSavedBaziCases();

    if (!mounted) return;

    if (savedCases.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('还没有保存的案例'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selectedCase = await showDialog<SavedBaziCase>(
      context: context,
      builder: (context) => _CaseSelectionDialog(allCases: savedCases),
    );

    if (selectedCase != null && mounted) {
      await _loadSelectedCase(selectedCase);
    }
  }

  /// 载入选中的案例
  Future<void> _loadSelectedCase(SavedBaziCase selectedCase) async {
    try {
      // 保存为当前八字
      await StorageService.saveCurrentBazi(selectedCase.baziInfo);

      // 重新加载八字数据
      await _loadBaziData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已载入案例：${selectedCase.displayTitle}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('载入失败: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 构建保存案例预览
  Widget _buildSavedCasesPreview() {
    return FutureBuilder<List<SavedBaziCase>>(
      future: StorageService.getSavedBaziCases(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final cases = snapshot.data ?? [];
        if (cases.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_open_outlined,
                    size: 48,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(height: AppStyles.spacingM),
                  const Text('还没有保存的案例', style: AppStyles.bodyMedium),
                  const SizedBox(height: AppStyles.spacingS),
                  const Text(
                    '在八字结果页面保存案例后，可以在这里快速载入',
                    style: AppStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppStyles.spacingM),
                child: Row(
                  children: [
                    const Icon(Icons.history, size: 20),
                    const SizedBox(width: AppStyles.spacingS),
                    const Text('最近保存的案例', style: AppStyles.labelStyle),
                    const Spacer(),
                    TextButton(
                      onPressed: _showLoadCaseDialog,
                      child: const Text('查看全部'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...cases
                  .take(3)
                  .map(
                    (caseItem) => ListTile(
                      title: Text(caseItem.displayTitle),
                      subtitle: Text(caseItem.formattedCreateTime),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          caseItem.baziInfo.name?.isNotEmpty == true
                              ? caseItem.baziInfo.name![0]
                              : '八',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _loadSelectedCase(caseItem),
                    ),
                  ),
              if (cases.length > 3)
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingS),
                  child: Center(
                    child: TextButton(
                      onPressed: _showLoadCaseDialog,
                      child: Text('还有 ${cases.length - 3} 个案例...'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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
  final TextEditingController _newTagController = TextEditingController();
  String _analysisResult = '';
  bool _isAnalyzing = false;

  List<String> _availableTags = [
    '已婚',
    '未婚',
    '异性恋',
    '性少数',
    '有子',
    '无子',
    '在职',
    '创业',
    '学生',
    '退休',
    '待业',
    '城市',
    '农村',
    '独居',
    '与家人同住',
  ];

  @override
  void dispose() {
    _careerController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  void _showTagManagementDialog() {
    showDialog(
      context: context,
      builder: (context) => _TagManagementDialog(
        availableTags: List.from(_availableTags),
        onTagsChanged: (updatedTags) {
          setState(() {
            _availableTags = updatedTags;
            // 移除已删除标签的选择状态
            _selectedTags.removeWhere((tag) => !_availableTags.contains(tag));
          });
        },
      ),
    );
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
                    Row(
                      children: [
                        const Text('请选择您的标签：', style: AppStyles.labelStyle),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _showTagManagementDialog,
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('管理标签'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppStyles.spacingS),
                    Wrap(
                      spacing: AppStyles.spacingS,
                      runSpacing: AppStyles.spacingS,
                      children:
                          _availableTags
                              .map(
                                (tag) => FilterChip(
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
                                ),
                              )
                              .toList(),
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
                          borderRadius: BorderRadius.circular(
                            AppStyles.radiusS,
                          ),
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
            Row(
              children: [
                if (_analysisResult.isNotEmpty && !_isAnalyzing) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveAnalysis,
                      icon: const Icon(Icons.save, size: 16),
                      label: const Text('保存结果'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isAnalyzing || _selectedTags.isEmpty
                            ? null
                            : _performAnalysis,
                    child:
                        _isAnalyzing
                            ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: AppStyles.spacingS),
                                Text('分析中...'),
                              ],
                            )
                            : Text(
                              _analysisResult.isNotEmpty ? '重新分析' : '开始分析',
                            ),
                  ),
                ),
              ],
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

      // API服务已包含内置重试机制，不需要额外超时
      final result = await apiService.analyzeLifeSituation(
        age: widget.currentAge,
        selectedLabels: _selectedTags.toList(),
        customCareer:
            _careerController.text.trim().isEmpty
                ? null
                : _careerController.text.trim(),
      );

      setState(() {
        _analysisResult = result;
      });
    } catch (e) {
      String errorMessage = '分析失败';
      if (e is TimeoutException) {
        errorMessage = '分析请求超时，请检查网络连接后重试';
      } else if (e.toString().contains('SocketException')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else {
        errorMessage = '分析失败：${e.toString()}';
      }

      setState(() {
        _analysisResult = errorMessage;
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _saveAnalysis() async {
    if (_analysisResult.isEmpty || _analysisResult.startsWith('分析失败')) return;

    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => SaveAnalysisDialog(
            functionName: '人生境况分析',
            defaultNote: widget.baziInfo.name,
          ),
    );

    if (result != null && mounted) {
      try {
        final analysis = AnalysisHistory(
          id: DateTime.now().millisecondsSinceEpoch,
          type: 'life_situation',
          result: _analysisResult,
          selectedLabels: _selectedTags.toList(),
          customCareer:
              _careerController.text.trim().isEmpty
                  ? null
                  : _careerController.text.trim(),
          functionName: '人生境况分析',
          createTime: DateTime.now().toIso8601String(),
          baziInfo: widget.baziInfo,
          userNote: result.trim().isEmpty ? null : result.trim(),
        );

        await StorageService.saveAnalysisToHistoryWithAutoTag(analysis);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('分析结果已保存到历史记录'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('保存失败: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }
}

/// 未来五年预测对话框
class _ForecastDialog extends StatefulWidget {
  final BaziInfo baziInfo;
  final String dayMaster;

  const _ForecastDialog({required this.baziInfo, required this.dayMaster});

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
              child:
                  _isGenerating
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
                            borderRadius: BorderRadius.circular(
                              AppStyles.radiusS,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _forecastResult.isEmpty
                                ? '预测结果将显示在这里'
                                : _forecastResult,
                            style: AppStyles.bodyMedium,
                          ),
                        ),
                      ),
            ),

            if (!_isGenerating &&
                _forecastResult.isNotEmpty &&
                !_forecastResult.startsWith('预测生成失败')) ...[
              const SizedBox(height: AppStyles.spacingM),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveForecast,
                      icon: const Icon(Icons.save, size: 16),
                      label: const Text('保存结果'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _generateForecast,
                      child: const Text('重新生成'),
                    ),
                  ),
                ],
              ),
            ] else if (!_isGenerating &&
                _forecastResult.startsWith('预测生成失败')) ...[
              const SizedBox(height: AppStyles.spacingM),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generateForecast,
                  child: const Text('重试'),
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

      // API服务已包含内置重试机制，不需要额外超时
      final result = await apiService.generateForecast(widget.dayMaster);

      setState(() {
        _forecastResult = result;
      });
    } catch (e) {
      String errorMessage = '预测生成失败';
      if (e is TimeoutException) {
        errorMessage = '预测请求超时，请检查网络连接后重试';
      } else if (e.toString().contains('SocketException')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else {
        errorMessage = '预测生成失败：${e.toString()}';
      }

      setState(() {
        _forecastResult = errorMessage;
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _saveForecast() async {
    if (_forecastResult.isEmpty || _forecastResult.startsWith('预测生成失败')) return;

    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => SaveAnalysisDialog(
            functionName: '未来五年预测',
            defaultNote: widget.baziInfo.name,
          ),
    );

    if (result != null && mounted) {
      try {
        final analysis = AnalysisHistory(
          id: DateTime.now().millisecondsSinceEpoch,
          type: 'forecast',
          result: _forecastResult,
          functionName: '未来五年预测',
          createTime: DateTime.now().toIso8601String(),
          baziInfo: widget.baziInfo,
          userNote: result.trim().isEmpty ? null : result.trim(),
        );

        await StorageService.saveAnalysisToHistoryWithAutoTag(analysis);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('预测结果已保存到历史记录'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('保存失败: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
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
  State<_CharacterAnalogyDialog> createState() =>
      __CharacterAnalogyDialogState();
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
              child:
                  _isGenerating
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
                            borderRadius: BorderRadius.circular(
                              AppStyles.radiusS,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _analogyResult.isEmpty
                                ? '人物比喻将显示在这里'
                                : _analogyResult,
                            style: AppStyles.bodyMedium,
                          ),
                        ),
                      ),
            ),

            if (!_isGenerating &&
                _analogyResult.isNotEmpty &&
                !_analogyResult.startsWith('人物比喻生成失败')) ...[
              const SizedBox(height: AppStyles.spacingM),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveAnalogy,
                      icon: const Icon(Icons.save, size: 16),
                      label: const Text('保存结果'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _generateAnalogy,
                      child: const Text('重新生成'),
                    ),
                  ),
                ],
              ),
            ] else if (!_isGenerating &&
                _analogyResult.startsWith('人物比喻生成失败')) ...[
              const SizedBox(height: AppStyles.spacingM),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generateAnalogy,
                  child: const Text('重试'),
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

      // API服务已包含内置重试机制，不需要额外超时
      final result = await apiService.generateCharacterAnalogy();

      setState(() {
        _analogyResult = result;
      });
    } catch (e) {
      String errorMessage = '人物比喻生成失败';
      if (e is TimeoutException) {
        errorMessage = '比喻请求超时，请检查网络连接后重试';
      } else if (e.toString().contains('SocketException')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else {
        errorMessage = '人物比喻生成失败：${e.toString()}';
      }

      setState(() {
        _analogyResult = errorMessage;
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _saveAnalogy() async {
    if (_analogyResult.isEmpty || _analogyResult.startsWith('人物比喻生成失败')) return;

    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => SaveAnalysisDialog(
            functionName: '文学人物比喻',
            defaultNote: widget.baziInfo.name,
          ),
    );

    if (result != null && mounted) {
      try {
        final analysis = AnalysisHistory(
          id: DateTime.now().millisecondsSinceEpoch,
          type: 'literary_character',
          result: _analogyResult,
          functionName: '文学人物比喻',
          createTime: DateTime.now().toIso8601String(),
          baziInfo: widget.baziInfo,
          userNote: result.trim().isEmpty ? null : result.trim(),
        );

        await StorageService.saveAnalysisToHistoryWithAutoTag(analysis);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('比喻结果已保存到历史记录'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('保存失败: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }
}

/// 案例选择对话框
class _CaseSelectionDialog extends StatefulWidget {
  final List<SavedBaziCase> allCases;

  const _CaseSelectionDialog({required this.allCases});

  @override
  State<_CaseSelectionDialog> createState() => _CaseSelectionDialogState();
}

class _CaseSelectionDialogState extends State<_CaseSelectionDialog> {
  List<SavedBaziCase> _filteredCases = [];
  List<String> _availableTags = [];
  String? _selectedTag;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final tagManager = await StorageService.getTagManager();
    setState(() {
      _availableTags = tagManager.baziTags;
      _filteredCases = widget.allCases;
      _applyFilters();
    });
  }

  void _applyFilters() {
    final searchText = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredCases = widget.allCases.where((case_) {
        // 搜索过滤
        final matchesSearch = searchText.isEmpty ||
            case_.baziInfo.name?.toLowerCase().contains(searchText) == true ||
            case_.userNote?.toLowerCase().contains(searchText) == true ||
            case_.displayTitle.toLowerCase().contains(searchText);
        
        // 标签过滤
        final matchesTag = _selectedTag == null ||
            case_.baziInfo.tags?.contains(_selectedTag) == true;
        
        return matchesSearch && matchesTag;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusL),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 450,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题
            Padding(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Row(
                children: [
                  const Icon(Icons.folder_open, color: AppColors.primary),
                  const SizedBox(width: AppStyles.spacingS),
                  const Text('选择要载入的案例', style: AppStyles.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            
            // 搜索框
            Padding(
              padding: const EdgeInsets.all(AppStyles.spacingM),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: '搜索姓名、备注...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppStyles.radiusS),
                  ),
                  isDense: true,
                ),
              ),
            ),
            
            // 标签过滤
            if (_availableTags.isNotEmpty) ...[
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingM),
                  itemCount: _availableTags.length + 1, // +1 for "全部"
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final isSelected = _selectedTag == null;
                      return Container(
                        margin: const EdgeInsets.only(right: AppStyles.spacingS),
                        child: FilterChip(
                          label: const Text('全部'),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedTag = null;
                              _applyFilters();
                            });
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      );
                    }
                    
                    final tag = _availableTags[index - 1];
                    final isSelected = _selectedTag == tag;
                    return Container(
                      margin: const EdgeInsets.only(right: AppStyles.spacingS),
                      child: FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedTag = tag;
                            _applyFilters();
                          });
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(),
            ],
            
            // 案例列表
            Expanded(
              child: _filteredCases.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppStyles.spacingL),
                      child: Center(
                        child: Text(
                          '没有找到匹配的案例',
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredCases.length,
                      itemBuilder: (context, index) {
                        final caseItem = _filteredCases[index];
                        return ListTile(
                          title: Text(caseItem.displayTitle),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${caseItem.baziInfo.name ?? '未命名'} (${caseItem.baziInfo.gender == 'male' ? '男' : '女'})',
                                style: AppStyles.bodySmall,
                              ),
                              Text(
                                '${caseItem.baziInfo.birthDate} ${caseItem.baziInfo.birthTime}',
                                style: AppStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (caseItem.baziInfo.tags != null && caseItem.baziInfo.tags!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 4,
                                  children: caseItem.baziInfo.tags!.map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              caseItem.baziInfo.name?.isNotEmpty == true
                                  ? caseItem.baziInfo.name![0]
                                  : '八',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          isThreeLine: true,
                          onTap: () => Navigator.of(context).pop(caseItem),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 标签管理对话框
class _TagManagementDialog extends StatefulWidget {
  final List<String> availableTags;
  final Function(List<String>) onTagsChanged;

  const _TagManagementDialog({
    required this.availableTags,
    required this.onTagsChanged,
  });

  @override
  State<_TagManagementDialog> createState() => _TagManagementDialogState();
}

class _TagManagementDialogState extends State<_TagManagementDialog> {
  late List<String> _tags;
  final TextEditingController _newTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tags = List.from(widget.availableTags);
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  void _addNewTag() {
    final newTag = _newTagController.text.trim();
    if (newTag.isNotEmpty && !_tags.contains(newTag)) {
      setState(() {
        _tags.add(newTag);
        _newTagController.clear();
      });
    }
  }

  void _deleteTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
  }

  void _moveTagUp(int index) {
    if (index > 0) {
      setState(() {
        final tag = _tags.removeAt(index);
        _tags.insert(index - 1, tag);
      });
    }
  }

  void _moveTagDown(int index) {
    if (index < _tags.length - 1) {
      setState(() {
        final tag = _tags.removeAt(index);
        _tags.insert(index + 1, tag);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                const Icon(Icons.label, color: AppColors.primary),
                const SizedBox(width: AppStyles.spacingS),
                const Text(
                  '标签管理',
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
            const Divider(),

            // 添加新标签
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newTagController,
                    decoration: const InputDecoration(
                      hintText: '输入新标签',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addNewTag(),
                  ),
                ),
                const SizedBox(width: AppStyles.spacingS),
                ElevatedButton(
                  onPressed: _addNewTag,
                  style: AppStyles.primaryButtonStyle,
                  child: const Text('添加'),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),

            // 标签列表
            const Text('标签列表（可拖拽排序）：', style: AppStyles.labelStyle),
            const SizedBox(height: AppStyles.spacingS),
            Expanded(
              child: _tags.isEmpty
                  ? const Center(
                      child: Text(
                        '暂无标签',
                        style: AppStyles.bodyMedium,
                      ),
                    )
                  : ReorderableListView.builder(
                      itemCount: _tags.length,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          if (newIndex > oldIndex) {
                            newIndex -= 1;
                          }
                          final tag = _tags.removeAt(oldIndex);
                          _tags.insert(newIndex, tag);
                        });
                      },
                      itemBuilder: (context, index) {
                        final tag = _tags[index];
                        return Card(
                          key: ValueKey(tag),
                          margin: const EdgeInsets.only(bottom: AppStyles.spacingXS),
                          child: ListTile(
                            title: Text(tag),
                            leading: const Icon(Icons.drag_handle),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.keyboard_arrow_up),
                                  onPressed: index > 0 ? () => _moveTagUp(index) : null,
                                  tooltip: '上移',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  onPressed: index < _tags.length - 1 
                                      ? () => _moveTagDown(index) 
                                      : null,
                                  tooltip: '下移',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteTag(index),
                                  tooltip: '删除',
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // 底部按钮
            const SizedBox(height: AppStyles.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: AppStyles.spacingM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onTagsChanged(_tags);
                      Navigator.pop(context);
                    },
                    style: AppStyles.primaryButtonStyle,
                    child: const Text('保存'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
