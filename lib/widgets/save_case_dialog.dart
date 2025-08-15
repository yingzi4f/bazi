import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';

/// 保存案例对话框
class SaveCaseDialog extends StatefulWidget {
  final BaziInfo baziInfo;
  final BaziResult? baziResult;
  final Map<String, String>? aiAnalysisResults;

  const SaveCaseDialog({
    super.key,
    required this.baziInfo,
    this.baziResult,
    this.aiAnalysisResults,
  });

  @override
  State<SaveCaseDialog> createState() => _SaveCaseDialogState();
}

class _SaveCaseDialogState extends State<SaveCaseDialog> {
  final _noteController = TextEditingController();
  final Map<String, bool> _selectedAnalysis = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 初始化选择状态，默认全部选中
    if (widget.aiAnalysisResults != null) {
      for (final key in widget.aiAnalysisResults!.keys) {
        _selectedAnalysis[key] = true;
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _getAnalysisDisplayName(String key) {
    switch (key) {
      case 'basic_analysis':
        return '基础性格分析';
      case 'dayun_analysis':
        return '大运分析';
      case 'life_situation':
        return '人生状况分析';
      case 'forecast':
        return '流年近况';
      case 'literary_character':
        return '文学人物比喻';
      case 'custom_analysis':
        return '自定义分析';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusL),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 固定的标题区域
            Container(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Row(
                children: [
                  const Icon(
                    Icons.save_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                  const Text('保存八字案例', style: AppStyles.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    iconSize: 20,
                  ),
                ],
              ),
            ),

            // 可滚动的内容区域
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 基本信息显示
            Container(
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
                        Icon(Icons.person, color: Colors.white, size: 20),
                        SizedBox(width: AppStyles.spacingS),
                        Text(
                          '八字信息',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppStyles.spacingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('姓名', widget.baziInfo.name ?? "未设置"),
                        _buildInfoRow(
                          '出生',
                          '${widget.baziInfo.birthDate} ${widget.baziInfo.birthTime}',
                        ),
                        _buildInfoRow(
                          '性别',
                          widget.baziInfo.gender == 'male' ? '男' : '女',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppStyles.spacingM),

            // 用户笔记输入
            TextField(
              controller: _noteController,
              maxLines: 3,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: '添加笔记（可选）',
                hintText: '输入你对这个八字的笔记或备注...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppStyles.spacingM),

            // AI分析结果选择
            if (widget.aiAnalysisResults != null &&
                widget.aiAnalysisResults!.isNotEmpty) ...[
              Container(
                decoration: AppStyles.cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingM),
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppStyles.radiusM),
                          topRight: Radius.circular(AppStyles.radiusM),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.psychology, color: Colors.white, size: 20),
                          SizedBox(width: AppStyles.spacingS),
                          Text(
                            '选择要保存的AI分析结果',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: SingleChildScrollView(
                          child: Column(
                            children:
                                widget.aiAnalysisResults!.keys.map((key) {
                                  final analysis =
                                      widget.aiAnalysisResults![key]!;
                                  final displayName = _getAnalysisDisplayName(
                                    key,
                                  );
                                  final preview =
                                      analysis.length > 50
                                          ? '${analysis.substring(0, 50)}...'
                                          : analysis;

                                  return CheckboxListTile(
                                    title: Text(
                                      displayName,
                                      style: AppStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.backgroundLight,
                                        borderRadius: BorderRadius.circular(
                                          AppStyles.radiusS,
                                        ),
                                      ),
                                      child: Text(
                                        preview,
                                        style: AppStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    value: _selectedAnalysis[key] ?? false,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedAnalysis[key] = value ?? false;
                                      });
                                    },
                                    dense: false,
                                    activeColor: AppColors.accent,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppStyles.spacingM,
                                      vertical: AppStyles.spacingXS,
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppStyles.spacingM),
            ],
                  ],
                ),
              ),
            ),

            // 固定的按钮区域
            Container(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                  ElevatedButton(
                    onPressed: _isLoading ? null : () {
                      print('保存按钮被点击，_isLoading: $_isLoading');
                      _saveCaseToStorage();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 2,
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : const Text('保存'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCaseToStorage() async {
    print('_saveCaseToStorage 方法被调用');
    setState(() {
      _isLoading = true;
    });

    try {
      // 筛选用户选择的AI分析结果
      Map<String, String>? selectedResults;
      if (widget.aiAnalysisResults != null) {
        selectedResults = {};
        for (final entry in widget.aiAnalysisResults!.entries) {
          if (_selectedAnalysis[entry.key] == true) {
            selectedResults[entry.key] = entry.value;
          }
        }
      }

      final savedCase = SavedBaziCase(
        id: DateTime.now().millisecondsSinceEpoch,
        baziInfo: widget.baziInfo,
        baziResult: widget.baziResult,
        userNote:
            _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
        aiAnalysisResults:
            selectedResults?.isEmpty == true ? null : selectedResults,
        createTime: DateTime.now().toIso8601String(),
      );

      await StorageService.saveBaziCase(savedCase);

      if (mounted) {
        Navigator.of(context).pop(true); // 返回true表示保存成功
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('八字案例保存成功！'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $error'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label:',
              style: AppStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppStyles.spacingS),
          Expanded(child: Text(value, style: AppStyles.bodyMedium)),
        ],
      ),
    );
  }
}
