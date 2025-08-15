import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/bazi_info.dart';
import '../widgets/bazi_case_selector.dart';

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
  static const String _tagManagerKey = 'tagManager';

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

  /// 保存分析到历史记录（带自动标签）
  static Future<void> saveAnalysisToHistoryWithAutoTag(AnalysisHistory analysis) async {
    // 自动生成标签
    String? autoTag;
    if (analysis.functionName != null) {
      autoTag = analysis.functionName;
    } else if (analysis.type.isNotEmpty) {
      // 根据类型映射标签
      const typeTagMap = {
        'life_situation': '人生境况分析',
        'forecast': '未来五年预测',
        'literary_character': '文学人物比喻',
        'custom': '自定义功能',
        'character': '人物比喻',
      };
      autoTag = typeTagMap[analysis.type] ?? analysis.type;
    }

    // 创建带标签的分析记录
    final analysisWithTag = analysis.copyWith(tag: autoTag);
    
    // 如果有新标签，添加到标签管理器
    if (autoTag != null) {
      await addAnalysisTag(autoTag);
    }
    
    // 保存到历史记录
    await saveAnalysisToHistory(analysisWithTag);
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
    
    // 通知所有BaziCaseSelector刷新数据
    BaziCaseSelectorRefreshNotifier.notifyRefresh();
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
          
          // 通知所有BaziCaseSelector刷新数据
          BaziCaseSelectorRefreshNotifier.notifyRefresh();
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
    
    // 同步标签：如果是新插件，添加标签
    if (existingIndex == -1) {
      await addAnalysisTag(plugin.name);
    }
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
          
          // 找到要删除的插件名称
          String? deletedPluginName;
          final pluginToDelete = plugins.firstWhere(
            (pluginData) => pluginData['id'] == pluginId,
            orElse: () => <String, dynamic>{},
          );
          if (pluginToDelete.isNotEmpty) {
            deletedPluginName = pluginToDelete['name'] as String?;
          }
          
          // 删除插件
          plugins.removeWhere((pluginData) => pluginData['id'] == pluginId);
          await prefs.setString(_customPluginsKey, jsonEncode(plugins));
          
          // 同步删除标签，并处理历史记录
          if (deletedPluginName != null) {
            await _handlePluginDeletion(deletedPluginName);
          }
        }
      } catch (e) {
        print('删除插件失败: $e');
      }
    }
  }
    /// 处理插件删除时的标签同步
  static Future<void> _handlePluginDeletion(String pluginName) async {
       // 更新历史记录中的标签
         await _updateAnalysisHistoryTagsAfterDeletion(pluginName);
       // 删除对应的分析标签
        await removeAnalysisTag(pluginName);
        }
      
        /// 更新分析历史记录中的标签（插件删除后）
         static Future<void> _updateAnalysisHistoryTagsAfterDeletion(String deletedPluginName) async {      
          final analysisHistory = await getAnalysisHistory();
         bool hasChanges = false;
        
          for (int i = 0; i < analysisHistory.length; i++) {
           final analysis = analysisHistory[i];
             if (analysis.tag == deletedPluginName || analysis.functionName == deletedPluginName) {
                analysisHistory[i] = analysis.copyWith(tag: '其他');
              hasChanges = true;
              }
          }
           
           if (hasChanges) {
              final prefs = await SharedPreferences.getInstance();
           await prefs.setString(
                _analysisHistoryKey,
                jsonEncode(analysisHistory.map((h) => h.toJson()).toList()),
            );
              
            // 确保"其他"标签存在
              await addAnalysisTag('其他');
            }
         }
        

  /// 获取标签管理器
  static Future<TagManager> getTagManager() async {
    final prefs = await SharedPreferences.getInstance();
    final tagManagerJson = prefs.getString(_tagManagerKey);
    
    if (tagManagerJson != null) {
      try {
        return TagManager.fromJson(jsonDecode(tagManagerJson));
      } catch (e) {
        print('解析标签管理器失败: $e');
        return TagManager.defaultTags;
      }
    }
    return TagManager.defaultTags;
  }

  /// 保存标签管理器
  static Future<void> saveTagManager(TagManager tagManager) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tagManagerKey, jsonEncode(tagManager.toJson()));
  }

  /// 添加八字标签
  static Future<void> addBaziTag(String tag) async {
    final tagManager = await getTagManager();
    final updatedTagManager = tagManager.addBaziTag(tag);
    await saveTagManager(updatedTagManager);
  }

  /// 删除八字标签
  static Future<void> removeBaziTag(String tag) async {
    // 确保"其他"标签存在
    const otherTag = '其他';
    final tagManager = await getTagManager();
    TagManager updatedTagManager = tagManager;
    
    if (!updatedTagManager.baziTags.contains(otherTag)) {
      updatedTagManager = updatedTagManager.addBaziTag(otherTag);
    }
    
    // 删除指定标签
    updatedTagManager = updatedTagManager.removeBaziTag(tag);
    await saveTagManager(updatedTagManager);
    
    // 处理受影响的案例
    await _moveUntaggedCasesToOther(tag);
  }

  /// 将删除标签后没有标签的案例移动到"其他"标签
  static Future<void> _moveUntaggedCasesToOther(String removedTag) async {
    const otherTag = '其他';
    final allCases = await getSavedBaziCases();
    
    for (final case_ in allCases) {
      if (case_.baziInfo.tags?.contains(removedTag) == true) {
        final updatedTags = case_.baziInfo.tags!.where((tag) => tag != removedTag).toList();
        
        // 如果删除标签后案例没有任何标签，则添加"其他"标签
        if (updatedTags.isEmpty) {
          updatedTags.add(otherTag);
        }
        
        final updatedBaziInfo = case_.baziInfo.copyWith(tags: updatedTags);
        final updatedCase = SavedBaziCase(
          id: case_.id,
          baziInfo: updatedBaziInfo,
          baziResult: case_.baziResult,
          userNote: case_.userNote,
          aiAnalysisResults: case_.aiAnalysisResults,
          createTime: case_.createTime,
          updateTime: DateTime.now().toIso8601String(),
        );
        await saveBaziCase(updatedCase);
      }
    }
  }

  /// 添加分析标签
  static Future<void> addAnalysisTag(String tag) async {
    final tagManager = await getTagManager();
    final updatedTagManager = tagManager.addAnalysisTag(tag);
    await saveTagManager(updatedTagManager);
  }

  /// 删除分析标签
  static Future<void> removeAnalysisTag(String tag) async {
    final tagManager = await getTagManager();
    final updatedTagManager = tagManager.removeAnalysisTag(tag);
    await saveTagManager(updatedTagManager);
  }

  /// 同步创意工坊插件标签
  static Future<void> syncCustomPluginTags() async {
    final plugins = await getCustomPlugins();
    final tagManager = await getTagManager();
    
    // 获取当前分析标签
    final currentAnalysisTags = Set<String>.from(tagManager.analysisTags);
    
    // 添加插件名称作为标签
    for (final plugin in plugins) {
      currentAnalysisTags.add(plugin.name);
    }
    
    // 更新标签管理器
    final updatedTagManager = TagManager(
      baziTags: tagManager.baziTags,
      analysisTags: currentAnalysisTags.toList(),
    );
    
    await saveTagManager(updatedTagManager);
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
    await prefs.remove(_tagManagerKey);
    await prefs.remove(_savedCasesKey);
  }

  /// 导出所有数据
  static Future<String> exportAllData() async {
    final prefs = await SharedPreferences.getInstance();
    
    final exportData = <String, dynamic>{
      'exportTime': DateTime.now().toIso8601String(),
      'appVersion': '1.0.0', // 可以从package.json或其他地方获取
      'data': <String, dynamic>{},
    };

    // 导出所有关键数据
    final keys = [
      _currentBaziKey,
      _baziHistoryKey, 
      _analysisHistoryKey,
      _savedCasesKey,
      _customPluginsKey,
      _tagManagerKey,
      _appSettingsKey,
      _customFunctionsKey,
    ];

    for (final key in keys) {
      final value = prefs.getString(key);
      if (value != null) {
        exportData['data'][key] = value;
      }
    }

    // 导出整数类型的设置
    final intValue = prefs.getInt(_dayunStartAgeKey);
    if (intValue != null) {
      exportData['data'][_dayunStartAgeKey] = intValue;
    }

    return jsonEncode(exportData);
  }

  /// 将数据导出到文件
  static Future<File> exportDataToFile() async {
    final exportData = await exportAllData();
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'bazism_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${directory.path}/$fileName');
    
    await file.writeAsString(exportData);
    return file;
  }

  /// 从JSON字符串导入数据
  static Future<void> importDataFromJson(String jsonData) async {
    try {
      final importData = jsonDecode(jsonData) as Map<String, dynamic>;
      final data = importData['data'] as Map<String, dynamic>;
      
      final prefs = await SharedPreferences.getInstance();
      
      // 导入所有数据
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;
        
        if (value is String) {
          await prefs.setString(key, value);
        } else if (value is int) {
          await prefs.setInt(key, value);
        } else if (value is bool) {
          await prefs.setBool(key, value);
        }
      }
      
      // 通知BaziCaseSelector刷新数据
      BaziCaseSelectorRefreshNotifier.notifyRefresh();
      
    } catch (e) {
      throw Exception('导入数据失败: $e');
    }
  }

  /// 从文件导入数据
  static Future<void> importDataFromFile(File file) async {
    if (!await file.exists()) {
      throw Exception('备份文件不存在');
    }
    
    final jsonData = await file.readAsString();
    await importDataFromJson(jsonData);
  }

  /// 获取导出数据的统计信息
  static Future<Map<String, int>> getExportDataStats() async {
    final savedCases = await getSavedBaziCases();
    final analysisHistory = await getAnalysisHistory();
    final customPlugins = await getCustomPlugins();
    final tagManager = await getTagManager();
    
    return {
      'savedCases': savedCases.length,
      'analysisHistory': analysisHistory.length,
      'customPlugins': customPlugins.length,
      'tags': tagManager.baziTags.length,
    };
  }
}
