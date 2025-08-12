import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import '../models/bazi_info.dart';

/// 基于lunar.js的八字计算器
/// 直接调用JavaScript lunar.js库进行准确计算
class DartBaziCalculator {
  static bool _isInitialized = false;
  static bool _lunarJsLoaded = false;

  /// 初始化计算器
  static Future<void> initialize() async {
    if (_isInitialized) return;

    if (kIsWeb) {
      await _loadLunarJs();
    }

    if (kDebugMode) {
      print('八字计算器初始化完成');
    }
    _isInitialized = true;
  }

  /// 加载lunar.js库
  static Future<void> _loadLunarJs() async {
    if (_lunarJsLoaded) return;

    try {
      // 检查是否已经加载了lunar.js
      if (js.context.hasProperty('Solar')) {
        _lunarJsLoaded = true;
        return;
      }

      // 动态加载lunar.js
      final script = html.ScriptElement()
        ..src = './lunar.js'
        ..type = 'text/javascript';

      final completer = Completer<void>();

      script.onLoad.listen((_) {
        _lunarJsLoaded = true;
        completer.complete();
      });

      script.onError.listen((_) {
        completer.completeError('Failed to load lunar.js');
      });

      html.document.head!.append(script);

      await completer.future;

      if (kDebugMode) {
        print('lunar.js加载成功');
      }
    } catch (e) {
      if (kDebugMode) {
        print('lunar.js加载失败: $e');
      }
      // 如果加载失败，使用备用算法
      _lunarJsLoaded = false;
    }
  }

  // 六十甲子表
  static const List<String> _sixtyJiazi = [
    '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
    '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
    '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
    '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
    '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
    '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥'
  ];

  // 地支藏干表
  static const Map<String, List<String>> _diZhiCangGan = {
    '子': ['癸'],
    '丑': ['己', '癸', '辛'],
    '寅': ['甲', '丙', '戊'],
    '卯': ['乙'],
    '辰': ['戊', '乙', '癸'],
    '巳': ['丙', '庚', '戊'],
    '午': ['丁', '己'],
    '未': ['己', '丁', '乙'],
    '申': ['庚', '壬', '戊'],
    '酉': ['辛'],
    '戌': ['戊', '辛', '丁'],
    '亥': ['壬', '甲']
  };

