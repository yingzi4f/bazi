import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  List<SavedBaziCase> _savedCases = [];
  List<AnalysisHistory> _analysisHistory = [];
  final Set<int> _expandedBaziItems = <int>{};
  final Set<int> _expandedAnalysisItems = <int>{};

  // 搜索和过滤
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';
  String? _selectedBaziTag;
  String? _selectedAnalysisTag;
  TagManager _tagManager = TagManager.defaultTags;

  // 过滤后的列表
  List<SavedBaziCase> _filteredSavedCases = [];
  List<AnalysisHistory> _filteredAnalysisHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addObserver(this);
    _searchController.addListener(_onSearchChanged);
    _loadHistory();
    _loadTagManager();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // 应用恢复时刷新历史记录和标签
      _loadHistory();
      _loadTagManager();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 页面重新获得焦点时也刷新标签管理器
    // 这确保从其他页面切换回来时能获取最新的标签
    _loadTagManager();
  }

  Future<void> _loadHistory() async {
    final savedCases = await StorageService.getSavedBaziCases();
    final analysisHistory = await StorageService.getAnalysisHistory();

    setState(() {
      _savedCases = savedCases;
      _analysisHistory = analysisHistory;
      _applyFilters();
    });
  }

  Future<void> _loadTagManager() async {
    final tagManager = await StorageService.getTagManager();
    setState(() {
      _tagManager = tagManager;
      // 重新应用过滤器以更新显示
      _applyFilters();
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchText = _searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  void _applyFilters() {
    // 过滤八字案例
    _filteredSavedCases =
        _savedCases.where((case_) {
          final matchesSearch =
              _searchText.isEmpty ||
              case_.baziInfo.name?.toLowerCase().contains(_searchText) ==
                  true ||
              case_.userNote?.toLowerCase().contains(_searchText) == true ||
              case_.displayTitle.toLowerCase().contains(_searchText);

          final matchesTag =
              _selectedBaziTag == null ||
              case_.baziInfo.tags?.contains(_selectedBaziTag) == true;

          return matchesSearch && matchesTag;
        }).toList();

    // 过滤分析记录
    _filteredAnalysisHistory =
        _analysisHistory.where((analysis) {
          final matchesSearch =
              _searchText.isEmpty ||
              analysis.displayTitle.toLowerCase().contains(_searchText) ||
              analysis.functionName?.toLowerCase().contains(_searchText) ==
                  true ||
              analysis.baziInfo?.name?.toLowerCase().contains(_searchText) ==
                  true;

          final matchesTag =
              _selectedAnalysisTag == null ||
              analysis.tag == _selectedAnalysisTag ||
              analysis.functionName == _selectedAnalysisTag;

          return matchesSearch && matchesTag;
        }).toList();
  }

  String _formatTime(String timeString) {
    try {
      final date = DateTime.parse(timeString);
      return DateFormat('yyyy-MM-dd HH:mm').format(date);
    } catch (e) {
      return timeString;
    }
  }

  String _getAnalysisTypeName(String type) {
    const typeMap = {
      'life_situation': '人生境况分析',
      'forecast': '未来五年预测',
      'literary_character': '文学人物比喻',
      'custom': '自定义功能',
      'labels': '人生标签分析',
      'character': '人物比喻',
    };
    return typeMap[type] ?? type;
  }

  String _getAnalysisDisplayName(String key) {
    const displayMap = {
      'basic_analysis': '基础性格分析',
      'dayun_analysis': '大运分析',
      'life_situation': '人生境况分析',
      'forecast': '未来五年预测',
      'literary_character': '文学人物比喻',
      'custom_analysis': '自定义分析',
    };
    return displayMap[key] ?? key;
  }

  void _toggleBaziItem(int index) {
    setState(() {
      if (_expandedBaziItems.contains(index)) {
        _expandedBaziItems.remove(index);
      } else {
        _expandedBaziItems.add(index);
      }
    });
  }

  void _toggleAnalysisItem(int index) {
    setState(() {
      if (_expandedAnalysisItems.contains(index)) {
        _expandedAnalysisItems.remove(index);
      } else {
        _expandedAnalysisItems.add(index);
      }
    });
  }

  Future<void> _loadBaziCase(SavedBaziCase savedCase) async {
    await StorageService.saveCurrentBazi(savedCase.baziInfo);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ResultScreen()),
      );
    }
  }

  Future<void> _editBaziInfo(SavedBaziCase savedCase, int index) async {
    final nameController = TextEditingController(
      text: savedCase.baziInfo.name ?? '',
    );
    final noteController = TextEditingController(
      text: savedCase.userNote ?? '',
    );
    List<String> selectedTags = List<String>.from(
      savedCase.baziInfo.tags ?? [],
    );
    TagManager currentTagManager = _tagManager;

    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  title: const Text('修改八字信息'),
                  content: SizedBox(
                    width: double.maxFinite,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: '姓名',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: noteController,
                            decoration: const InputDecoration(
                              labelText: '备注',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          // 标签选择区域
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppStyles.spacingM),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(AppStyles.radiusS),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      '标签分类',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton.icon(
                                      onPressed: () => _showAddTagDialog(context, setState, currentTagManager, (newTagManager) {
                                        currentTagManager = newTagManager;
                                      }),
                                      icon: const Icon(Icons.add, size: 18),
                                      label: const Text('新增标签'),
                                      style: TextButton.styleFrom(
                                        textStyle: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppStyles.spacingS),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: currentTagManager.baziTags.map((tag) {
                                    final isSelected = selectedTags.contains(tag);
                                    return FilterChip(
                                        label: Text(tag),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          setState(() {
                                            if (selected) {
                                              selectedTags.add(tag);
                                            } else {
                                              selectedTags.remove(tag);
                                            }
                                          });
                                        },
                                        selectedColor: AppColors.primary,
                                        labelStyle: TextStyle(
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
                                        ),
                                      );
                                  }).toList(),
                                ),
                                if (currentTagManager.baziTags.isEmpty)
                                  const Text(
                                    '暂无标签，点击新增标签创建',
                                    style: TextStyle(color: AppColors.textSecondary),
                                  ),
                                const SizedBox(height: AppStyles.spacingS),
                                const Text(
                                  '提示：点击标签选择/取消选择',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () async {
                        // 保存更新的标签管理器
                        await StorageService.saveTagManager(currentTagManager);
                        if (context.mounted) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      child: const Text('保存'),
                    ),
                  ],
                ),
          ),
    );

    if (result == true) {
      final updatedBaziInfo = savedCase.baziInfo.copyWith(
        name:
            nameController.text.trim().isEmpty
                ? null
                : nameController.text.trim(),
        tags: selectedTags,
      );

      final updatedCase = SavedBaziCase(
        id: savedCase.id,
        baziInfo: updatedBaziInfo,
        baziResult: savedCase.baziResult,
        userNote:
            noteController.text.trim().isEmpty
                ? null
                : noteController.text.trim(),
        aiAnalysisResults: savedCase.aiAnalysisResults,
        createTime: savedCase.createTime,
        updateTime: DateTime.now().toIso8601String(),
      );

      await StorageService.saveBaziCase(updatedCase);
      await _loadHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('八字信息修改成功'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _editBaziResult(SavedBaziCase savedCase, int index) async {
    // 检查是否有分析结果
    if (savedCase.aiAnalysisResults == null ||
        savedCase.aiAnalysisResults!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('该案例暂无分析结果可修改'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    // 收集所有AI分析结果用于编辑
    final Map<String, TextEditingController> controllers = {};
    final Map<String, String> analysisTypeNames = {
      'basic_analysis': '基础分析',
      'dayun_analysis': '大运分析',
      'life_situation': '人生境况分析',
      'forecast': '未来五年预测',
      'literary_character': '文学人物比喻',
    };

    // 为每个AI分析结果创建控制器
    for (final entry in savedCase.aiAnalysisResults!.entries) {
      controllers[entry.key] = TextEditingController(text: entry.value);
    }

    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('修改分析结果'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children:
                      controllers.entries.map((entry) {
                        final analysisType = entry.key;
                        final controller = entry.value;
                        final displayName =
                            analysisTypeNames[analysisType] ?? analysisType;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: TextField(
                            controller: controller,
                            decoration: InputDecoration(
                              labelText: displayName,
                              border: const OutlineInputBorder(),
                            ),
                            maxLines: 6,
                          ),
                        );
                      }).toList(),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('保存'),
              ),
            ],
          ),
    );

    if (result == true) {
      // 收集修改后的分析结果
      final Map<String, String> updatedResults = {};
      for (final entry in controllers.entries) {
        final text = entry.value.text.trim();
        if (text.isNotEmpty) {
          updatedResults[entry.key] = text;
        }
      }

      final updatedCase = SavedBaziCase(
        id: savedCase.id,
        baziInfo: savedCase.baziInfo,
        baziResult: savedCase.baziResult,
        userNote: savedCase.userNote,
        aiAnalysisResults: updatedResults,
        createTime: savedCase.createTime,
        updateTime: DateTime.now().toIso8601String(),
      );

      await StorageService.saveBaziCase(updatedCase);
      await _loadHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('分析结果修改成功'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    // 清理控制器
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> _deleteBaziItem(int index) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('确认删除'),
            content: const Text('确定要删除这条记录吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('删除'),
              ),
            ],
          ),
    );

    if (result == true) {
      final caseToDelete = _savedCases[index];
      await StorageService.deleteBaziCase(caseToDelete.id);
      _expandedBaziItems.remove(index);
      await _loadHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('删除成功'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _editAnalysisItem(AnalysisHistory analysis, int index) async {
    final titleController = TextEditingController(text: analysis.title ?? '');
    final noteController = TextEditingController(text: analysis.userNote ?? '');
    final resultController = TextEditingController(text: analysis.result);

    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('修改分析记录'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: '标题',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: '备注',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: resultController,
                      decoration: const InputDecoration(
                        labelText: '分析结果',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 8,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('保存'),
              ),
            ],
          ),
    );

    if (result == true) {
      final updatedAnalysis = analysis.copyWith(
        title:
            titleController.text.trim().isEmpty
                ? null
                : titleController.text.trim(),
        userNote:
            noteController.text.trim().isEmpty
                ? null
                : noteController.text.trim(),
        result: resultController.text.trim(),
      );

      // 更新历史记录
      final allAnalysis = await StorageService.getAnalysisHistory();
      final originalIndex = allAnalysis.indexWhere(
        (item) => item.id == analysis.id,
      );

      if (originalIndex != -1) {
        allAnalysis[originalIndex] = updatedAnalysis;

        // 保存更新后的历史记录
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'analysisHistory',
          jsonEncode(allAnalysis.map((h) => h.toJson()).toList()),
        );

        await _loadHistory();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('修改成功'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteAnalysisItem(int index) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('确认删除'),
            content: const Text('确定要删除这条记录吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('删除'),
              ),
            ],
          ),
    );

    if (result == true) {
      await StorageService.deleteAnalysisHistory(index);
      _expandedAnalysisItems.remove(index);
      await _loadHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('删除成功'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _copyToClipboard(String content, String itemName) async {
    try {
      await Clipboard.setData(ClipboardData(text: content));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$itemName已复制到剪贴板'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('复制失败'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _refreshHistory() async {
    await _loadHistory();
    await _loadTagManager();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('历史记录已刷新'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// 公开的刷新方法，供主界面调用
  void refreshHistory() {
    if (mounted) {
      _loadHistory();
      _loadTagManager();
    }
  }

  void _goToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史记录'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _refreshHistory,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新历史记录',
          ),
          IconButton(
            onPressed: _goToSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [Tab(text: '八字案例'), Tab(text: '分析记录')],
        ),
      ),
      body: Container(
        color: AppColors.background,
        child: Column(
          children: [
            // 搜索栏
            _buildSearchBar(),
            // 标签过滤栏
            _buildTagFilterBar(),
            // 内容区域
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildBaziHistoryTab(), _buildAnalysisHistoryTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: '搜索姓名、备注、标题...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon:
              _searchText.isNotEmpty
                  ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTagFilterBar() {
    return SizedBox(
      height: 50,
      child: TabBarView(
        controller: _tabController,
        children: [
          // 八字案例标签栏
          _buildBaziTagFilter(),
          // 分析记录标签栏
          _buildAnalysisTagFilter(),
        ],
      ),
    );
  }

  Widget _buildBaziTagFilter() {
    final tags = ['全部', ..._tagManager.baziTags];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingM),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tags.length,
        itemBuilder: (context, index) {
          final tag = tags[index];
          final isSelected =
              (tag == '全部' && _selectedBaziTag == null) ||
              _selectedBaziTag == tag;

          return Container(
            margin: const EdgeInsets.only(right: AppStyles.spacingS),
            child: FilterChip(
              label: Text(tag),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedBaziTag = tag == '全部' ? null : tag;
                  _applyFilters();
                });
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnalysisTagFilter() {
    final tags = ['全部', ..._tagManager.analysisTags];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingM),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tags.length,
        itemBuilder: (context, index) {
          final tag = tags[index];
          final isSelected =
              (tag == '全部' && _selectedAnalysisTag == null) ||
              _selectedAnalysisTag == tag;

          return Container(
            margin: const EdgeInsets.only(right: AppStyles.spacingS),
            child: FilterChip(
              label: Text(tag),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedAnalysisTag = tag == '全部' ? null : tag;
                  _applyFilters();
                });
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBaziHistoryTab() {
    if (_filteredSavedCases.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_outlined, size: 80, color: AppColors.textLight),
            const SizedBox(height: AppStyles.spacingL),
            Text(
              _savedCases.isEmpty ? '暂无八字案例' : '没有找到匹配的案例',
              style: const TextStyle(fontSize: 18, color: AppColors.textLight),
            ),
            const SizedBox(height: AppStyles.spacingS),
            Text(
              _savedCases.isEmpty ? '去录入八字信息开始分析吧' : '尝试调整搜索条件或标签筛选',
              style: AppStyles.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      itemCount: _filteredSavedCases.length,
      itemBuilder: (context, index) {
        final savedCase = _filteredSavedCases[index];
        final isExpanded = _expandedBaziItems.contains(index);
        final baziInfo = savedCase.baziInfo;

        return Container(
          margin: const EdgeInsets.only(bottom: AppStyles.spacingM),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppStyles.radiusL),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // 上部 70% - 姓名区域
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppStyles.spacingL,
                  AppStyles.spacingL,
                  AppStyles.spacingL,
                  AppStyles.spacingS,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _getBaziDisplayName(savedCase, index),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Text(
                      savedCase.formattedCreateTime,
                      style: AppStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // 下部 30% - 备注区域
              if (savedCase.userNote != null && savedCase.userNote!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    AppStyles.spacingL,
                    0,
                    AppStyles.spacingL,
                    AppStyles.spacingM,
                  ),
                  child: Text(
                    savedCase.userNote!,
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              // 展开/折叠按钮
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                ),
                child: InkWell(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(AppStyles.radiusL),
                    bottomRight: Radius.circular(AppStyles.radiusL),
                  ),
                  onTap: () => _toggleBaziItem(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppStyles.spacingS,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isExpanded ? '收起详情' : '查看详情',
                          style: AppStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 八字信息标题与复制按钮
                      Row(
                        children: [
                          const Text(
                            '八字信息',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingS),
                          IconButton(
                            onPressed: () {
                              final content = '''姓名：${baziInfo.name ?? '未设置'}
出生日期：${baziInfo.birthDate}
出生时间：${baziInfo.birthTime}
性别：${baziInfo.gender == 'male' ? '男' : '女'}
${savedCase.userNote != null && savedCase.userNote!.isNotEmpty ? '备注：${savedCase.userNote}' : ''}''';
                              _copyToClipboard(content, '八字信息');
                            },
                            icon: const Icon(Icons.copy, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: '复制八字信息',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppStyles.spacingS),
                      _buildInfoRow('姓名', baziInfo.name ?? '未设置'),
                      _buildInfoRow('出生日期', baziInfo.birthDate),
                      _buildInfoRow('出生时间', baziInfo.birthTime),
                      _buildInfoRow(
                        '性别',
                        baziInfo.gender == 'male' ? '男' : '女',
                      ),

                      // 显示完整的八字分析结果
                      if (savedCase.baziResult != null) ...[
                        const SizedBox(height: AppStyles.spacingM),
                        // 阴历日期和日主信息
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppStyles.spacingM),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              AppStyles.radiusS,
                            ),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                savedCase.baziResult!.baziData.lunarDate,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: AppStyles.spacingXS),
                              Text(
                                '日主：${savedCase.baziResult!.dayMaster}',
                                style: AppStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppStyles.spacingM),
                        // 八字排盘表格
                        _buildBaziTable(savedCase.baziResult!),
                      ],
                      if (savedCase.aiAnalysisResults != null &&
                          savedCase.aiAnalysisResults!.isNotEmpty) ...[
                        const SizedBox(height: AppStyles.spacingM),
                        // AI分析结果标题与复制按钮
                        Row(
                          children: [
                            const Text(
                              'AI分析结果',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: AppStyles.spacingS),
                            IconButton(
                              onPressed: () {
                                final results = <String>[];
                                final typeNames = {
                                  'basic_analysis': '基础分析',
                                  'dayun_analysis': '大运分析',
                                  'life_situation': '人生境况分析',
                                  'forecast': '未来五年预测',
                                  'literary_character': '文学人物比喻',
                                };

                                for (final entry
                                    in savedCase.aiAnalysisResults!.entries) {
                                  final typeName =
                                      typeNames[entry.key] ?? entry.key;
                                  results.add('【$typeName】\n${entry.value}');
                                }

                                final content = results.join('\n\n');
                                _copyToClipboard(content, 'AI分析结果');
                              },
                              icon: const Icon(Icons.copy, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: '复制分析结果',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppStyles.spacingS),
                        ...savedCase.aiAnalysisResults!.entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppStyles.spacingS,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getAnalysisDisplayName(entry.key),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppStyles.spacingXS),
                                Text(entry.value, style: AppStyles.bodySmall),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (savedCase.userNote != null &&
                          savedCase.userNote!.isNotEmpty) ...[
                        const SizedBox(height: AppStyles.spacingM),
                        const Text(
                          '用户笔记：',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppStyles.spacingS),
                        Text(savedCase.userNote!, style: AppStyles.bodyMedium),
                      ],
                      const SizedBox(height: AppStyles.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _loadBaziCase(savedCase),
                              style: AppStyles.primaryButtonStyle,
                              child: const Text('重新分析'),
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingS),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _editBaziInfo(savedCase, index),
                              style: AppStyles.secondaryButtonStyle,
                              child: const Text('修改八字'),
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingS),
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  () => _editBaziResult(savedCase, index),
                              style: AppStyles.secondaryButtonStyle,
                              child: const Text('修改结果'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppStyles.spacingS),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _deleteBaziItem(index),
                              style: AppStyles.dangerButtonStyle,
                              child: const Text('删除'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalysisHistoryTab() {
    if (_filteredAnalysisHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.analytics_outlined,
              size: 80,
              color: AppColors.textLight,
            ),
            const SizedBox(height: AppStyles.spacingL),
            Text(
              _analysisHistory.isEmpty ? '暂无分析记录' : '没有找到匹配的记录',
              style: const TextStyle(fontSize: 18, color: AppColors.textLight),
            ),
            const SizedBox(height: AppStyles.spacingS),
            Text(
              _analysisHistory.isEmpty ? '去使用辅助功能或创作工坊分析吧' : '尝试调整搜索条件或标签筛选',
              style: AppStyles.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      itemCount: _filteredAnalysisHistory.length,
      itemBuilder: (context, index) {
        final item = _filteredAnalysisHistory[index];
        final isExpanded = _expandedAnalysisItems.contains(index);

        return Container(
          margin: const EdgeInsets.only(bottom: AppStyles.spacingM),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppStyles.radiusL),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // 上部 70% - 姓名区域
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppStyles.spacingL,
                  AppStyles.spacingL,
                  AppStyles.spacingL,
                  AppStyles.spacingS,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _getAnalysisRecordDisplayName(item, index),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Text(
                      _formatTime(item.createTime),
                      style: AppStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // 下部 30% - 备注区域
              if (item.userNote != null && item.userNote!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    AppStyles.spacingL,
                    0,
                    AppStyles.spacingL,
                    AppStyles.spacingM,
                  ),
                  child: Text(
                    item.userNote!,
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              // 展开/折叠按钮
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                ),
                child: InkWell(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(AppStyles.radiusL),
                    bottomRight: Radius.circular(AppStyles.radiusL),
                  ),
                  onTap: () => _toggleAnalysisItem(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppStyles.spacingS,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isExpanded ? '收起详情' : '查看详情',
                          style: AppStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('分析类型', _getAnalysisTypeName(item.type)),
                      if (item.selectedLabels != null &&
                          item.selectedLabels!.isNotEmpty)
                        _buildInfoRow('选择标签', item.selectedLabels!.join(', ')),
                      if (item.customCareer != null &&
                          item.customCareer!.isNotEmpty)
                        _buildInfoRow('自定义职业', item.customCareer!),
                      if (item.functionName != null &&
                          item.functionName!.isNotEmpty)
                        _buildInfoRow('功能名称', item.functionName!),
                      if (item.baziInfo != null) ...[
                        const SizedBox(height: AppStyles.spacingS),
                        const Text(
                          '八字信息：',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppStyles.spacingXS),
                        _buildInfoRow('姓名', item.baziInfo!.name ?? '未设置'),
                        _buildInfoRow('出生日期', item.baziInfo!.birthDate),
                        _buildInfoRow('出生时间', item.baziInfo!.birthTime),
                        _buildInfoRow(
                          '性别',
                          item.baziInfo!.gender == 'male' ? '男' : '女',
                        ),
                      ],
                      const SizedBox(height: AppStyles.spacingM),
                      const Text(
                        '分析结果：',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppStyles.spacingS),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceColor,
                          borderRadius: BorderRadius.circular(
                            AppStyles.radiusM,
                          ),
                        ),
                        child: Text(item.result, style: AppStyles.bodyMedium),
                      ),
                      const SizedBox(height: AppStyles.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                String content = '';
                                if (item.title != null &&
                                    item.title!.isNotEmpty) {
                                  content += '标题：${item.title}\n';
                                }
                                content +=
                                    '分析类型：${_getAnalysisTypeName(item.type)}\n';
                                if (item.baziInfo != null) {
                                  final baziInfo = item.baziInfo!;
                                  content += '姓名：${baziInfo.name ?? "未设置"}\n';
                                  content += '出生日期：${baziInfo.birthDate}\n';
                                  content += '出生时间：${baziInfo.birthTime}\n';
                                  content +=
                                      '性别：${baziInfo.gender == 'male' ? '男' : '女'}\n';
                                }
                                if (item.functionName != null &&
                                    item.functionName!.isNotEmpty) {
                                  content += '功能：${item.functionName}\n';
                                }
                                if (item.userNote != null &&
                                    item.userNote!.isNotEmpty) {
                                  content += '备注：${item.userNote}\n';
                                }
                                content +=
                                    '创建时间：${_formatTime(item.createTime)}\n\n';
                                content += '分析结果：\n${item.result}';
                                _copyToClipboard(content, '分析记录');
                              },
                              style: AppStyles.secondaryButtonStyle,
                              child: const Text('复制'),
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingS),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _editAnalysisItem(item, index),
                              style: AppStyles.secondaryButtonStyle,
                              child: const Text('修改'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppStyles.spacingS),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _deleteAnalysisItem(index),
                              style: AppStyles.dangerButtonStyle,
                              child: const Text('删除'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label：',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: Text(value, style: AppStyles.bodyMedium)),
        ],
      ),
    );
  }

  // 构建八字表格（与结果页面保持一致）
  Widget _buildBaziTable(BaziResult baziResult) {
    final pillars = baziResult.baziData.pillars;
    const columnLabels = ['年柱', '月柱', '日柱', '时柱'];

    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  '八字排盘',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Table(
            border: TableBorder.all(color: AppColors.border),
            columnWidths: const {
              0: FixedColumnWidth(60), // 左侧标签列固定宽度
            },
            children: [
              // 表头行
              TableRow(
                decoration: const BoxDecoration(
                  color: AppColors.backgroundLight,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...columnLabels.map(
                    (label) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              // 十神行（使用简称）
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '十神',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        _getShishenShortName(pillar.mainStar),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 天干行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '天干',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.tianGan,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _getTianGanColor(pillar.tianGan),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 地支行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '地支',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.diZhi,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _getDiZhiColor(pillar.diZhi),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 藏干行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '藏干',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map(
                    (pillar) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: AppStyles.spacingS,
                      ),
                      child: Column(
                        children:
                            pillar.hiddenStems
                                .map(
                                  (stem) => Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 1,
                                    ),
                                    child: Text(
                                      stem,
                                      style: TextStyle(
                                        color: _getTianGanColor(stem),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 十神简称映射
  String _getShishenShortName(String shishen) {
    final shortNames = {
      '正印': '正印',
      '偏印': '偏印',
      '正官': '正官',
      '七杀': '七杀',
      '正财': '正财',
      '偏财': '偏财',
      '食神': '食神',
      '伤官': '伤官',
      '比肩': '比肩',
      '劫财': '劫财',
    };
    return shortNames[shishen] ?? shishen;
  }

  // 复用结果页面的颜色方法
  Color _getTianGanColor(String tianGan) {
    final ganColors = {
      '甲': AppColors.wood,
      '乙': AppColors.wood,
      '丙': AppColors.fire,
      '丁': AppColors.fire,
      '戊': AppColors.earth,
      '己': AppColors.earth,
      '庚': AppColors.metal,
      '辛': AppColors.metal,
      '壬': AppColors.water,
      '癸': AppColors.water,
    };
    return ganColors[tianGan] ?? AppColors.textPrimary;
  }

  Color _getDiZhiColor(String diZhi) {
    final zhiColors = {
      '寅': AppColors.wood,
      '卯': AppColors.wood,
      '巳': AppColors.fire,
      '午': AppColors.fire,
      '辰': AppColors.earth,
      '戌': AppColors.earth,
      '丑': AppColors.earth,
      '未': AppColors.earth,
      '申': AppColors.metal,
      '酉': AppColors.metal,
      '亥': AppColors.water,
      '子': AppColors.water,
    };
    return zhiColors[diZhi] ?? AppColors.textPrimary;
  }

  // 生成八字案例显示名称
  String _getBaziDisplayName(SavedBaziCase savedCase, int index) {
    final name = savedCase.baziInfo.name;
    if (name != null && name.trim().isNotEmpty) {
      return name;
    }
    return '案例 ${index + 1}';
  }

  // 生成分析记录显示名称
  String _getAnalysisRecordDisplayName(AnalysisHistory item, int index) {
    String displayName = '';

    // 基础名称
    if (item.baziInfo?.name != null && item.baziInfo!.name!.trim().isNotEmpty) {
      displayName = item.baziInfo!.name!;
    } else {
      displayName = '记录 ${index + 1}';
    }

    // 添加标签/类型信息
    String tagInfo = '';
    if (item.functionName != null && item.functionName!.isNotEmpty) {
      tagInfo = item.functionName!;
    } else if (item.type == 'dayun_analysis') {
      tagInfo = '大运分析';
    } else if (item.type == 'life_situation') {
      tagInfo = '人生状况分析';
    } else if (item.type == 'forecast') {
      tagInfo = '流年预测';
    } else if (item.type == 'basic_analysis') {
      tagInfo = '基础分析';
    } else if (item.type == 'literary_character') {
      tagInfo = '文学人物比喻';
    } else if (item.tag != null && item.tag!.isNotEmpty) {
      tagInfo = item.tag!;
    }

    if (tagInfo.isNotEmpty) {
      displayName += ' ($tagInfo)';
    }

    return displayName;
  }

  // 显示添加标签对话框
  Future<void> _showAddTagDialog(
    BuildContext context,
    StateSetter setState,
    TagManager tagManager,
    Function(TagManager) onTagManagerUpdated,
  ) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新增标签'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '标签名称',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('添加'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final newTagManager = tagManager.addBaziTag(result);
      setState(() {
        onTagManagerUpdated(newTagManager);
      });
    }
  }

  // 显示重命名标签对话框
  Future<void> _showRenameTagDialog(
    BuildContext context,
    StateSetter setState,
    String oldTag,
    TagManager tagManager,
    Function(TagManager, String?, String?) onTagManagerUpdated,
  ) async {
    final controller = TextEditingController(text: oldTag);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重命名标签'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '标签名称',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != oldTag) {
                // 1. 更新全局TagManager
                final currentGlobalTagManager = await StorageService.getTagManager();
                final tempTagManager = currentGlobalTagManager.removeBaziTag(oldTag);
                final newGlobalTagManager = tempTagManager.addBaziTag(newName);
                await StorageService.saveTagManager(newGlobalTagManager);
                
                // 2. 更新所有使用该标签的案例
                await _updateTagInAllCases(oldTag, newName);
                
                if (context.mounted) {
                  Navigator.of(context).pop(newName);
                }
              } else {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
            child: const Text('保存'),
          ),
          if (oldTag != '其他') // 不允许删除"其他"标签
            TextButton(
              onPressed: () async {
                // 确认删除标签
                final confirmDelete = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('确认删除'),
                    content: Text('确定要删除标签"$oldTag"吗？\n使用该标签的案例将移动到"其他"标签中。'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('取消'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('删除'),
                      ),
                    ],
                  ),
                );
                
                if (confirmDelete == true) {
                  // 1. 更新全局TagManager
                  final currentGlobalTagManager = await StorageService.getTagManager();
                  // 确保"其他"标签存在
                  final tagManagerWithOther = currentGlobalTagManager.baziTags.contains('其他') 
                      ? currentGlobalTagManager 
                      : currentGlobalTagManager.addBaziTag('其他');
                  final newGlobalTagManager = tagManagerWithOther.removeBaziTag(oldTag);
                  await StorageService.saveTagManager(newGlobalTagManager);
                  
                  // 2. 更新所有使用该标签的案例
                  await _removeTagFromAllCases(oldTag);
                  
                  if (context.mounted) {
                    Navigator.of(context).pop('DELETE');
                  }
                }
              },
              child: const Text('删除', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
    );

    if (result == 'DELETE') {
      final newTagManager = tagManager.removeBaziTag(oldTag);
      setState(() {
        onTagManagerUpdated(newTagManager, oldTag, null); // 删除操作
      });
    } else if (result != null && result.isNotEmpty && result != oldTag) {
      final tempTagManager = tagManager.removeBaziTag(oldTag);
      final newTagManager = tempTagManager.addBaziTag(result);
      setState(() {
        onTagManagerUpdated(newTagManager, oldTag, result); // 重命名操作
      });
    }
  }

  // 更新所有案例中的标签名称
  Future<void> _updateTagInAllCases(String oldTag, String newTag) async {
    final allCases = await StorageService.getSavedBaziCases();
    for (final case_ in allCases) {
      if (case_.baziInfo.tags?.contains(oldTag) == true) {
        final updatedTags = case_.baziInfo.tags!.map((tag) => tag == oldTag ? newTag : tag).toList();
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
        await StorageService.saveBaziCase(updatedCase);
      }
    }
  }

  // 从所有案例中删除标签
  Future<void> _removeTagFromAllCases(String tagToRemove) async {
    final allCases = await StorageService.getSavedBaziCases();
    
    // 确保"其他"标签存在
    const otherTag = '其他';
    final currentTagManager = await StorageService.getTagManager();
    if (!currentTagManager.baziTags.contains(otherTag)) {
      final updatedTagManager = currentTagManager.addBaziTag(otherTag);
      await StorageService.saveTagManager(updatedTagManager);
    }
    
    for (final case_ in allCases) {
      if (case_.baziInfo.tags?.contains(tagToRemove) == true) {
        final updatedTags = case_.baziInfo.tags!.where((tag) => tag != tagToRemove).toList();
        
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
        await StorageService.saveBaziCase(updatedCase);
      }
    }
  }
}
