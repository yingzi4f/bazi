import 'package:json_annotation/json_annotation.dart';
import '../constants/shishen_mapper.dart';

part 'bazi_info.g.dart';

@JsonSerializable()
class BaziInfo {
  final String birthDate;
  final String birthTime;
  final String gender;
  final String? name;
  final int timestamp;
  final List<String>? tags; // 八字案例标签

  const BaziInfo({
    required this.birthDate,
    required this.birthTime,
    required this.gender,
    this.name,
    required this.timestamp,
    this.tags,
  });

  factory BaziInfo.fromJson(Map<String, dynamic> json) =>
      _$BaziInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BaziInfoToJson(this);

  BaziInfo copyWith({
    String? birthDate,
    String? birthTime,
    String? gender,
    String? name,
    int? timestamp,
    List<String>? tags,
  }) {
    return BaziInfo(
      birthDate: birthDate ?? this.birthDate,
      birthTime: birthTime ?? this.birthTime,
      gender: gender ?? this.gender,
      name: name ?? this.name,
      timestamp: timestamp ?? this.timestamp,
      tags: tags ?? this.tags,
    );
  }
}

/// 单个八字柱的数据
@JsonSerializable()
class BaziPillar {
  final String tianGan; // 天干
  final String diZhi; // 地支
  final String mainStar; // 主星（十神）
  final List<String> hiddenStems; // 藏干
  final List<String> hiddenStars; // 藏干十神

  const BaziPillar({
    required this.tianGan,
    required this.diZhi,
    required this.mainStar,
    required this.hiddenStems,
    required this.hiddenStars,
  });

  factory BaziPillar.fromJson(Map<String, dynamic> json) =>
      _$BaziPillarFromJson(json);
  Map<String, dynamic> toJson() => _$BaziPillarToJson(this);

  String get pillar => '$tianGan$diZhi';

  /// 获取十神主星的简称（用于显示）
  String get displayMainStar => ShishenMapper.getShortName(mainStar);

  /// 获取藏干十神的简称列表（用于显示）
  List<String> get displayHiddenStars =>
      ShishenMapper.getShortNames(hiddenStars);
}

/// 完整的八字数据
@JsonSerializable()
class BaziData {
  final BaziPillar yearPillar; // 年柱
  final BaziPillar monthPillar; // 月柱
  final BaziPillar dayPillar; // 日柱
  final BaziPillar hourPillar; // 时柱
  final String dayMaster; // 日主
  final String lunarDate; // 阴历日期

  const BaziData({
    required this.yearPillar,
    required this.monthPillar,
    required this.dayPillar,
    required this.hourPillar,
    required this.dayMaster,
    required this.lunarDate,
  });

  factory BaziData.fromJson(Map<String, dynamic> json) =>
      _$BaziDataFromJson(json);
  Map<String, dynamic> toJson() => _$BaziDataToJson(this);

  List<BaziPillar> get pillars => [
    yearPillar,
    monthPillar,
    dayPillar,
    hourPillar,
  ];
}

/// 大运数据
@JsonSerializable()
class DayunData {
  final String pillar; // 干支
  final int startAge; // 起始年龄
  final int endAge; // 结束年龄
  final String tianGan; // 天干
  final String diZhi; // 地支

  const DayunData({
    required this.pillar,
    required this.startAge,
    required this.endAge,
    required this.tianGan,
    required this.diZhi,
  });

  factory DayunData.fromJson(Map<String, dynamic> json) =>
      _$DayunDataFromJson(json);
  Map<String, dynamic> toJson() => _$DayunDataToJson(this);

  String get ageRange => '$startAge-$endAge岁';
}

/// 流年数据
@JsonSerializable()
class LiuNianData {
  final int year;
  final String ganzhi;
  final String wuxing;
  final String shishen;

  const LiuNianData({
    required this.year,
    required this.ganzhi,
    required this.wuxing,
    required this.shishen,
  });

  factory LiuNianData.fromJson(Map<String, dynamic> json) =>
      _$LiuNianDataFromJson(json);
  Map<String, dynamic> toJson() => _$LiuNianDataToJson(this);
}

/// 分析历史记录
@JsonSerializable()
class AnalysisHistory {
  final int id;
  final String type;
  final String result;
  final List<String>? selectedLabels;
  final String? customCareer;
  final String? functionName;
  final String createTime;
  final BaziInfo? baziInfo; // 保存的八字信息
  final String? userNote; // 用户备注
  final String? title; // 分析记录标题
  final String? tag; // 分析记录标签（自动生成）

  const AnalysisHistory({
    required this.id,
    required this.type,
    required this.result,
    this.selectedLabels,
    this.customCareer,
    this.functionName,
    required this.createTime,
    this.baziInfo,
    this.userNote,
    this.title,
    this.tag,
  });

  factory AnalysisHistory.fromJson(Map<String, dynamic> json) =>
      _$AnalysisHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$AnalysisHistoryToJson(this);

  /// 获取显示用的标题
  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) {
      return title!;
    }
    if (userNote != null &&
        userNote!.trim().isNotEmpty &&
        functionName != null) {
      return '${userNote!}---$functionName';
    }
    return functionName ?? '分析记录';
  }

  /// 获取格式化的创建时间
  String get formattedCreateTime {
    try {
      final dateTime = DateTime.parse(createTime);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return createTime;
    }
  }

  /// 创建副本
  AnalysisHistory copyWith({
    int? id,
    String? type,
    String? result,
    List<String>? selectedLabels,
    String? customCareer,
    String? functionName,
    String? createTime,
    BaziInfo? baziInfo,
    String? userNote,
    String? title,
    String? tag,
  }) {
    return AnalysisHistory(
      id: id ?? this.id,
      type: type ?? this.type,
      result: result ?? this.result,
      selectedLabels: selectedLabels ?? this.selectedLabels,
      customCareer: customCareer ?? this.customCareer,
      functionName: functionName ?? this.functionName,
      createTime: createTime ?? this.createTime,
      baziInfo: baziInfo ?? this.baziInfo,
      userNote: userNote ?? this.userNote,
      title: title ?? this.title,
      tag: tag ?? this.tag,
    );
  }
}

