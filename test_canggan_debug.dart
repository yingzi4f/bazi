/// 调试藏干计算
void main() {
  print('=== 调试藏干计算 ===');
  
  // 测试案例：1990年5月15日10时
  // lunar.js结果：庚午 辛巳 庚辰 辛巳
  // 日主：庚
  
  const yearGanZhi = '庚午';
  const monthGanZhi = '辛巳';
  const dayGanZhi = '庚辰';
  const hourGanZhi = '辛巳';
  const dayMaster = '庚';
  
  print('八字：$yearGanZhi $monthGanZhi $dayGanZhi $hourGanZhi');
  print('日主：$dayMaster');
  
  // 地支藏干表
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
  
  print('\n=== 藏干分析 ===');
  
  // 年支午
  final yearZhi = yearGanZhi[1];
  final yearHiddenStems = hiddenStems[yearZhi] ?? [];
  print('年支$yearZhi藏干：${yearHiddenStems.join('、')}');
  for (final stem in yearHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 月支巳
  final monthZhi = monthGanZhi[1];
  final monthHiddenStems = hiddenStems[monthZhi] ?? [];
  print('月支$monthZhi藏干：${monthHiddenStems.join('、')}');
  for (final stem in monthHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 日支辰
  final dayZhi = dayGanZhi[1];
  final dayHiddenStems = hiddenStems[dayZhi] ?? [];
  print('日支$dayZhi藏干：${dayHiddenStems.join('、')}');
  for (final stem in dayHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  // 时支巳
  final hourZhi = hourGanZhi[1];
  final hourHiddenStems = hiddenStems[hourZhi] ?? [];
  print('时支$hourZhi藏干：${hourHiddenStems.join('、')}');
  for (final stem in hourHiddenStems) {
    final tenGod = getTenGod(stem, dayMaster);
    print('  $stem -> $tenGod');
  }
  
  print('\n=== 验证结果 ===');
  print('年支午藏丁己，庚见丁为正官，庚见己为正印');
  print('月支巳藏丙庚戊，庚见丙为七杀，庚见庚为比肩，庚见戊为偏印');
  print('日支辰藏戊乙癸，庚见戊为偏印，庚见乙为正财，庚见癸为伤官');
  print('时支巳藏丙庚戊，庚见丙为七杀，庚见庚为比肩，庚见戊为偏印');
  
  print('\n=== 测试完成 ===');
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
