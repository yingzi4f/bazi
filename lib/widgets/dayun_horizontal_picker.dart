import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/shishen_calculator.dart';

/// 大运横向选择器组件
class DayunHorizontalPicker extends StatefulWidget {
  final List<DayunData> dayunData;
  final String dayMaster;
  final Function(DayunData)? onDayunChanged;

  const DayunHorizontalPicker({
    super.key,
    required this.dayunData,
    required this.dayMaster,
    this.onDayunChanged,
  });

  @override
  State<DayunHorizontalPicker> createState() => _DayunHorizontalPickerState();
}

class _DayunHorizontalPickerState extends State<DayunHorizontalPicker> {
  late List<DayunDetailData> _dayunDetailData;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _generateDayunDetailData();
  }

  /// 生成大运详细数据
  void _generateDayunDetailData() {
    _dayunDetailData = [];

    for (int i = 0; i < widget.dayunData.length; i++) {
      final dayun = widget.dayunData[i];
      final tianGan = dayun.pillar[0];
      final diZhi = dayun.pillar[1];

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

      _dayunDetailData.add(
        DayunDetailData(
          pillar: dayun.pillar,
          ageRange: dayun.ageRange,
          tianGan: tianGan,
          diZhi: diZhi,
          tianGanShishen: tianGanShishen,
          tianGanShishenShort: tianGanShishenShort,
          diZhiShishen: diZhiMainShishen,
          diZhiShishenShort: diZhiShishenShort,
        ),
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
    if (_dayunDetailData.isEmpty) {
      return Container(
        height: 220,
        decoration: AppStyles.cardDecoration,
        child: const Center(child: Text('大运数据加载中...')),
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
                const Icon(Icons.table_chart, color: Colors.white),
                const SizedBox(width: AppStyles.spacingS),
                const Text(
                  '大运排盘',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // 当前选中大运信息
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
                  _dayunDetailData[_currentIndex].pillar,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppStyles.spacingS),
                Text(
                  '(${_dayunDetailData[_currentIndex].ageRange})',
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
                    '${_dayunDetailData[_currentIndex].tianGanShishenShort}/${_dayunDetailData[_currentIndex].diZhiShishenShort}',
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
                scrollDirection: Axis.horizontal,
                itemExtent: 90.0,
                itemCount: _dayunDetailData.length,
                itemBuilder: (context, index) {
                  final data = _dayunDetailData[index];
                  final isSelected = index == _currentIndex;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = index;
                        });

                        if (widget.onDayunChanged != null) {
                          widget.onDayunChanged!(widget.dayunData[index]);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.primary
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
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 大运干支
                            Text(
                              data.pillar,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color:
                                    isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),

                            // 年龄范围
                            Text(
                              data.ageRange,
                              style: TextStyle(
                                fontSize: 10,
                                color:
                                    isSelected
                                        ? Colors.white70
                                        : AppColors.textSecondary,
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
                                            : _getTianGanColor(data.tianGan),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      data.tianGan,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isSelected
                                                ? _getTianGanColor(data.tianGan)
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
                                        isSelected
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
                                            : _getDiZhiColor(data.diZhi),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      data.diZhi,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isSelected
                                                ? _getDiZhiColor(data.diZhi)
                                                : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                // 地支十神
                                Text(
                                  data.diZhiShishenShort,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isSelected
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

/// 大运详细数据模型
class DayunDetailData {
  final String pillar;
  final String ageRange;
  final String tianGan;
  final String diZhi;
  final String tianGanShishen;
  final String tianGanShishenShort;
  final String diZhiShishen;
  final String diZhiShishenShort;

  const DayunDetailData({
    required this.pillar,
    required this.ageRange,
    required this.tianGan,
    required this.diZhi,
    required this.tianGanShishen,
    required this.tianGanShishenShort,
    required this.diZhiShishen,
    required this.diZhiShishenShort,
  });
}
