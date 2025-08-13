import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bazi_info.dart';

/// 八字API服务 - 使用第三方API获取准确的八字计算结果
class BaziApiService {
  static const String _baseUrl = 'https://bzapi2.iwzbz.com/getbasebz7.php';

  /// 通过API获取八字信息
  ///
  /// [birthDate] 出生日期
  /// [birthTime] 出生时间，格式为 "HH:MM"
  /// [isMale] 是否为男性，true为男性(s=1)，false为女性(s=0)
  static Future<BaziApiResponse> calculateBazi({
    required DateTime birthDate,
    required String birthTime,
    required bool isMale,
  }) async {
    try {
      // 构建API URL
      final dateStr =
          '${birthDate.year.toString().padLeft(4, '0')}-'
          '${birthDate.month.toString().padLeft(2, '0')}-'
          '${birthDate.day.toString().padLeft(2, '0')}';

      final sexParam = isMale ? '1' : '0';
      final url = '$_baseUrl?d=$dateStr%20$birthTime&s=$sexParam';

      print('调用八字API: $url');

      // 发送请求
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // 解码JSON响应
        final jsonData = json.decode(response.body);
        print('API响应: $jsonData');

        return BaziApiResponse.fromJson(jsonData);
      } else {
        throw Exception('API请求失败: ${response.statusCode}');
      }
    } catch (e) {
      print('八字API调用错误: $e');
      rethrow;
    }
  }
}

/// 八字API响应数据模型
class BaziApiResponse {
  final int sex; // 性别：1男，0女
  final Map<String, String> bz; // 八字信息
  final List<String> ss; // 主星（十神）
  final List<List<String>> cg; // 藏干
  final List<List<String>> cgss; // 副星（藏干十神）
  final List<String> dayun; // 大运
  final int qiyunsui; // 起运岁数
  final String lunarDate; // 阴历日期（从bz[8]获取）

  BaziApiResponse({
    required this.sex,
    required this.bz,
    required this.ss,
    required this.cg,
    required this.cgss,
    required this.dayun,
    required this.qiyunsui,
    required this.lunarDate,
  });

  factory BaziApiResponse.fromJson(Map<String, dynamic> json) {
    return BaziApiResponse(
      sex: json['sex'] ?? 1,
      bz: Map<String, String>.from(json['bz'] ?? {}),
      ss: List<String>.from(json['ss'] ?? []),
      cg:
          (json['cg'] as List<dynamic>?)
              ?.map((item) => List<String>.from(item))
              .toList() ??
          [],
      cgss:
          (json['cgss'] as List<dynamic>?)
              ?.map((item) => List<String>.from(item))
              .toList() ??
          [],
      dayun: List<String>.from(json['dayun'] ?? []),
      qiyunsui: json['qiyunsui'] ?? 1,
      lunarDate: json['bz']?['8'] ?? '',
    );
  }

  /// 获取年柱
  String get yearPillar => '${bz['0'] ?? ''}${bz['1'] ?? ''}';

  /// 获取月柱
  String get monthPillar => '${bz['2'] ?? ''}${bz['3'] ?? ''}';

  /// 获取日柱
  String get dayPillar => '${bz['4'] ?? ''}${bz['5'] ?? ''}';

  /// 获取时柱
  String get hourPillar => '${bz['6'] ?? ''}${bz['7'] ?? ''}';

  /// 获取日主（日柱天干）
  String get dayMaster => bz['4'] ?? '';

  /// 获取四柱数组
  List<String> get fourPillars => [
    yearPillar,
    monthPillar,
    dayPillar,
    hourPillar,
  ];

  /// 获取天干数组
  List<String> get tianGan => [
    bz['0'] ?? '', // 年天干
    bz['2'] ?? '', // 月天干
    bz['4'] ?? '', // 日天干
    bz['6'] ?? '', // 时天干
  ];

  /// 获取地支数组
  List<String> get diZhi => [
    bz['1'] ?? '', // 年地支
    bz['3'] ?? '', // 月地支
    bz['5'] ?? '', // 日地支
    bz['7'] ?? '', // 时地支
  ];

  /// 获取主星数组（处理日柱显示逻辑）
  List<String> get mainStars {
    List<String> result = List.from(ss);
    // 日柱根据性别显示：0显示元男，1显示元女
    if (result.length > 2) {
      result[2] = sex == 0 ? '元女' : '元男';
    }
    return result;
  }

  /// 转换为BaziData模型
  BaziData toBaziData() {
    return BaziData(
      yearPillar: BaziPillar(
        tianGan: tianGan[0],
        diZhi: diZhi[0],
        mainStar: mainStars.isNotEmpty ? mainStars[0] : '',
        hiddenStems: cg.isNotEmpty ? cg[0] : [],
        hiddenStars: cgss.isNotEmpty ? cgss[0] : [],
      ),
      monthPillar: BaziPillar(
        tianGan: tianGan[1],
        diZhi: diZhi[1],
        mainStar: mainStars.length > 1 ? mainStars[1] : '',
        hiddenStems: cg.length > 1 ? cg[1] : [],
        hiddenStars: cgss.length > 1 ? cgss[1] : [],
      ),
      dayPillar: BaziPillar(
        tianGan: tianGan[2],
        diZhi: diZhi[2],
        mainStar: mainStars.length > 2 ? mainStars[2] : '',
        hiddenStems: cg.length > 2 ? cg[2] : [],
        hiddenStars: cgss.length > 2 ? cgss[2] : [],
      ),
      hourPillar: BaziPillar(
        tianGan: tianGan[3],
        diZhi: diZhi[3],
        mainStar: mainStars.length > 3 ? mainStars[3] : '',
        hiddenStems: cg.length > 3 ? cg[3] : [],
        hiddenStars: cgss.length > 3 ? cgss[3] : [],
      ),
      dayMaster: dayMaster,
      lunarDate: lunarDate,
    );
  }

  /// 转换为DayunData模型列表
  List<DayunData> toDayunDataList() {
    return dayun.asMap().entries.map((entry) {
      final index = entry.key;
      final pillar = entry.value;
      final startAge = qiyunsui + (index * 10);
      final endAge = startAge + 9;

      return DayunData(
        pillar: pillar,
        startAge: startAge,
        endAge: endAge,
        tianGan: pillar.isNotEmpty ? pillar[0] : '',
        diZhi: pillar.length > 1 ? pillar[1] : '',
      );
    }).toList();
  }
}
