import '../models/bazi_info.dart';

/// 标准八字排盘算法 - 基于 mybazi.net 的标准算法
class StandardBaziAlgorithm {
  // 天干
  static const List<String> _tianGan = [
    '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'
  ];
  
  // 地支
  static const List<String> _diZhi = [
    '子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'
  ];
  
  // 六十甲子
  static const List<String> _sixtyJiazi = [
    '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
    '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
    '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
    '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
    '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
    '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥'
  ];
  
  // 天干对应五行
  static const Map<String, String> _tianGanWuXing = {
    '甲': '木', '乙': '木', '丙': '火', '丁': '火', '戊': '土',
    '己': '土', '庚': '金', '辛': '金', '壬': '水', '癸': '水'
  };
  
  // 地支对应五行
  static const Map<String, String> _diZhiWuXing = {
    '子': '水', '丑': '土', '寅': '木', '卯': '木', '辰': '土', '巳': '火',
    '午': '火', '未': '土', '申': '金', '酉': '金', '戌': '土', '亥': '水'
  };
  
  // 地支藏干表（标准版本）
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
  
  // 节气对应月份（以节气为分界）
  static const Map<int, String> _solarMonthToZhi = {
    1: '寅',  // 立春开始
    2: '卯',  // 惊蛰开始
    3: '辰',  // 清明开始
    4: '巳',  // 立夏开始
    5: '午',  // 芒种开始
    6: '未',  // 小暑开始
    7: '申',  // 立秋开始
    8: '酉',  // 白露开始
    9: '戌',  // 寒露开始
    10: '亥', // 立冬开始
    11: '子', // 大雪开始
    12: '丑', // 小寒开始
  };
  
  // 时辰对应地支
  static const Map<int, String> _hourToZhi = {
    23: '子', 0: '子', 1: '丑', 2: '丑', 3: '寅', 4: '寅',
    5: '卯', 6: '卯', 7: '辰', 8: '辰', 9: '巳', 10: '巳',
    11: '午', 12: '午', 13: '未', 14: '未', 15: '申', 16: '申',
    17: '酉', 18: '酉', 19: '戌', 20: '戌', 21: '亥', 22: '亥'
  };

  /// 计算完整的八字信息
  static BaziResult calculateBazi(DateTime birthDate, DateTime birthTime, int dayunStartAge) {
    // 1. 排年柱（以立春为界）
    final yearGanZhi = _calculateYearPillar(birthDate);
    
    // 2. 排月柱（以节气为界，使用五虎遁）
    final monthGanZhi = _calculateMonthPillar(birthDate, yearGanZhi[0]);
    
    // 3. 排日柱（使用万年历基准）
    final dayGanZhi = _calculateDayPillar(birthDate);
    
    // 4. 排时柱（使用五鼠遁）
    final hourGanZhi = _calculateHourPillar(birthTime, dayGanZhi[0]);
    
    // 日干作为日主
    final dayMaster = dayGanZhi[0];
    
    // 构建八字数据
    final baziData = [
      BaziData(
        label: '年柱',
        value: yearGanZhi,
        wuxing: _tianGanWuXing[yearGanZhi[0]]!,
        shishen: _calculateShiShen(dayMaster, yearGanZhi[0]),
        mainStar: _calculateShiShen(dayMaster, yearGanZhi[0]),
        subStars: _getSubStars(yearGanZhi[1], dayMaster),
      ),
      BaziData(
        label: '月柱',
        value: monthGanZhi,
        wuxing: _tianGanWuXing[monthGanZhi[0]]!,
        shishen: _calculateShiShen(dayMaster, monthGanZhi[0]),
        mainStar: _calculateShiShen(dayMaster, monthGanZhi[0]),
        subStars: _getSubStars(monthGanZhi[1], dayMaster),
      ),
      BaziData(
        label: '日柱',
        value: dayGanZhi,
        wuxing: _tianGanWuXing[dayGanZhi[0]]!,
        shishen: '日主',
        mainStar: '日主',
        subStars: _getSubStars(dayGanZhi[1], dayMaster),
      ),
      BaziData(
        label: '时柱',
        value: hourGanZhi,
        wuxing: _tianGanWuXing[hourGanZhi[0]]!,
        shishen: _calculateShiShen(dayMaster, hourGanZhi[0]),
        mainStar: _calculateShiShen(dayMaster, hourGanZhi[0]),
        subStars: _getSubStars(hourGanZhi[1], dayMaster),
      ),
    ];
    
    // 计算藏干信息
    final cangGanInfo = _calculateCangGanInfo(dayMaster, yearGanZhi, monthGanZhi, dayGanZhi, hourGanZhi);

    // 计算大运
    final dayunData = _calculateDayun(monthGanZhi, birthDate.year, dayunStartAge, dayMaster);

    return BaziResult(
      baziData: baziData,
      dayunData: dayunData,
      dayMaster: dayMaster,
      cangGanInfo: cangGanInfo,
    );
  }