  // 天干（用于十神计算）
  static const List<String> _tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];

  /// 计算八字
  static Future<BaziResult> calculateBazi(
    DateTime birthDate,
    DateTime birthTime,
    int dayunStartAge, {
    String gender = 'male',
    int timezone = 8,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      String yearGanZhi, monthGanZhi, dayGanZhi, hourGanZhi;

      if (kIsWeb && _lunarJsLoaded) {
        // 使用lunar.js计算
        final result = await _calculateWithLunarJs(birthDate, birthTime, timezone);
        yearGanZhi = result['year'] ?? '';
        monthGanZhi = result['month'] ?? '';
        dayGanZhi = result['day'] ?? '';
        hourGanZhi = result['hour'] ?? '';
      } else {
        // 备用：使用简单的默认值（实际应用中应该有完整的备用算法）
        throw Exception('lunar.js未加载，无法计算八字');
      }

      final dayMaster = dayGanZhi[0];

      // 构建八字数据
      final baziData = [
        BaziData(
          label: '年柱',
          value: yearGanZhi,
          wuxing: _getWuxing(yearGanZhi[0]),
          shishen: _getTenGod(yearGanZhi[0], dayMaster),
          mainStar: _getTenGod(yearGanZhi[0], dayMaster),  // 主星：天干十神
          subStars: _getSubStars(yearGanZhi[1], dayMaster),  // 副星：地支藏干十神
        ),
        BaziData(
          label: '月柱',
          value: monthGanZhi,
          wuxing: _getWuxing(monthGanZhi[0]),
          shishen: _getTenGod(monthGanZhi[0], dayMaster),
          mainStar: _getTenGod(monthGanZhi[0], dayMaster),
          subStars: _getSubStars(monthGanZhi[1], dayMaster),
        ),
        BaziData(
          label: '日柱',
          value: dayGanZhi,
          wuxing: _getWuxing(dayGanZhi[0]),
          shishen: '日主',
          mainStar: '日主',  // 日柱主星固定为日主
          subStars: _getSubStars(dayGanZhi[1], dayMaster),
        ),
        BaziData(
          label: '时柱',
          value: hourGanZhi,
          wuxing: _getWuxing(hourGanZhi[0]),
          shishen: _getTenGod(hourGanZhi[0], dayMaster),
          mainStar: _getTenGod(hourGanZhi[0], dayMaster),
          subStars: _getSubStars(hourGanZhi[1], dayMaster),
        ),
      ];

      // 计算大运
      final dayunData = _calculateDayun(monthGanZhi, birthDate.year, dayunStartAge, dayMaster, gender, yearGanZhi[0]);

      // 计算藏干信息
      final cangGanInfo = _calculateCangGan(yearGanZhi, monthGanZhi, dayGanZhi, hourGanZhi, dayMaster);

      return BaziResult(
        baziData: baziData,
        dayunData: dayunData,
        dayMaster: dayMaster,
        cangGanInfo: cangGanInfo,
      );

    } catch (error) {
      if (kDebugMode) {
        print('八字计算错误: $error');
      }
      throw Exception('八字计算失败: $error');
    }
  }

  /// 使用lunar.js计算八字
  static Future<Map<String, String>> _calculateWithLunarJs(
    DateTime birthDate,
    DateTime birthTime,
    int timezone,
  ) async {
    try {
      // 创建JavaScript日期对象
      final year = birthDate.year;
      final month = birthDate.month;
      final day = birthDate.day;
      final hour = birthTime.hour;
      final minute = birthTime.minute;

      // 调用JavaScript函数
      final jsResult = js.context.callMethod('calculateBaziWithLunar', [
        year, month, day, hour, minute, timezone
      ]);

      if (jsResult == null) {
        throw Exception('lunar.js计算返回null');
      }

      // 转换结果
      return {
        'year': jsResult['year'],
        'month': jsResult['month'],
        'day': jsResult['day'],
        'hour': jsResult['hour'],
      };

    } catch (e) {
      if (kDebugMode) {
        print('lunar.js计算失败: $e');
      }
      rethrow;
    }
  }

  // 手动计算方法已移除，现在直接使用lunar.js进行计算

  // 手动计算的辅助方法已移除，现在使用lunar.js

  /// 获取副星（地支藏干十神）
  static List<String> _getSubStars(String branch, String dayMaster) {
    const hiddenStems = {
      '子': ['癸'],
      '丑': ['己', '癸', '辛'],
      '寅': ['甲', '丙', '戊'],
      '卯': ['乙'],
      '辰': ['戊', '乙', '癸'],
      '巳': ['丙', '庚', '戊'],
      '午': ['丁', '己'],
      '未': ['己', '丁', '乙'],
      '申': ['庚', '壬', '戊'],
      '酉': ['辛'],
      '戌': ['戊', '辛', '丁'],
      '亥': ['壬', '甲']
    };

    final stems = hiddenStems[branch] ?? [];
    return stems.map((stem) => _getTenGod(stem, dayMaster)).toList();
  }

  /// 获取五行
  static String _getWuxing(String gan) {
    const wuxingMap = {
      '甲': '木', '乙': '木',
      '丙': '火', '丁': '火',
      '戊': '土', '己': '土',
      '庚': '金', '辛': '金',
      '壬': '水', '癸': '水'
    };
    return wuxingMap[gan] ?? '';
  }

  /// 计算十神关系
  static String _getTenGod(String targetStem, String dayStem) {
    final dayIndex = _tianGan.indexOf(dayStem);
    final targetIndex = _tianGan.indexOf(targetStem);
    
    if (dayIndex == -1 || targetIndex == -1) return '';
    
    final dayYinYang = dayIndex % 2;
    final targetYinYang = targetIndex % 2;
    final diff = (targetIndex - dayIndex + 10) % 10;
    
    if (diff == 0) return '比肩';
    if (diff == 1) return dayYinYang == targetYinYang ? '比肩' : '劫财';
    if (diff == 2) return dayYinYang == 0 ? '食神' : '伤官';
    if (diff == 3) return dayYinYang == 1 ? '食神' : '伤官';
    if (diff == 4) return dayYinYang == 0 ? '偏财' : '正财';
    if (diff == 5) return dayYinYang == 1 ? '偏财' : '正财';
    if (diff == 6) return dayYinYang == 0 ? '七杀' : '正官';
    if (diff == 7) return dayYinYang == 1 ? '七杀' : '正官';
    if (diff == 8) return dayYinYang == 0 ? '偏印' : '正印';
    if (diff == 9) return dayYinYang == 1 ? '偏印' : '正印';
    
    return '';
  }

  /// 计算大运
  static List<DayunData> _calculateDayun(String monthGanZhi, int birthYear, int startAge, String dayMaster, String gender, String yearGan) {
    final startIndex = _sixtyJiazi.indexOf(monthGanZhi);
    final dayunList = <DayunData>[];

    // 判断顺排还是逆排
    final yearGanIndex = _tianGan.indexOf(yearGan);
    final isYangYear = yearGanIndex % 2 == 0;
    final isShunPai = (isYangYear && gender == 'male') || (!isYangYear && gender == 'female');

    for (int i = 0; i < 8; i++) {
      final stepStartAge = startAge + i * 10;
      final stepEndAge = stepStartAge + 9;
      final startYear = birthYear + stepStartAge;
      final endYear = startYear + 9;

      final offset = isShunPai ? i + 1 : -i - 1;
      final dayunIndex = (startIndex + offset + 60) % 60;
      final dayunGanZhi = _sixtyJiazi[dayunIndex];

      final dayunWuXing = _getWuxing(dayunGanZhi[0]);
      final dayunShiShen = _getTenGod(dayunGanZhi[0], dayMaster);

      dayunList.add(DayunData(
        age: '$stepStartAge-$stepEndAge岁',
        year: '$startYear-$endYear',
        ganzhi: dayunGanZhi,
        wuxing: dayunWuXing,
        shishen: dayunShiShen,
      ));
    }

    return dayunList;
  }

  /// 计算藏干信息
  static CangGanInfo _calculateCangGan(String yearGanZhi, String monthGanZhi, String dayGanZhi, String hourGanZhi, String dayMaster) {
    List<String> getCangGanShishen(String branch) {
      final stems = _diZhiCangGan[branch] ?? [];
      return stems.map((stem) => _getTenGod(stem, dayMaster)).toList();
    }

    return CangGanInfo(
      yearGanShishen: _getTenGod(yearGanZhi[0], dayMaster),
      yearZhiShishen: getCangGanShishen(yearGanZhi[1]),
      monthGanShishen: _getTenGod(monthGanZhi[0], dayMaster),
      monthZhiShishen: getCangGanShishen(monthGanZhi[1]),
      dayZhiShishen: getCangGanShishen(dayGanZhi[1]),
      hourGanShishen: _getTenGod(hourGanZhi[0], dayMaster),
      hourZhiShishen: getCangGanShishen(hourGanZhi[1]),
    );
  }
}
