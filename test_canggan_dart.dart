import 'lib/services/dart_bazi_calculator.dart';

/// 测试Dart八字计算器的藏干计算
void main() async {
  print('=== 测试Dart八字计算器藏干计算 ===');
  
  // 初始化计算器
  await DartBaziCalculator.initialize();
  
  // 测试案例1：1990年5月15日10时
  await testCase1();
  
  // 测试案例2：2001年8月8日12时
  await testCase2();
  
  print('\n=== 测试完成 ===');
}

/// 测试案例1：1990年5月15日10时
Future<void> testCase1() async {
  print('\n--- 测试案例1：1990年5月15日10时 ---');
  
  final birthDate = DateTime(1990, 5, 15);
  final birthTime = DateTime(1990, 5, 15, 10, 0);
  
  final result = await DartBaziCalculator.calculateBazi(birthDate, birthTime, 3);
  
  print('八字：${result.baziData.map((e) => e.value).join(' ')}');
  print('日主：${result.dayMaster}');
  
  print('\n四柱详情：');
  for (final bazi in result.baziData) {
    print('${bazi.label}：${bazi.value} (${bazi.wuxing}, ${bazi.shishen})');
  }
  
  print('\n藏干分析：');
  final cangGan = result.cangGanInfo;
  
  // 年支藏干
  final yearZhi = result.baziData[0].value[1];
  print('年支${yearZhi}藏干：${_getHiddenStems(yearZhi)}');
  print('  十神：${cangGan.yearZhiShishen}');
  
  // 月支藏干
  final monthZhi = result.baziData[1].value[1];
  print('月支${monthZhi}藏干：${_getHiddenStems(monthZhi)}');
  print('  十神：${cangGan.monthZhiShishen}');
  
  // 日支藏干
  final dayZhi = result.baziData[2].value[1];
  print('日支${dayZhi}藏干：${_getHiddenStems(dayZhi)}');
  print('  十神：${cangGan.dayZhiShishen}');
  
  // 时支藏干
  final hourZhi = result.baziData[3].value[1];
  print('时支${hourZhi}藏干：${_getHiddenStems(hourZhi)}');
  print('  十神：${cangGan.hourZhiShishen}');
}

/// 测试案例2：2001年8月8日12时
Future<void> testCase2() async {
  print('\n--- 测试案例2：2001年8月8日12时 ---');
  
  final birthDate = DateTime(2001, 8, 8);
  final birthTime = DateTime(2001, 8, 8, 12, 0);
  
  final result = await DartBaziCalculator.calculateBazi(birthDate, birthTime, 3);
  
  print('八字：${result.baziData.map((e) => e.value).join(' ')}');
  print('日主：${result.dayMaster}');
  
  print('\n四柱详情：');
  for (final bazi in result.baziData) {
    print('${bazi.label}：${bazi.value} (${bazi.wuxing}, ${bazi.shishen})');
  }
  
  print('\n藏干分析：');
  final cangGan = result.cangGanInfo;
  
  // 年支藏干
  final yearZhi = result.baziData[0].value[1];
  print('年支${yearZhi}藏干：${_getHiddenStems(yearZhi)}');
  print('  十神：${cangGan.yearZhiShishen}');
  
  // 月支藏干
  final monthZhi = result.baziData[1].value[1];
  print('月支${monthZhi}藏干：${_getHiddenStems(monthZhi)}');
  print('  十神：${cangGan.monthZhiShishen}');
  
  // 日支藏干
  final dayZhi = result.baziData[2].value[1];
  print('日支${dayZhi}藏干：${_getHiddenStems(dayZhi)}');
  print('  十神：${cangGan.dayZhiShishen}');
  
  // 时支藏干
  final hourZhi = result.baziData[3].value[1];
  print('时支${hourZhi}藏干：${_getHiddenStems(hourZhi)}');
  print('  十神：${cangGan.hourZhiShishen}');
}

/// 获取地支藏干
List<String> _getHiddenStems(String branch) {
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

/// 手动验证十神关系
String _getTenGod(String targetStem, String dayStem) {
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

/// 验证藏干十神计算
void verifyTenGod(String dayMaster, String branch) {
  final hiddenStems = _getHiddenStems(branch);
  print('\n验证${branch}支藏干十神（日主：${dayMaster}）：');
  
  for (final stem in hiddenStems) {
    final tenGod = _getTenGod(stem, dayMaster);
    print('  ${stem} -> ${tenGod}');
  }
}
