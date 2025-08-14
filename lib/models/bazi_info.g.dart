// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bazi_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaziInfo _$BaziInfoFromJson(Map<String, dynamic> json) => BaziInfo(
  birthDate: json['birthDate'] as String,
  birthTime: json['birthTime'] as String,
  gender: json['gender'] as String,
  name: json['name'] as String?,
  timestamp: (json['timestamp'] as num).toInt(),
  tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

Map<String, dynamic> _$BaziInfoToJson(BaziInfo instance) => <String, dynamic>{
  'birthDate': instance.birthDate,
  'birthTime': instance.birthTime,
  'gender': instance.gender,
  'name': instance.name,
  'timestamp': instance.timestamp,
  'tags': instance.tags,
};

BaziPillar _$BaziPillarFromJson(Map<String, dynamic> json) => BaziPillar(
  tianGan: json['tianGan'] as String,
  diZhi: json['diZhi'] as String,
  mainStar: json['mainStar'] as String,
  hiddenStems:
      (json['hiddenStems'] as List<dynamic>).map((e) => e as String).toList(),
  hiddenStars:
      (json['hiddenStars'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$BaziPillarToJson(BaziPillar instance) =>
    <String, dynamic>{
      'tianGan': instance.tianGan,
      'diZhi': instance.diZhi,
      'mainStar': instance.mainStar,
      'hiddenStems': instance.hiddenStems,
      'hiddenStars': instance.hiddenStars,
    };

BaziData _$BaziDataFromJson(Map<String, dynamic> json) => BaziData(
  yearPillar: BaziPillar.fromJson(json['yearPillar'] as Map<String, dynamic>),
  monthPillar: BaziPillar.fromJson(json['monthPillar'] as Map<String, dynamic>),
  dayPillar: BaziPillar.fromJson(json['dayPillar'] as Map<String, dynamic>),
  hourPillar: BaziPillar.fromJson(json['hourPillar'] as Map<String, dynamic>),
  dayMaster: json['dayMaster'] as String,
  lunarDate: json['lunarDate'] as String,
);

Map<String, dynamic> _$BaziDataToJson(BaziData instance) => <String, dynamic>{
  'yearPillar': instance.yearPillar,
  'monthPillar': instance.monthPillar,
  'dayPillar': instance.dayPillar,
  'hourPillar': instance.hourPillar,
  'dayMaster': instance.dayMaster,
  'lunarDate': instance.lunarDate,
};

DayunData _$DayunDataFromJson(Map<String, dynamic> json) => DayunData(
  pillar: json['pillar'] as String,
  startAge: (json['startAge'] as num).toInt(),
  endAge: (json['endAge'] as num).toInt(),
  tianGan: json['tianGan'] as String,
  diZhi: json['diZhi'] as String,
);

Map<String, dynamic> _$DayunDataToJson(DayunData instance) => <String, dynamic>{
  'pillar': instance.pillar,
  'startAge': instance.startAge,
  'endAge': instance.endAge,
  'tianGan': instance.tianGan,
  'diZhi': instance.diZhi,
};

LiuNianData _$LiuNianDataFromJson(Map<String, dynamic> json) => LiuNianData(
  year: (json['year'] as num).toInt(),
  ganzhi: json['ganzhi'] as String,
  wuxing: json['wuxing'] as String,
  shishen: json['shishen'] as String,
);

Map<String, dynamic> _$LiuNianDataToJson(LiuNianData instance) =>
    <String, dynamic>{
      'year': instance.year,
      'ganzhi': instance.ganzhi,
      'wuxing': instance.wuxing,
      'shishen': instance.shishen,
    };

AnalysisHistory _$AnalysisHistoryFromJson(Map<String, dynamic> json) =>
    AnalysisHistory(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      result: json['result'] as String,
      selectedLabels:
          (json['selectedLabels'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(),
      customCareer: json['customCareer'] as String?,
      functionName: json['functionName'] as String?,
      createTime: json['createTime'] as String,
      baziInfo:
          json['baziInfo'] == null
              ? null
              : BaziInfo.fromJson(json['baziInfo'] as Map<String, dynamic>),
      userNote: json['userNote'] as String?,
      title: json['title'] as String?,
      tag: json['tag'] as String?,
    );

Map<String, dynamic> _$AnalysisHistoryToJson(AnalysisHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'result': instance.result,
      'selectedLabels': instance.selectedLabels,
      'customCareer': instance.customCareer,
      'functionName': instance.functionName,
      'createTime': instance.createTime,
      'baziInfo': instance.baziInfo,
      'userNote': instance.userNote,
      'title': instance.title,
      'tag': instance.tag,
    };

SavedBaziCase _$SavedBaziCaseFromJson(Map<String, dynamic> json) =>
    SavedBaziCase(
      id: (json['id'] as num).toInt(),
      baziInfo: BaziInfo.fromJson(json['baziInfo'] as Map<String, dynamic>),
      baziResult:
          json['baziResult'] == null
              ? null
              : BaziResult.fromJson(json['baziResult'] as Map<String, dynamic>),
      userNote: json['userNote'] as String?,
      aiAnalysisResults: (json['aiAnalysisResults'] as Map<String, dynamic>?)
          ?.map((k, e) => MapEntry(k, e as String)),
      createTime: json['createTime'] as String,
      updateTime: json['updateTime'] as String?,
    );

Map<String, dynamic> _$SavedBaziCaseToJson(SavedBaziCase instance) =>
    <String, dynamic>{
      'id': instance.id,
      'baziInfo': instance.baziInfo,
      'baziResult': instance.baziResult,
      'userNote': instance.userNote,
      'aiAnalysisResults': instance.aiAnalysisResults,
      'createTime': instance.createTime,
      'updateTime': instance.updateTime,
    };

BaziResult _$BaziResultFromJson(Map<String, dynamic> json) => BaziResult(
  baziData: BaziData.fromJson(json['baziData'] as Map<String, dynamic>),
  dayunData:
      (json['dayunData'] as List<dynamic>)
          .map((e) => DayunData.fromJson(e as Map<String, dynamic>))
          .toList(),
  dayMaster: json['dayMaster'] as String,
);

Map<String, dynamic> _$BaziResultToJson(BaziResult instance) =>
    <String, dynamic>{
      'baziData': instance.baziData,
      'dayunData': instance.dayunData,
      'dayMaster': instance.dayMaster,
    };

LiunianDetailData _$LiunianDetailDataFromJson(Map<String, dynamic> json) =>
    LiunianDetailData(
      year: (json['year'] as num).toInt(),
      age: (json['age'] as num).toInt(),
      ganzhi: json['ganzhi'] as String,
      tianGanShishen: json['tianGanShishen'] as String,
      tianGanShishenShort: json['tianGanShishenShort'] as String,
      diZhiShishens:
          (json['diZhiShishens'] as List<dynamic>)
              .map((e) => e as String)
              .toList(),
    );

Map<String, dynamic> _$LiunianDetailDataToJson(LiunianDetailData instance) =>
    <String, dynamic>{
      'year': instance.year,
      'age': instance.age,
      'ganzhi': instance.ganzhi,
      'tianGanShishen': instance.tianGanShishen,
      'tianGanShishenShort': instance.tianGanShishenShort,
      'diZhiShishens': instance.diZhiShishens,
    };

CustomPlugin _$CustomPluginFromJson(Map<String, dynamic> json) => CustomPlugin(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  prompt: json['prompt'] as String,
  createTime: json['createTime'] as String,
  updateTime: json['updateTime'] as String?,
);

Map<String, dynamic> _$CustomPluginToJson(CustomPlugin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'prompt': instance.prompt,
      'createTime': instance.createTime,
      'updateTime': instance.updateTime,
    };

TagManager _$TagManagerFromJson(Map<String, dynamic> json) => TagManager(
  baziTags:
      (json['baziTags'] as List<dynamic>).map((e) => e as String).toList(),
  analysisTags:
      (json['analysisTags'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$TagManagerToJson(TagManager instance) =>
    <String, dynamic>{
      'baziTags': instance.baziTags,
      'analysisTags': instance.analysisTags,
    };
