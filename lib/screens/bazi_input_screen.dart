import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
// import '../services/dart_bazi_calculator.dart';
import 'result_screen.dart';
import 'settings_screen.dart';
import '../widgets/tag_selector.dart';

class BaziInputScreen extends StatefulWidget {
  const BaziInputScreen({super.key});

  @override
  State<BaziInputScreen> createState() => _BaziInputScreenState();
}

class _BaziInputScreenState extends State<BaziInputScreen> {
  final _nameController = TextEditingController();
  final _timeController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedGender;
  int _dayunStartAge = 3; // 默认3岁起大运
  List<String> _selectedTags = []; // 选择的标签

  @override
  void dispose() {
    _nameController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    return _selectedDate != null &&
        _timeController.text.trim().isNotEmpty &&
        _isValidTimeFormat(_timeController.text.trim()) &&
        _selectedGender != null;
  }

  bool _isValidTimeFormat(String time) {
    if (time.isEmpty) return false;
    
    // 支持 HH:mm 格式
    final timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):([0-5][0-9])$');
    if (timeRegex.hasMatch(time)) {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59;
    }
    
    return false;
  }

  Future<void> _selectDate() async {
    try {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        locale: const Locale('zh', 'CN'),
        helpText: '选择出生日期',
        cancelText: '取消',
        confirmText: '确定',
        fieldLabelText: '出生日期',
        fieldHintText: '年/月/日',
      );

      if (picked != null) {
        setState(() {
          _selectedDate = picked;
        });
      }
    } catch (error) {
      print('日期选择器错误: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('日期选择失败: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }


  void _selectGender(String gender) {
    setState(() {
      _selectedGender = gender;
    });
  }

  Future<void> _analyzeBazi() async {
    if (!_canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请完善信息'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final baziInfo = BaziInfo(
      birthDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      birthTime: _timeController.text.trim(),
      gender: _selectedGender!,
      name:
          _nameController.text.trim().isEmpty
              ? null
              : _nameController.text.trim(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      tags: _selectedTags.isEmpty ? null : _selectedTags,
    );

    // 保存到本地存储，同时保存大运起始年龄
    await StorageService.saveCurrentBazi(baziInfo);
    await StorageService.saveDayunStartAge(_dayunStartAge);

    // 跳转到结果页面
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ResultScreen()),
      );
    }
  }

  void _goToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppStyles.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: Column(
              children: [
                // 头部
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '八字算命',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: AppStyles.spacingXS),
                          Text('专业命理分析，助您了解人生', style: AppStyles.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _goToSettings,
                      icon: const Icon(Icons.settings),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.1,
                        ),
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppStyles.spacingXL),

                // 表单内容
                Expanded(
                  child: Container(
                    decoration: AppStyles.cardDecoration,
                    padding: const EdgeInsets.all(AppStyles.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '请输入您的八字信息',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppStyles.spacingL),

                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 出生日期
                                const Text('出生日期', style: AppStyles.labelStyle),
                                const SizedBox(height: AppStyles.spacingS),
                                InkWell(
                                  onTap: _selectDate,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      AppStyles.spacingM,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          AppStyles.inputDecoration.fillColor,
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppStyles.radiusM,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _selectedDate != null
                                              ? DateFormat(
                                                'yyyy年MM月dd日',
                                              ).format(_selectedDate!)
                                              : '请选择出生日期',
                                          style: TextStyle(
                                            color:
                                                _selectedDate != null
                                                    ? AppColors.textPrimary
                                                    : AppColors.textLight,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_drop_down,
                                          color: AppColors.textLight,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: AppStyles.spacingL),

                                // 出生时间
                                const Text('出生时间（如：14:30）', style: AppStyles.labelStyle),
                                const SizedBox(height: AppStyles.spacingS),
                                TextField(
                                  controller: _timeController,
                                  keyboardType: TextInputType.datetime,
                                  decoration: AppStyles.inputDecoration.copyWith(
                                    hintText: '请输入出生时间（如：14:30）',
                                    errorText: _timeController.text.isNotEmpty &&
                                            !_isValidTimeFormat(_timeController.text.trim())
                                        ? '请输入正确的时间格式（如：14:30）'
                                        : null,
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      // 触发界面更新以显示验证状态
                                    });
                                  },
                                ),

                                const SizedBox(height: AppStyles.spacingL),

                                // 性别选择
                                const Text('性别', style: AppStyles.labelStyle),
                                const SizedBox(height: AppStyles.spacingS),
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _selectGender('male'),
                                        child: Container(
                                          padding: const EdgeInsets.all(
                                            AppStyles.spacingM,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                _selectedGender == 'male'
                                                    ? AppColors.primary
                                                    : AppStyles
                                                        .inputDecoration
                                                        .fillColor,
                                            border: Border.all(
                                              color:
                                                  _selectedGender == 'male'
                                                      ? AppColors.primary
                                                      : AppColors.border,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              AppStyles.radiusM,
                                            ),
                                          ),
                                          child: Text(
                                            '男',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color:
                                                  _selectedGender == 'male'
                                                      ? Colors.white
                                                      : AppColors.textPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppStyles.spacingM),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _selectGender('female'),
                                        child: Container(
                                          padding: const EdgeInsets.all(
                                            AppStyles.spacingM,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                _selectedGender == 'female'
                                                    ? AppColors.primary
                                                    : AppStyles
                                                        .inputDecoration
                                                        .fillColor,
                                            border: Border.all(
                                              color:
                                                  _selectedGender == 'female'
                                                      ? AppColors.primary
                                                      : AppColors.border,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              AppStyles.radiusM,
                                            ),
                                          ),
                                          child: Text(
                                            '女',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color:
                                                  _selectedGender == 'female'
                                                      ? Colors.white
                                                      : AppColors.textPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: AppStyles.spacingL),

                                // 姓名（可选）
                                const Text(
                                  '姓名（可选）',
                                  style: AppStyles.labelStyle,
                                ),
                                const SizedBox(height: AppStyles.spacingS),
                                TextField(
                                  controller: _nameController,
                                  decoration: AppStyles.inputDecoration
                                      .copyWith(hintText: '请输入姓名'),
                                ),

                                const SizedBox(height: AppStyles.spacingL),

                                // 大运起始年龄
                                const Text(
                                  '大运起始年龄',
                                  style: AppStyles.labelStyle,
                                ),
                                const SizedBox(height: AppStyles.spacingS),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppStyles.spacingM,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppStyles.inputDecoration.fillColor,
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(
                                      AppStyles.radiusM,
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: _dayunStartAge,
                                      isExpanded: true,
                                      hint: const Text('选择大运起始年龄'),
                                      items:
                                          List.generate(
                                            11,
                                            (index) => index,
                                          ).map((age) {
                                            return DropdownMenuItem<int>(
                                              value: age,
                                              child: Text('${age}岁'),
                                            );
                                          }).toList(),
                                      onChanged: (int? newValue) {
                                        if (newValue != null) {
                                          setState(() {
                                            _dayunStartAge = newValue;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppStyles.spacingL),

                        // 标签选择
                        TagSelector(
                          selectedTags: _selectedTags,
                          onTagsChanged: (tags) {
                            setState(() {
                              _selectedTags = tags;
                            });
                          },
                          hintText: '选择标签（可选）',
                        ),

                        const SizedBox(height: AppStyles.spacingL),

                        // 提交按钮
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _canSubmit ? _analyzeBazi : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  _canSubmit
                                      ? AppColors.primary
                                      : AppColors.textLight,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: AppStyles.spacingM,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppStyles.radiusM,
                                ),
                              ),
                            ),
                            child: const Text(
                              '开始分析八字',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
