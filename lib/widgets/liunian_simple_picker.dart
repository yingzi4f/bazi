import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/shishen_calculator.dart';

/// 简化的流年横向选择器组件
class LiunianSimplePicker extends StatefulWidget {
  final DateTime birthDate;
  final String dayMaster;
  final Function(LiunianDetailData)? onYearChanged;

  const LiunianSimplePicker({
    super.key,
    required this.birthDate,
    required this.dayMaster,
    this.onYearChanged,
  });

  @override
  State<LiunianSimplePicker> createState() => _LiunianSimplePickerState();
}

class _LiunianSimplePickerState extends State<LiunianSimplePicker> {
  late List<LiunianDetailData> _liunianData;
  int _currentIndex = 0;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _generateLiunianData();
    // 在下一帧滚动到当前年份
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentYear();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 生成从出生到100岁的流年数据
  void _generateLiunianData() {
    _liunianData = [];
    final birthYear = widget.birthDate.year;
    final currentYear = DateTime.now().year;

    for (int i = 0; i <= 100; i++) {
      final year = birthYear + i;
      final age = i;
      final ganzhi = ShishenCalculator.calculateYearGanZhi(year);
      final tianGan = ganzhi[0];
      final diZhi = ganzhi[1];

      final tianGanShishen = ShishenCalculator.calculateTianGanShishen(
        widget.dayMaster,
        tianGan,
      );
      final tianGanShishenShort =
          ShishenCalculator.shishenShortNames[tianGanShishen] ?? tianGanShishen;

      // 计算地支的主要十神（取藏干中的第一个）
      final diZhiShishens = ShishenCalculator.calculateDiZhiShishen(
        widget.dayMaster,
        diZhi,
      );
      final diZhiMainShishen = diZhiShishens.isNotEmpty ? diZhiShishens[0] : '';
      final diZhiShishenShort =
          ShishenCalculator.shishenShortNames[diZhiMainShishen] ??
          diZhiMainShishen;

      _liunianData.add(
        LiunianDetailData(
          year: year,
          age: age,
          ganzhi: ganzhi,
          tianGanShishen: tianGanShishen,
          tianGanShishenShort: tianGanShishenShort,
          diZhiShishens: [diZhiShishenShort], // 存储地支十神简称
        ),
      );

      // 记录当前年份的索引
      if (year == currentYear) {
        _currentIndex = i;
      }
    }
  }

  /// 滚动到当前年份
  void _scrollToCurrentYear() {
    if (_scrollController.hasClients && _currentIndex > 0) {
      final double offset = _currentIndex * 80.0; // 80.0 是 itemExtent
      _scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  /// 获取天干五行颜色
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

  /// 获取地支五行颜色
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

  @override
  Widget build(BuildContext context) {
    if (_liunianData.isEmpty) {
      return Container(
        height: 200,
        decoration: AppStyles.cardDecoration,
        child: const Center(child: Text('流年数据加载中...')),
      );
    }

    return Container(
      height: 220,
      decoration: AppStyles.cardDecoration,
      child: Column(
        children: [
          // 标题栏
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.timeline, color: Colors.white),
                const SizedBox(width: AppStyles.spacingS),
                const Text(
                  '流年预览',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // 当前选中年份信息
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyles.spacingM,
              vertical: AppStyles.spacingS,
            ),
            color: AppColors.backgroundLight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_liunianData[_currentIndex].year}年',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppStyles.spacingS),
                Text(
                  '(${_liunianData[_currentIndex].age}岁)',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppStyles.spacingM),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _liunianData[_currentIndex].ganzhi,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppStyles.spacingS),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _liunianData[_currentIndex].tianGanShishenShort,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 横向滚动选择器
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                itemExtent: 80.0,
                itemCount: _liunianData.length,
                itemBuilder: (context, index) {
                  final data = _liunianData[index];
                  final isSelected = index == _currentIndex;
                  final isCurrentYear = data.year == DateTime.now().year;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = index;
                        });

                        if (widget.onYearChanged != null) {
                          widget.onYearChanged!(data);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.primary
                                  : isCurrentYear
                                  ? AppColors.accent
                                  : AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(
                            AppStyles.radiusM,
                          ),
                          border:
                              isSelected
                                  ? Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  )
                                  : null,
                          boxShadow:
                              isSelected
                                  ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                  : null,
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 年份
                            Text(
                              '${data.year}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color:
                                    isSelected || isCurrentYear
                                        ? Colors.white
                                        : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // 天干和十神
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // 天干
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? Colors.white.withValues(
                                              alpha: 0.9,
                                            )
                                            : _getTianGanColor(data.ganzhi[0]),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      data.ganzhi[0],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isSelected
                                                ? _getTianGanColor(data.ganzhi[0])
                                                : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                // 天干十神
                                Text(
                                  data.tianGanShishenShort,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isSelected || isCurrentYear
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),

                            // 地支和十神
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // 地支
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? Colors.white.withValues(
                                              alpha: 0.9,
                                            )
                                            : _getDiZhiColor(data.ganzhi[1]),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      data.ganzhi[1],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isSelected
                                                ? _getDiZhiColor(data.ganzhi[1])
                                                : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                // 地支十神
                                Text(
                                  data.diZhiShishens.isNotEmpty
                                      ? data.diZhiShishens[0]
                                      : '',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isSelected || isCurrentYear
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