  /// 1. 排年柱 - 以立春为分界
  static String _calculateYearPillar(DateTime date) {
    int year = date.year;
    
    // 立春大致在2月4日，精确判断需要查节气表
    // 这里使用简化判断：2月4日前属于上一年
    if (date.month < 2 || (date.month == 2 && date.day < 4)) {
      year -= 1;
    }
    
    // 以1984年甲子为基准计算
    int baseYear = 1984;
    int yearOffset = year - baseYear;
    int jiazaIndex = yearOffset % 60;
    if (jiazaIndex < 0) jiazaIndex += 60;
    
    return _sixtyJiazi[jiazaIndex];
  }

  /// 2. 排月柱 - 以节气为分界，使用五虎遁口诀
  static String _calculateMonthPillar(DateTime date, String yearGan) {
    // 获取月支（以节气为分界）
    String monthZhi = _getSolarMonthZhi(date);
    
    // 使用五虎遁口诀计算月干
    String monthGan = _calculateMonthGanByWuHuDun(yearGan, monthZhi);
    
    return monthGan + monthZhi;
  }

  /// 3. 排日柱 - 使用万年历基准日期计算
  static String _calculateDayPillar(DateTime date) {
    // 使用已知准确的基准日期：1990年5月15日庚辰日
    DateTime baseDate = DateTime(1990, 5, 15);
    int baseDayIndex = 16; // 庚辰在六十甲子中的索引

    // 计算天数差
    int daysDiff = date.difference(baseDate).inDays;

    // 计算在六十甲子中的位置
    int jiazaIndex = (baseDayIndex + daysDiff) % 60;
    if (jiazaIndex < 0) jiazaIndex += 60;

    return _sixtyJiazi[jiazaIndex];
  }

  /// 4. 排时柱 - 使用五鼠遁口诀
  static String _calculateHourPillar(DateTime time, String dayGan) {
    // 获取时支
    String hourZhi = _hourToZhi[time.hour] ?? '子';
    
    // 使用五鼠遁口诀计算时干
    String hourGan = _calculateHourGanByWuShuDun(dayGan, hourZhi);
    
    return hourGan + hourZhi;
  }

  /// 获取节气月份对应的地支
  static String _getSolarMonthZhi(DateTime date) {
    // 更精确的节气判断
    int month = date.month;
    int day = date.day;

    // 根据节气表进行判断（简化版）
    if (month == 1) {
      return day < 6 ? '丑' : '寅'; // 小寒/立春
    } else if (month == 2) {
      return day < 4 ? '寅' : '卯'; // 立春/惊蛰
    } else if (month == 3) {
      return day < 6 ? '卯' : '辰'; // 惊蛰/清明
    } else if (month == 4) {
      return day < 5 ? '辰' : '巳'; // 清明/立夏
    } else if (month == 5) {
      return day < 21 ? '巳' : '午'; // 立夏/芒种
    } else if (month == 6) {
      return day < 6 ? '午' : '未'; // 芒种/小暑
    } else if (month == 7) {
      return day < 7 ? '未' : '申'; // 小暑/立秋
    } else if (month == 8) {
      return day < 23 ? '申' : '酉'; // 立秋/白露
    } else if (month == 9) {
      return day < 8 ? '酉' : '戌'; // 白露/寒露
    } else if (month == 10) {
      return day < 8 ? '戌' : '亥'; // 寒露/立冬
    } else if (month == 11) {
      return day < 7 ? '亥' : '子'; // 立冬/大雪
    } else { // month == 12
      return day < 7 ? '子' : '丑'; // 大雪/小寒
    }
  }

