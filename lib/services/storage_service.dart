import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bazi_info.dart';

class StorageService {
  static const String _currentBaziKey = 'currentBazi';
  static const String _baziHistoryKey = 'baziHistory';
  static const String _analysisHistoryKey = 'analysisHistory';
  static const String _customFunctionsKey = 'customFunctions';
  static const String _appSettingsKey = 'appSettings';
  static const String _isFirstLaunchKey = 'isFirstLaunch';
  static const String _dayunStartAgeKey = 'dayunStartAge';
  static const String _savedCasesKey = 'savedBaziCases';
  static const String _customPluginsKey = 'customPlugins';

  /// 保存当前八字信息
  static Future<void> saveCurrentBazi(BaziInfo baziInfo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentBaziKey, jsonEncode(baziInfo.toJson()));
  }

  /// 获取当前八字信息
  static Future<BaziInfo?> getCurrentBazi() async {
    final prefs = await SharedPreferences.getInstance();
    final baziJson = prefs.getString(_currentBaziKey);
    if (baziJson != null) {
      try {
        return BaziInfo.fromJson(jsonDecode(baziJson));
      } catch (e) {
        print('解析八字信息失败: $e');
        return null;
      }
    }
    return null;
  }

  /// 保存八字案例到历史记录
  static Future<void> saveBaziToHistory(
    BaziInfo baziInfo, {
    String? baziAnalysis,
    String? note,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_baziHistoryKey);

    List<Map<String, dynamic>> history = [];
    if (historyJson != null) {
      try {
        final decoded = jsonDecode(historyJson);
        if (decoded is List) {
          history = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('解析历史记录失败: $e');
      }
    }

    final caseData = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'baziInfo': baziInfo.toJson(),
      'baziAnalysis': baziAnalysis,
      'note': note,
      'createTime': DateTime.now().toIso8601String(),
    };

    history.insert(0, caseData);
    await prefs.setString(_baziHistoryKey, jsonEncode(history));
  }

  /// 获取八字历史记录
  static Future<List<Map<String, dynamic>>> getBaziHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_baziHistoryKey);

    if (historyJson != null) {
      try {
        final decoded = jsonDecode(historyJson);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('解析八字历史记录失败: $e');
      }
    }
    return [];
  }

  /// 保存分析记录到历史
  static Future<void> saveAnalysisToHistory(AnalysisHistory analysis) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_analysisHistoryKey);

    List<Map<String, dynamic>> history = [];
    if (historyJson != null) {
      try {
        final decoded = jsonDecode(historyJson);
        if (decoded is List) {
          history = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('解析分析历史记录失败: $e');
      }
    }

    history.insert(0, analysis.toJson());
    await prefs.setString(_analysisHistoryKey, jsonEncode(history));
  }

  /// 获取分析历史记录
  static Future<List<AnalysisHistory>> getAnalysisHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_analysisHistoryKey);

    if (historyJson != null) {
      try {
        final decoded = jsonDecode(historyJson);
        if (decoded is List) {
          return decoded
              .map(
                (item) =>
                    AnalysisHistory.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList();
        }
      } catch (e) {
        print('解析分析历史记录失败: $e');
      }
    }
    return [];
  }

  /// 删除八字历史记录
  static Future<void> deleteBaziHistory(int index) async {
    final history = await getBaziHistory();
    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_baziHistoryKey, jsonEncode(history));
    }
  }

  /// 删除分析历史记录
  static Future<void> deleteAnalysisHistory(int index) async {
    final history = await getAnalysisHistory();
    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _analysisHistoryKey,
        jsonEncode(history.map((h) => h.toJson()).toList()),
      );
    }
  }

  /// 保存应用设置
  static Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appSettingsKey, jsonEncode(settings));
  }

  /// 获取应用设置
  static Future<Map<String, dynamic>> getAppSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_appSettingsKey);

    if (settingsJson != null) {
      try {
        final decoded = jsonDecode(settingsJson);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (e) {
        print('解析应用设置失败: $e');
      }
    }
    return {};
  }

  /// 检查是否为首次启动
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_isFirstLaunchKey) ?? false);
  }

  /// 设置已启动标记
  static Future<void> setLaunched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstLaunchKey, true);
  }

  /// 初始化默认数据
  static Future<void> initDefaultData() async {
    if (await isFirstLaunch()) {
      // 初始化空的历史记录
      final prefs = await SharedPreferences.getInstance();

      if (!prefs.containsKey(_baziHistoryKey)) {
        await prefs.setString(_baziHistoryKey, jsonEncode([]));
      }

      if (!prefs.containsKey(_analysisHistoryKey)) {
        await prefs.setString(_analysisHistoryKey, jsonEncode([]));
      }

      if (!prefs.containsKey(_customFunctionsKey)) {
        await prefs.setString(_customFunctionsKey, jsonEncode([]));
      }

      await setLaunched();
      print('应用数据初始化完成');
    }
  }

  /// 保存大运起始年龄
  static Future<void> saveDayunStartAge(int age) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dayunStartAgeKey, age);
  }

  /// 获取大运起始年龄
  static Future<int> getDayunStartAge() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_dayunStartAgeKey) ?? 3; // 默认3岁
  }

  /// 保存八字案例
  static Future<void> saveBaziCase(SavedBaziCase baziCase) async {
    final prefs = await SharedPreferences.getInstance();
    final casesJson = prefs.getString(_savedCasesKey);

    List<Map<String, dynamic>> cases = [];
    if (casesJson != null) {
      try {
        final decoded = jsonDecode(casesJson);
        if (decoded is List) {
          cases = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('解析保存的案例失败: $e');
      }
    }

    // 检查是否已存在相同ID的案例
    final existingIndex = cases.indexWhere(
      (caseData) => caseData['id'] == baziCase.id,
    );
    if (existingIndex != -1) {
      // 更新existing案例
      cases[existingIndex] = baziCase.toJson();
    } else {
      // 添加新案例到列表开头
      cases.insert(0, baziCase.toJson());
    }

    await prefs.setString(_savedCasesKey, jsonEncode(cases));
  }

  /// 获取所有保存的八字案例
  static Future<List<SavedBaziCase>> getSavedBaziCases() async {
    final prefs = await SharedPreferences.getInstance();
    final casesJson = prefs.getString(_savedCasesKey);

    if (casesJson != null) {
      try {
        final decoded = jsonDecode(casesJson);
        if (decoded is List) {
          return decoded
              .cast<Map<String, dynamic>>()
              .map((json) => SavedBaziCase.fromJson(json))
              .toList();
        }
      } catch (e) {
        print('解析保存的案例失败: $e');
      }
    }
    return [];
  }

  /// 删除保存的八字案例
  static Future<void> deleteBaziCase(int caseId) async {
    final prefs = await SharedPreferences.getInstance();
    final casesJson = prefs.getString(_savedCasesKey);

    if (casesJson != null) {
      try {
        final decoded = jsonDecode(casesJson);
        if (decoded is List) {
          final cases = List<Map<String, dynamic>>.from(decoded);
          cases.removeWhere((caseData) => caseData['id'] == caseId);
          await prefs.setString(_savedCasesKey, jsonEncode(cases));
        }
      } catch (e) {
        print('删除案例失败: $e');
      }
    }
  }

  /// 保存自定义插件
  static Future<void> saveCustomPlugin(CustomPlugin plugin) async {
    final prefs = await SharedPreferences.getInstance();
    final pluginsJson = prefs.getString(_customPluginsKey);

    List<Map<String, dynamic>> plugins = [];
    if (pluginsJson != null) {
      try {
        final decoded = jsonDecode(pluginsJson);
        if (decoded is List) {
          plugins = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('解析保存的插件失败: $e');
      }
    }

    // 检查是否已存在相同ID的插件
    final existingIndex = plugins.indexWhere(
      (pluginData) => pluginData['id'] == plugin.id,
    );
    if (existingIndex != -1) {
      // 更新existing插件
      plugins[existingIndex] = plugin.toJson();
    } else {
      // 添加新插件到列表开头
      plugins.insert(0, plugin.toJson());
    }

    await prefs.setString(_customPluginsKey, jsonEncode(plugins));
  }

  /// 获取所有自定义插件
  static Future<List<CustomPlugin>> getCustomPlugins() async {
    final prefs = await SharedPreferences.getInstance();
    final pluginsJson = prefs.getString(_customPluginsKey);

    if (pluginsJson != null) {
      try {
        final decoded = jsonDecode(pluginsJson);
        if (decoded is List) {
          return decoded
              .cast<Map<String, dynamic>>()
              .map((json) => CustomPlugin.fromJson(json))
              .toList();
        }
      } catch (e) {
        print('解析保存的插件失败: $e');
      }
    }
    return [];
  }

  /// 删除自定义插件
  static Future<void> deleteCustomPlugin(int pluginId) async {
    final prefs = await SharedPreferences.getInstance();
    final pluginsJson = prefs.getString(_customPluginsKey);

    if (pluginsJson != null) {
      try {
        final decoded = jsonDecode(pluginsJson);
        if (decoded is List) {
          final plugins = List<Map<String, dynamic>>.from(decoded);
          plugins.removeWhere((pluginData) => pluginData['id'] == pluginId);
          await prefs.setString(_customPluginsKey, jsonEncode(plugins));
        }
      } catch (e) {
        print('删除插件失败: $e');
      }
    }
  }

  /// 清空所有数据
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentBaziKey);
    await prefs.remove(_baziHistoryKey);
    await prefs.remove(_analysisHistoryKey);
    await prefs.remove(_customFunctionsKey);
    await prefs.remove(_appSettingsKey);
    await prefs.remove(_isFirstLaunchKey);
    await prefs.remove(_dayunStartAgeKey);
    await prefs.remove(_customPluginsKey);
  }
}
