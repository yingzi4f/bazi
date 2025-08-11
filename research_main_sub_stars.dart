/// 研究主星和副星的计算规则
void main() {
  print('=== 主星和副星计算规则研究 ===');
  
  // 从图片中的案例分析：
  // 重新仔细观察图片中的八字
  // 看起来是：辛巳 丙申 癸卯 丁午
  // 但主星显示：偏印 正财 元男 正官
  // 让我尝试不同的八字组合
  
  // 主星（显示在十神位置）：
  // 年柱：偏印
  // 月柱：正财  
  // 日柱：元男（日主）
  // 时柱：正官
  
  // 副星（显示在藏干位置）：
  // 年柱：正财、正印、正官
  // 月柱：正印、劫财、正官
  // 日柱：食神
  // 时柱：偏财、七杀
  
  print('\n=== 主星计算规则分析 ===');
  print('主星应该是天干的十神关系');
  
  // 重新分析图片，可能日主不是癸
  // 如果主星是：偏印 正财 元男 正官
  // 让我尝试不同的日主

  print('尝试不同日主：');

  // 尝试甲木日主
  const dayMaster1 = '甲';
  print('\n甲木日主分析：');
  print('甲木见壬水 -> ${getTenGod('壬', dayMaster1)}'); // 偏印
  print('甲木见丁火 -> ${getTenGod('丁', dayMaster1)}'); // 正财
  print('甲木见己土 -> ${getTenGod('己', dayMaster1)}'); // 正官

  // 尝试乙木日主
  const dayMaster2 = '乙';
  print('\n乙木日主分析：');
  print('乙木见癸水 -> ${getTenGod('癸', dayMaster2)}'); // 偏印
  print('乙木见丙火 -> ${getTenGod('丙', dayMaster2)}'); // 正财
  print('乙木见戊土 -> ${getTenGod('戊', dayMaster2)}'); // 正官

  // 看起来应该是乙木日主
  const dayMaster = '乙';

  // 如果是乙木日主，主星为：偏印 正财 元男 正官
  // 则天干应该是：癸 丙 乙 戊
  const baziGans = ['癸', '丙', '乙', '戊'];
  const baziZhis = ['巳', '申', '卯', '午'];

  print('日主：$dayMaster');
  print('天干：${baziGans.join(' ')}');
  print('地支：${baziZhis.join(' ')}');
  
  // 计算天干十神
  for (int i = 0; i < baziGans.length; i++) {
    final gan = baziGans[i];
    final tenGod = getTenGod(gan, dayMaster);
    final label = ['年', '月', '日', '时'][i];
    print('$label柱天干$gan -> $tenGod');
  }
  
  print('\n=== 副星计算规则分析 ===');
  print('副星应该是地支藏干的十神关系');
  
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
  
  for (int i = 0; i < baziZhis.length; i++) {
    final zhi = baziZhis[i];
    final stems = hiddenStems[zhi] ?? [];
    final label = ['年', '月', '日', '时'][i];
    print('$label支$zhi藏干：${stems.join('、')}');
    for (final stem in stems) {
      final tenGod = getTenGod(stem, dayMaster);
      print('  $stem -> $tenGod');
    }
  }
  
  print('\n=== 验证结果 ===');
  print('主星（天干十神）：');
  print('年柱辛 -> ${getTenGod('辛', dayMaster)}'); // 应该是偏印
  print('月柱丙 -> ${getTenGod('丙', dayMaster)}'); // 应该是正财
  print('日柱癸 -> 元男（日主）');
  print('时柱丁 -> ${getTenGod('丁', dayMaster)}'); // 应该是正官
  
  print('\n副星（地支藏干十神）：');
  print('年支巳藏丙庚戊 -> ${hiddenStems['巳']?.map((s) => getTenGod(s, dayMaster)).join('、')}');
  print('月支申藏庚壬戊 -> ${hiddenStems['申']?.map((s) => getTenGod(s, dayMaster)).join('、')}');
  print('日支卯藏乙 -> ${hiddenStems['卯']?.map((s) => getTenGod(s, dayMaster)).join('、')}');
  print('时支午藏丁己 -> ${hiddenStems['午']?.map((s) => getTenGod(s, dayMaster)).join('、')}');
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
