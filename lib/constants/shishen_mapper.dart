/// 十神名称与简称的映射工具类
class ShishenMapper {
  // 十神全称到简称的映射
  static const Map<String, String> _fullToShort = {
    '食神': '食',
    '伤官': '伤',
    '正财': '财',
    '偏财': '才',
    '比肩': '比',
    '劫财': '劫',
    '正印': '印',
    '偏印': '枭',
    '正官': '官',
    '七杀': '杀',
    // 添加一些可能的别名
    '七煞': '杀',
    '枭神': '枭',
    '元男': '元男', // 日主特殊显示，保持不变
    '元女': '元女', // 日主特殊显示，保持不变
  };

  // 简称到全称的映射（用于反向查找）
  static const Map<String, String> _shortToFull = {
    '食': '食神',
    '伤': '伤官',
    '财': '正财',
    '才': '偏财',
    '比': '比肩',
    '劫': '劫财',
    '印': '正印',
    '枭': '偏印',
    '官': '正官',
    '杀': '七杀',
    '元男': '元男',
    '元女': '元女',
  };

  /// 将十神全称转换为简称（用于显示）
  /// [fullName] 十神全称
  /// 返回对应的简称，如果未找到映射则返回原始名称
  static String getShortName(String fullName) {
    return _fullToShort[fullName] ?? fullName;
  }

  /// 将十神简称转换为全称（用于API调用等）
  /// [shortName] 十神简称
  /// 返回对应的全称，如果未找到映射则返回原始名称
  static String getFullName(String shortName) {
    return _shortToFull[shortName] ?? shortName;
  }

  /// 批量转换十神名称列表为简称（用于显示）
  /// [fullNames] 十神全称列表
  /// 返回对应的简称列表
  static List<String> getShortNames(List<String> fullNames) {
    return fullNames.map((name) => getShortName(name)).toList();
  }

  /// 批量转换十神简称列表为全称（用于API调用等）
  /// [shortNames] 十神简称列表
  /// 返回对应的全称列表
  static List<String> getFullNames(List<String> shortNames) {
    return shortNames.map((name) => getFullName(name)).toList();
  }

  /// 检查是否为有效的十神全称
  /// [name] 待检查的名称
  /// 返回是否为已知的十神全称
  static bool isValidFullName(String name) {
    return _fullToShort.containsKey(name);
  }

  /// 检查是否为有效的十神简称
  /// [name] 待检查的名称
  /// 返回是否为已知的十神简称
  static bool isValidShortName(String name) {
    return _shortToFull.containsKey(name);
  }

  /// 获取所有支持的十神全称列表
  static List<String> get allFullNames => _fullToShort.keys.toList();

  /// 获取所有支持的十神简称列表
  static List<String> get allShortNames => _shortToFull.keys.toList();
}
