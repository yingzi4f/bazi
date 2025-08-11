/// 测试八字计算器
void main() {
  print('=== 测试八字计算器 ===');
  
  // 测试案例：1990年5月15日10时
  testBaziCalculation();
  
  print('\n=== 测试完成 ===');
}

/// 测试八字计算
void testBaziCalculation() {
  print('\n--- 测试八字计算：1990年5月15日10时 ---');
  
  // 手动计算预期结果
  final expectedYear = calculateYearPillar(1990, 5, 15);
  final expectedMonth = calculateMonthPillar(1990, 5, 15, expectedYear[0]);
  final expectedDay = calculateDayPillar(1990, 5, 15);
  final expectedHour = calculateHourPillar(10, expectedDay[0]);
  
  print('预期八字：$expectedYear $expectedMonth $expectedDay $expectedHour');
  
  // 测试藏干计算
  final dayMaster = expectedDay[0];
  print('日主：$dayMaster');
  
  print('\n藏干分析：');
  
  // 年支藏干
  final yearZhi = expectedYear[1];
  final yearHiddenStems = getHiddenStems(yearZhi);
  print('年支$yearZhi藏干：${yearHiddenStems.join('、')}');
  for (final stem in yearHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 月支藏干
  final monthZhi = expectedMonth[1];
  final monthHiddenStems = getHiddenStems(monthZhi);
  print('月支$monthZhi藏干：${monthHiddenStems.join('、')}');
  for (final stem in monthHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 日支藏干
  final dayZhi = expectedDay[1];
  final dayHiddenStems = getHiddenStems(dayZhi);
  print('日支$dayZhi藏干：${dayHiddenStems.join('、')}');
  for (final stem in dayHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 时支藏干
  final hourZhi = expectedHour[1];
  final hourHiddenStems = getHiddenStems(hourZhi);
  print('时支$hourZhi藏干：${hourHiddenStems.join('、')}');
  for (final stem in hourHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
}

/// 计算年柱
String calculateYearPillar(int year, int month, int day) {
  // 以立春为分界，立春前算上一年
  int actualYear = year;
  if (month == 1 || (month == 2 && day < 4)) {
    actualYear -= 1;
  }
  
  const tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  
  int ganIndex = (actualYear - 4) % 10;
  int zhiIndex = (actualYear - 4) % 12;
  
  return tianGan[ganIndex] + diZhi[zhiIndex];
}

/// 计算月柱
String calculateMonthPillar(int year, int month, int day, String yearGan) {
  // 获取月支
  final monthZhi = getMonthZhi(month, day);
  
  // 五虎遁推月干
  final monthGan = getMonthGan(yearGan, monthZhi);
  
  return monthGan + monthZhi;
}

/// 计算日柱
String calculateDayPillar(int year, int month, int day) {
  const sixtyJiazi = [
    '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
    '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
    '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
    '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
    '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
    '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥'
  ];
  
  // 使用已知准确的基准日期：1990年5月15日庚辰日
  final baseDate = DateTime(1990, 5, 15);
  const baseDayIndex = 16; // 庚辰在六十甲子中的索引
  
  // 计算天数差
  final targetDate = DateTime(year, month, day);
  final daysDiff = targetDate.difference(baseDate).inDays;
  
  // 计算在六十甲子中的位置
  int jiazaIndex = (baseDayIndex + daysDiff) % 60;
  if (jiazaIndex < 0) jiazaIndex += 60;
  
  return sixtyJiazi[jiazaIndex];
}

/// 计算时柱
String calculateHourPillar(int hour, String dayGan) {
  // 获取时支
  final hourZhi = getHourZhi(hour);
  
  // 五鼠遁推时干
  final hourGan = getHourGan(dayGan, hourZhi);
  
  return hourGan + hourZhi;
}

/// 获取月支
String getMonthZhi(int month, int day) {
  if (month == 1) {
    return day < 20 ? '丑' : '寅';
  } else if (month == 2) {
    return day < 19 ? '寅' : '卯';
  } else if (month == 3) {
    return day < 21 ? '卯' : '辰';
  } else if (month == 4) {
    return day < 20 ? '辰' : '巳';
  } else if (month == 5) {
    return day < 21 ? '巳' : '午';
  } else if (month == 6) {
    return day < 22 ? '午' : '未';
  } else if (month == 7) {
    return day < 23 ? '未' : '申';
  } else if (month == 8) {
    return day < 23 ? '申' : '酉';
  } else if (month == 9) {
    return day < 23 ? '酉' : '戌';
  } else if (month == 10) {
    return day < 24 ? '戌' : '亥';
  } else if (month == 11) {
    return day < 22 ? '亥' : '子';
  } else {
    return day < 22 ? '子' : '丑';
  }
}

/// 获取时支
String getHourZhi(int hour) {
  if (hour == 23 || hour == 0) return '子';
  if (hour == 1 || hour == 2) return '丑';
  if (hour == 3 || hour == 4) return '寅';
  if (hour == 5 || hour == 6) return '卯';
  if (hour == 7 || hour == 8) return '辰';
  if (hour == 9 || hour == 10) return '巳';
  if (hour == 11 || hour == 12) return '午';
  if (hour == 13 || hour == 14) return '未';
  if (hour == 15 || hour == 16) return '申';
  if (hour == 17 || hour == 18) return '酉';
  if (hour == 19 || hour == 20) return '戌';
  if (hour == 21 || hour == 22) return '亥';
  return '子';
}

/// 五虎遁推月干
String getMonthGan(String yearGan, String monthZhi) {
  const wuHuDun = {
    '甲': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
    '乙': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
    '丙': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
    '丁': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
    '戊': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
    '己': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
    '庚': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
    '辛': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
    '壬': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
    '癸': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
  };
  
  const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  final zhiIndex = diZhi.indexOf(monthZhi);
  return wuHuDun[yearGan]?[zhiIndex] ?? '甲';
}

/// 五鼠遁推时干
String getHourGan(String dayGan, String hourZhi) {
  const wuShuDun = {
    '甲': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
    '乙': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
    '丙': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
    '丁': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
    '戊': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
    '己': ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙'],
    '庚': ['丙', '丁', '戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁'],
    '辛': ['戊', '己', '庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'],
    '壬': ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛'],
    '癸': ['壬', '癸', '甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'],
  };
  
  const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  final zhiIndex = diZhi.indexOf(hourZhi);
  return wuShuDun[dayGan]?[zhiIndex] ?? '甲';
}

/// 获取地支藏干
List<String> getHiddenStems(String branch) {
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
  
  return hiddenStems[branch] ?? [];
}

/// 计算十神关系
String getTenGod(String targetStem, String dayStem) {
  const stems = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  final dayIndex = stems.indexOf(dayStem);
  final targetIndex = stems.indexOf(targetStem);
  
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
