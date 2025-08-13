import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/shishen_calculator.dart';

/// 流年滑轮选择器组件
class LiunianWheelPicker extends StatefulWidget {
  final DateTime birthDate;
  final String dayMaster;
  final Function(LiunianDetailData)? onYearChanged;

  const LiunianWheelPicker({
    super.key,
    required this.birthDate,
    required this.dayMaster,
    this.onYearChanged,
  });

  @override
  State<LiunianWheelPicker> createState() => _LiunianWheelPickerState();
}

class _LiunianWheelPickerState extends State<LiunianWheelPicker> {
  late ScrollController _scrollController;
  late List<LiunianDetailData> _liunianData;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _generateLiunianData();
    _initializeScrollController();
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
      final diZhiShishens = ShishenCalculator.calculateDiZhiShishen(
        widget.dayMaster,
        diZhi,
      );

      _liunianData.add(
        LiunianDetailData(
          year: year,
          age: age,
          ganzhi: ganzhi,
          tianGanShishen: tianGanShishen,
          tianGanShishenShort: tianGanShishenShort,
          diZhiShishens: diZhiShishens,
        ),
      );

      // 记录当前年份的索引
      if (year == currentYear) {
        _currentIndex = i;
      }
    }
  }

  /// 初始化滚动控制器，定位到当前年份
  void _initializeScrollController() {
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        const itemHeight = 60.0;
        final targetOffset =
            _currentIndex * itemHeight - (3 * itemHeight); // 居中显示
        _scrollController.animateTo(
          targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  /// 处理滚动变化，更新当前选中的年份
  void _onScroll() {
    if (_scrollController.hasClients) {
      const itemHeight = 60.0;
      final offset = _scrollController.offset;
      final index = (offset / itemHeight + 0.5).round().clamp(
        0,
        _liunianData.length - 1,
      );

      if (index != _currentIndex) {
        setState(() {
          _currentIndex = index;
        });

        if (widget.onYearChanged != null) {
          widget.onYearChanged!(_liunianData[_currentIndex]);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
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
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '滑轮选择',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 当前选中年份信息
          if (_liunianData.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppStyles.spacingS),
              color: AppColors.backgroundLight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoChip('年份', '${_liunianData[_currentIndex].year}年'),
                  _buildInfoChip('年龄', '${_liunianData[_currentIndex].age}岁'),
                  _buildInfoChip('干支', _liunianData[_currentIndex].ganzhi),
                  _buildInfoChip(
                    '十神',
                    _liunianData[_currentIndex].tianGanShishenShort,
                  ),
                ],
              ),
            ),
          ],

          // 滚轮选择器
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification) {
                  _onScroll();
                }
                return false;
              },
              child: ListView.builder(
                controller: _scrollController,
                itemExtent: 60.0,
                itemCount: _liunianData.length,
                itemBuilder: (context, index) {
                  final data = _liunianData[index];
                  final isSelected = index == _currentIndex;
                  final isCurrentYear = data.year == DateTime.now().year;

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : isCurrentYear
                              ? AppColors.accent.withValues(alpha: 0.1)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppStyles.radiusS),
                      border:
                          isSelected
                              ? Border.all(color: AppColors.primary, width: 2)
                              : isCurrentYear
                              ? Border.all(color: AppColors.accent, width: 1)
                              : null,
                    ),
                    child: ListTile(
                      dense: true,
                      title: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Text(
                              '${data.year}',
                              style: TextStyle(
                                fontWeight:
                                    isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                color:
                                    isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 40,
                            child: Text(
                              '${data.age}岁',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    isSelected
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 50,
                            child: Text(
                              data.ganzhi,
                              style: TextStyle(
                                fontWeight:
                                    isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                color:
                                    isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? AppColors.primary
                                      : AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              data.tianGanShishenShort,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          _currentIndex = index;
                        });

                        const itemHeight = 60.0;
                        final targetOffset =
                            index * itemHeight - (3 * itemHeight);
                        _scrollController.animateTo(
                          targetOffset.clamp(
                            0.0,
                            _scrollController.position.maxScrollExtent,
                          ),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );

                        if (widget.onYearChanged != null) {
                          widget.onYearChanged!(data);
                        }
                      },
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

  Widget _buildInfoChip(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
