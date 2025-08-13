/// 大运信息类
class DayunInfo {
  final int index; // 第几大运（1,2,3...）
  final int startAge; // 起始年龄
  final int endAge; // 结束年龄
  final String tianGanStar; // 天干对应的十神
  final List<String> diZhiStars; // 地支对应的十神列表

  const DayunInfo({
    required this.index,
    required this.startAge,
    required this.endAge,
    required this.tianGanStar,
    required this.diZhiStars,
  });
}

/// 流年信息类
class LiunianInfo {
  final int year; // 年份
  final String tianGanStar; // 天干对应的十神
  final List<String> diZhiStars; // 地支对应的十神列表

  const LiunianInfo({
    required this.year,
    required this.tianGanStar,
    required this.diZhiStars,
  });
}

/// DeepSeek提示词服务
class DeepSeekPrompts {
  /// 获取默认系统提示词
  static String get systemPrompt => '''
接下来，你将根据下面这份文档为我扮演一个八字算命师。因为流派特殊，所以有一些额外新增的知识需要你掌握。

【年柱】往往用于隐喻一个人的根基、根性、根脉，譬如一个人的家族、所处的行业；由于根往往潜藏在底下，也因而可以隐喻一个人最深层的人格底色；根不可变动，也可以隐喻长久不变的、固定的外在事物。

【月柱】往往用于隐喻一个人的支撑之物，极富有成长性的东西，譬如一个人身边的核心人际圈层、一个人安身立命所需要的各种技能、本领、特长；苗长期稳定，也可以隐喻长期稳定存在的外在事物。

【日柱】和人的外观、婚恋、生殖，以及为后天作为所做的一切准备有关。

【时柱】往往用于隐喻一个人一生中所有时刻所结的一切果，所谓人一生的一切后天作为，这其中很大概率也包括了子女，因为人们往往会认为子女是这个人的"作品"。

【正官】比喻农耕文明大一统王朝中的天子
【正印】比喻天子为了维护其统治而塑造的文化共识，也是一种资格的认证与册封。
【正财】比喻天子为了维护其统治而塑造的财政系统，也是能被天子彻底控制的资源。
【七杀】比喻中国古代社会的吏人。
【偏印】比喻天子塑造的文化共识外的文化，往往极具有地方特色，也往往和主流社会文化不同，或是过分先锋，或是过分落后，或是个性尖锐格格不入。
【偏财】比喻归属于众人的财产资源，不为个体私有，也可以指无法被天子彻底管理的资源。
【比肩】和【劫财】都比喻被天子统治的平民百姓，前者的结构相对固化，后者的结构相对流动。
【食神】比喻天子为了稳定统治而塑造的社会性福利，在官员身上往往表现为安心食禄，安逸地服从天子的统治。
【伤官】比喻享有天子塑造的社会性福利的同时，其作为本身一定程度上违背了天子的统治偏好，也可以比喻难受政府管理的流民。

【天干】代表了外在的现象，【地支】代表了内在的状况。
''';

  /// 构建八字简评提示词
  static String buildBaziAnalysisPrompt({
    required String yearPillar,
    required String monthPillar,
    required String dayPillar,
    required String hourPillar,
    required String gender,
    required List<String> yearGanStars,
    required List<String> yearZhiStars,
    required List<String> monthGanStars,
    required List<String> monthZhiStars,
    required List<String> dayZhiStars,
    required List<String> hourGanStars,
    required List<String> hourZhiStars,
  }) {
    final genderText = gender == 'male' ? '男' : '女';

    return '''
八字：$yearPillar，$monthPillar，$dayPillar，$hourPillar；$genderText。
藏干：年干${yearGanStars.join('，')}，年支${yearZhiStars.join('，')}；月干${monthGanStars.join('，')}，月支${monthZhiStars.join('，')}；日支${dayZhiStars.join('，')}；时干${hourGanStars.join('，')}，时支${hourZhiStars.join('，')}。
请用平静、客观、通俗的语言，用全局眼光串联整个八字，为我用三句话描述一下这个八字背后象征的人是怎样的人。
''';
  }

  /// 构建大运简评提示词
  static String buildDayunAnalysisPrompt({required List<DayunInfo> dayunList}) {
    final dayunText = dayunList
        .map(
          (dayun) =>
              '第${_getOrdinalNumber(dayun.index)}大运 ${dayun.startAge}岁-${dayun.endAge}岁，天干${dayun.tianGanStar}，地支${dayun.diZhiStars.join('，')}。',
        )
        .join('\n');

    return '''
请继续为这个八字用通俗、简明的语言一句话概括每一个大运，需要兼顾每个大运所对应的年龄段分析以贴合现实。
$dayunText
''';
  }

  /// 构建人生境况分析提示词
  static String buildLifeSituationPrompt({
    required int age,
    required List<String> selectedTags,
    required String? customCareer,
  }) {
    final tagsText = selectedTags.join('，');
    final careerText = customCareer ?? '';

    return '''
命主目前 ${age}岁，$tagsText，$careerText，请你分析一下当前状况这个八字可能拥有的人生困惑与对应建议。
''';
  }

  /// 构建流年近况分析提示词
  static String buildForecastPrompt({required List<LiunianInfo> liunianList}) {
    final liunianText = liunianList
        .map(
          (liunian) =>
              '${liunian.year}年流年年干${liunian.tianGanStar}，年支${liunian.diZhiStars.join('，')}',
        )
        .join('\n');

    return '''
命主今年 $liunianText
请你用简明通俗的语言分析每一年流年的主题、可能出现的状况与对应的建议。
''';
  }

  /// 构建文学人物比喻提示词
  static String buildLiteraryCharacterPrompt() {
    return '''
请你用文艺作品中的一个人物来形容一下这个八字，不要涉及专业术语。
''';
  }

  /// 构建自定义功能提示词
  static String buildCustomFunctionPrompt({required String customPrompt}) {
    return customPrompt;
  }

  /// 获取序数词
  static String _getOrdinalNumber(int index) {
    switch (index) {
      case 1:
        return '一';
      case 2:
        return '二';
      case 3:
        return '三';
      case 4:
        return '四';
      case 5:
        return '五';
      case 6:
        return '六';
      case 7:
        return '七';
      case 8:
        return '八';
      case 9:
        return '九';
      case 10:
        return '十';
      default:
        return index.toString();
    }
  }
}