/// 保存的八字案例数据
@JsonSerializable()
class SavedBaziCase {
  final int id;
  final BaziInfo baziInfo;
  final BaziResult? baziResult;
  final String? userNote;
  final Map<String, String>? aiAnalysisResults; // 存储各种AI分析结果
  final String createTime;
  final String? updateTime;

  const SavedBaziCase({
    required this.id,
    required this.baziInfo,
    this.baziResult,
    this.userNote,
    this.aiAnalysisResults,
    required this.createTime,
    this.updateTime,
  });

  factory SavedBaziCase.fromJson(Map<String, dynamic> json) =>
      _$SavedBaziCaseFromJson(json);
  Map<String, dynamic> toJson() => _$SavedBaziCaseToJson(this);

  /// 获取显示用的简短标题
  String get displayTitle {
    if (userNote != null && userNote!.trim().isNotEmpty) {
      return userNote!.length > 20
          ? '${userNote!.substring(0, 20)}...'
          : userNote!;
    }
    final name = baziInfo.name ?? '未命名';
    return '$name的八字';
  }

  /// 获取格式化的创建时间
  String get formattedCreateTime {
    try {
      final dateTime = DateTime.parse(createTime);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return createTime;
    }
  }
}

/// 完整的八字分析结果
@JsonSerializable()
class BaziResult {
  final BaziData baziData;
  final List<DayunData> dayunData;
  final String dayMaster;

  const BaziResult({
    required this.baziData,
    required this.dayunData,
    required this.dayMaster,
  });

  factory BaziResult.fromJson(Map<String, dynamic> json) =>
      _$BaziResultFromJson(json);
  Map<String, dynamic> toJson() => _$BaziResultToJson(this);
}

/// 流年详细数据模型
@JsonSerializable()
class LiunianDetailData {
  final int year; // 年份
  final int age; // 年龄
  final String ganzhi; // 干支
  final String tianGanShishen; // 天干十神
  final String tianGanShishenShort; // 天干十神简称
  final List<String> diZhiShishens; // 地支十神列表

  const LiunianDetailData({
    required this.year,
    required this.age,
    required this.ganzhi,
    required this.tianGanShishen,
    required this.tianGanShishenShort,
    required this.diZhiShishens,
  });

  factory LiunianDetailData.fromJson(Map<String, dynamic> json) =>
      _$LiunianDetailDataFromJson(json);
  Map<String, dynamic> toJson() => _$LiunianDetailDataToJson(this);
}

/// 自定义插件模型
@JsonSerializable()
class CustomPlugin {
  final int id;
  final String name;
  final String description;
  final String prompt;
  final String createTime;
  final String? updateTime;

  const CustomPlugin({
    required this.id,
    required this.name,
    required this.description,
    required this.prompt,
    required this.createTime,
    this.updateTime,
  });

  factory CustomPlugin.fromJson(Map<String, dynamic> json) =>
      _$CustomPluginFromJson(json);
  Map<String, dynamic> toJson() => _$CustomPluginToJson(this);

  /// 获取格式化的创建时间
  String get formattedCreateTime {
    try {
      final date = DateTime.parse(createTime);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return createTime;
    }
  }

  /// 获取格式化的更新时间
  String? get formattedUpdateTime {
    if (updateTime == null) return null;
    try {
      final date = DateTime.parse(updateTime!);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return updateTime;
    }
  }

  /// 复制并更新插件
  CustomPlugin copyWith({
    int? id,
    String? name,
    String? description,
    String? prompt,
    String? createTime,
    String? updateTime,
  }) {
    return CustomPlugin(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      prompt: prompt ?? this.prompt,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

/// 标签管理数据模型
@JsonSerializable()
class TagManager {
  final List<String> baziTags; // 八字案例标签列表
  final List<String> analysisTags; // 分析记录标签列表

  const TagManager({
    required this.baziTags,
    required this.analysisTags,
  });

  factory TagManager.fromJson(Map<String, dynamic> json) =>
      _$TagManagerFromJson(json);
  Map<String, dynamic> toJson() => _$TagManagerToJson(this);

  /// 默认标签管理器
  static const TagManager defaultTags = TagManager(
    baziTags: ['家人', '朋友', '工作', '客户', '学习案例', '其他'],
    analysisTags: ['人生境况分析', '未来五年预测', '文学人物比喻', '其他'],
  );

  /// 添加八字标签
  TagManager addBaziTag(String tag) {
    if (baziTags.contains(tag)) return this;
    return TagManager(
      baziTags: [...baziTags, tag],
      analysisTags: analysisTags,
    );
  }

  /// 删除八字标签
  TagManager removeBaziTag(String tag) {
    return TagManager(
      baziTags: baziTags.where((t) => t != tag).toList(),
      analysisTags: analysisTags,
    );
  }

  /// 添加分析标签
  TagManager addAnalysisTag(String tag) {
    if (analysisTags.contains(tag)) return this;
    return TagManager(
      baziTags: baziTags,
      analysisTags: [...analysisTags, tag],
    );
  }

  /// 删除分析标签
  TagManager removeAnalysisTag(String tag) {
    return TagManager(
      baziTags: baziTags,
      analysisTags: analysisTags.where((t) => t != tag).toList(),
    );
  }
}