  /// 五虎遁口诀计算月干
  static String _calculateMonthGanByWuHuDun(String yearGan, String monthZhi) {
    // 五虎遁口诀表
    const Map<String, List<String>> wuHuDun = {
      '甲': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'], // 甲己年
      '己': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
      '乙': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'], // 乙庚年
      '庚': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
      '丙': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'], // 丙辛年
      '辛': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
      '丁': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'], // 丁壬年
      '壬': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
      '戊': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'], // 戊癸年
      '癸': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
    };
    
    // 地支顺序对应月份
    const List<String> zhiOrder = ['寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥', '子', '丑'];
    
    int zhiIndex = zhiOrder.indexOf(monthZhi);
    if (zhiIndex == -1) zhiIndex = 0;
    
    return wuHuDun[yearGan]?[zhiIndex] ?? '甲';
  }

  /// 五鼠遁口诀计算时干
  static String _calculateHourGanByWuShuDun(String dayGan, String hourZhi) {
    // 五鼠遁口诀表
    const Map<String, List<String>> wuShuDun = {
      '甲': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'], // 甲己日
      '己': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
      '乙': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'], // 乙庚日
      '庚': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
      '丙': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'], // 丙辛日
      '辛': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
      '丁': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'], // 丁壬日
      '壬': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
      '戊': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'], // 戊癸日
      '癸': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
    };
    
    int zhiIndex = _diZhi.indexOf(hourZhi);
    if (zhiIndex == -1) zhiIndex = 0;
    
    return wuShuDun[dayGan]?[zhiIndex] ?? '甲';
  }

  /// 计算十神关系
  static String _calculateShiShen(String dayMaster, String otherGan) {
    if (dayMaster == otherGan) return '比肩';
    
    // 十神关系表（标准版本）
    const Map<String, Map<String, String>> shiShenTable = {
      '甲': {'乙': '劫财', '丙': '食神', '丁': '伤官', '戊': '偏财', '己': '正财', '庚': '七杀', '辛': '正官', '壬': '偏印', '癸': '正印'},
      '乙': {'甲': '劫财', '丙': '伤官', '丁': '食神', '戊': '正财', '己': '偏财', '庚': '正官', '辛': '七杀', '壬': '正印', '癸': '偏印'},
      '丙': {'甲': '偏印', '乙': '正印', '丁': '劫财', '戊': '食神', '己': '伤官', '庚': '偏财', '辛': '正财', '壬': '七杀', '癸': '正官'},
      '丁': {'甲': '正印', '乙': '偏印', '丙': '劫财', '戊': '伤官', '己': '食神', '庚': '正财', '辛': '偏财', '壬': '正官', '癸': '七杀'},
      '戊': {'甲': '七杀', '乙': '正官', '丙': '偏印', '丁': '正印', '己': '劫财', '庚': '食神', '辛': '伤官', '壬': '偏财', '癸': '正财'},
      '己': {'甲': '正官', '乙': '七杀', '丙': '正印', '丁': '偏印', '戊': '劫财', '庚': '伤官', '辛': '食神', '壬': '正财', '癸': '偏财'},
      '庚': {'甲': '偏财', '乙': '正财', '丙': '七杀', '丁': '正官', '戊': '偏印', '己': '正印', '辛': '劫财', '壬': '食神', '癸': '伤官'},
      '辛': {'甲': '正财', '乙': '偏财', '丙': '正官', '丁': '七杀', '戊': '伤官', '己': '食神', '庚': '劫财', '壬': '伤官', '癸': '食神'},
      '壬': {'甲': '食神', '乙': '伤官', '丙': '偏财', '丁': '正财', '戊': '七杀', '己': '正官', '庚': '偏印', '辛': '正印', '癸': '劫财'},
      '癸': {'甲': '伤官', '乙': '食神', '丙': '正财', '丁': '偏财', '戊': '正官', '己': '七杀', '庚': '正印', '辛': '偏印', '壬': '劫财'},
    };
    
    return shiShenTable[dayMaster]?[otherGan] ?? '比肩';
  }

