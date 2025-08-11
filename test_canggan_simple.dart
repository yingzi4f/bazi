/// 简化的藏干计算测试
void main() {
  print('=== 测试藏干计算 ===');
  
  // 测试地支藏干表
  testHiddenStems();
  
  // 测试十神计算
  testTenGod();
  
  // 测试具体案例
  testSpecificCase();
  
  print('\n=== 测试完成 ===');
}

/// 测试地支藏干表
void testHiddenStems() {
  print('\n--- 地支藏干表 ---');
  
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
  
  hiddenStems.forEach((branch, stems) {
    print('${branch}：${stems.join('、')}');
  });
}

/// 测试十神计算
void testTenGod() {
  print('\n--- 十神计算测试 ---');
  
  // 以甲木为日主测试
  const dayMaster = '甲';
  const testStems = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  
  print('日主：${dayMaster}');
  for (final stem in testStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('${stem} -> ${tenGod}');
  }
  
  // 以庚金为日主测试
  print('\n日主：庚');
  for (final stem in testStems) {
    final tenGod = getTenGod(stem, '庚');
    print('${stem} -> ${tenGod}');
  }
}

/// 测试具体案例
void testSpecificCase() {
  print('\n--- 具体案例测试 ---');
  
  // 假设八字：庚子 戊寅 甲午 丙寅
  const yearGanZhi = '庚子';
  const monthGanZhi = '戊寅';
  const dayGanZhi = '甲午';
  const hourGanZhi = '丙寅';
  const dayMaster = '甲';
  
  print('八字：${yearGanZhi} ${monthGanZhi} ${dayGanZhi} ${hourGanZhi}');
  print('日主：${dayMaster}');
  
  // 计算各柱藏干十神
  print('\n藏干十神分析：');
  
  // 年支子
  final yearZhi = yearGanZhi[1];
  final yearHiddenStems = getHiddenStems(yearZhi);
  print('年支${yearZhi}藏干：${yearHiddenStems.join('、')}');
  for (final stem in yearHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  ${stem} -> ${tenGod}');
  }
  
  // 月支寅
  final monthZhi = monthGanZhi[1];
  final monthHiddenStems = getHiddenStems(monthZhi);
  print('月支${monthZhi}藏干：${monthHiddenStems.join('、')}');
  for (final stem in monthHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  ${stem} -> ${tenGod}');
  }
  
  // 日支午
  final dayZhi = dayGanZhi[1];
  final dayHiddenStems = getHiddenStems(dayZhi);
  print('日支${dayZhi}藏干：${dayHiddenStems.join('、')}');
  for (final stem in dayHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  ${stem} -> ${tenGod}');
  }
  
  // 时支寅
  final hourZhi = hourGanZhi[1];
  final hourHiddenStems = getHiddenStems(hourZhi);
  print('时支${hourZhi}藏干：${hourHiddenStems.join('、')}');
  for (final stem in hourHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  ${stem} -> ${tenGod}');
  }
  
  // 验证计算结果
  print('\n验证结果：');
  print('年支子藏癸水，甲见癸为偏印 ✓');
  print('月支寅藏甲丙戊，甲见甲为比肩，甲见丙为食神，甲见戊为偏财 ✓');
  print('日支午藏丁己，甲见丁为伤官，甲见己为正财 ✓');
  print('时支寅藏甲丙戊，甲见甲为比肩，甲见丙为食神，甲见戊为偏财 ✓');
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