  /// 计算藏干信息
  static CangGanInfo _calculateCangGanInfo(String dayMaster, String yearGanZhi, String monthGanZhi, String dayGanZhi, String hourGanZhi) {
    // 年柱藏干
    String yearGanShishen = _calculateShiShen(dayMaster, yearGanZhi[0]);
    List<String> yearZhiCangGan = _diZhiCangGan[yearGanZhi[1]] ?? ['甲'];
    List<String> yearZhiShishen = yearZhiCangGan.map((gan) => _calculateShiShen(dayMaster, gan)).toList();

    // 月柱藏干
    String monthGanShishen = _calculateShiShen(dayMaster, monthGanZhi[0]);
    List<String> monthZhiCangGan = _diZhiCangGan[monthGanZhi[1]] ?? ['甲'];
    List<String> monthZhiShishen = monthZhiCangGan.map((gan) => _calculateShiShen(dayMaster, gan)).toList();

    // 日支藏干
    List<String> dayZhiCangGan = _diZhiCangGan[dayGanZhi[1]] ?? ['甲'];
    List<String> dayZhiShishen = dayZhiCangGan.map((gan) => _calculateShiShen(dayMaster, gan)).toList();

    // 时柱藏干
    String hourGanShishen = _calculateShiShen(dayMaster, hourGanZhi[0]);
    List<String> hourZhiCangGan = _diZhiCangGan[hourGanZhi[1]] ?? ['甲'];
    List<String> hourZhiShishen = hourZhiCangGan.map((gan) => _calculateShiShen(dayMaster, gan)).toList();

    return CangGanInfo(
      yearGanShishen: yearGanShishen,
      yearZhiShishen: yearZhiShishen,
      monthGanShishen: monthGanShishen,
      monthZhiShishen: monthZhiShishen,
      dayZhiShishen: dayZhiShishen,
      hourGanShishen: hourGanShishen,
      hourZhiShishen: hourZhiShishen,
    );
  }

  /// 计算大运
  static List<DayunData> _calculateDayun(String monthGanZhi, int birthYear, int startAge, String dayMaster) {
    List<DayunData> dayunList = [];
    
    // 获取月柱在六十甲子中的索引
    int monthIndex = _sixtyJiazi.indexOf(monthGanZhi);
    if (monthIndex == -1) monthIndex = 0;
    
    for (int i = 0; i < 8; i++) {
      int stepStartAge = startAge + i * 10;
      int stepEndAge = stepStartAge + 9;
      int startYear = birthYear + stepStartAge;
      int endYear = startYear + 9;
      
      // 大运顺排
      int dayunIndex = (monthIndex + i + 1) % 60;
      String dayunGanZhi = _sixtyJiazi[dayunIndex];
      
      String dayunWuXing = _tianGanWuXing[dayunGanZhi[0]] ?? '土';
      String dayunShiShen = _calculateShiShen(dayMaster, dayunGanZhi[0]);
      
      dayunList.add(DayunData(
        age: '$stepStartAge-${stepEndAge}岁',
        year: '$startYear-$endYear',
        ganzhi: dayunGanZhi,
        wuxing: dayunWuXing,
        shishen: dayunShiShen,
      ));
    }
    
    return dayunList;
  }

  /// 计算流年
  static List<Map<String, String>> calculateLiuNian(int startYear, int yearCount, String dayMaster) {
    List<Map<String, String>> liuNianList = [];

    for (int i = 0; i < yearCount; i++) {
      int year = startYear + i;

      // 计算流年干支
      String yearGanZhi = _calculateYearPillar(DateTime(year, 6, 1)); // 使用年中日期避免立春问题

      String yearWuXing = _tianGanWuXing[yearGanZhi[0]] ?? '土';
      String yearShiShen = _calculateShiShen(dayMaster, yearGanZhi[0]);

      liuNianList.add({
        'year': year.toString(),
        'ganzhi': yearGanZhi,
        'wuxing': yearWuXing,
        'shishen': yearShiShen,
      });
    }

    return liuNianList;
  }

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
    return stems.map((stem) => _calculateShiShen(dayMaster, stem)).toList();
  }
}

/// 藏干信息
class CangGanInfo {
  final String yearGanShishen;
  final List<String> yearZhiShishen;
  final String monthGanShishen;
  final List<String> monthZhiShishen;
  final List<String> dayZhiShishen;
  final String hourGanShishen;
  final List<String> hourZhiShishen;

  const CangGanInfo({
    required this.yearGanShishen,
    required this.yearZhiShishen,
    required this.monthGanShishen,
    required this.monthZhiShishen,
    required this.dayZhiShishen,
    required this.hourGanShishen,
    required this.hourZhiShishen,
  });
}

/// 八字计算结果
class BaziResult {
  final List<BaziData> baziData;
  final List<DayunData> dayunData;
  final String dayMaster;
  final CangGanInfo cangGanInfo;

  const BaziResult({
    required this.baziData,
    required this.dayunData,
    required this.dayMaster,
    required this.cangGanInfo,
  });
}
