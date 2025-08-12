import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _baziHistory = [];
  List<AnalysisHistory> _analysisHistory = [];
  Set<int> _expandedBaziItems = <int>{};
  Set<int> _expandedAnalysisItems = <int>{};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final baziHistory = await StorageService.getBaziHistory();
    final analysisHistory = await StorageService.getAnalysisHistory();
    
    setState(() {
      _baziHistory = baziHistory;
      _analysisHistory = analysisHistory;
    });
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
      'labels': '人生标签分析',
      'forecast': '流年预测',
      'character': '人物比喻',
      'custom': '自定义功能',
    };
    return typeMap[type] ?? '未知类型';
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

  Future<void> _loadBaziCase(Map<String, dynamic> item) async {
    final baziInfo = BaziInfo.fromJson(item['baziInfo']);
    await StorageService.saveCurrentBazi(baziInfo);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ResultScreen(),
        ),
      );
    }
  }

  Future<void> _deleteBaziItem(int index) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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
      await StorageService.deleteBaziHistory(index);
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

  Future<void> _deleteAnalysisItem(int index) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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

  void _shareResult(AnalysisHistory item) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('分享功能开发中，敬请期待'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _goToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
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
            onPressed: _goToSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: '八字案例'),
            Tab(text: '分析记录'),
          ],
        ),
      ),
      body: Container(
        color: AppColors.background,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildBaziHistoryTab(),
            _buildAnalysisHistoryTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildBaziHistoryTab() {
    if (_baziHistory.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_outlined,
              size: 80,
              color: AppColors.textLight,
            ),
            SizedBox(height: AppStyles.spacingL),
            Text(
              '暂无八字案例',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textLight,
              ),
            ),
            SizedBox(height: AppStyles.spacingS),
            Text(
              '去录入八字信息开始分析吧',
              style: AppStyles.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      itemCount: _baziHistory.length,
      itemBuilder: (context, index) {
        final item = _baziHistory[index];
        final isExpanded = _expandedBaziItems.contains(index);
        final baziInfo = BaziInfo.fromJson(item['baziInfo']);

        return Container(
          margin: const EdgeInsets.only(bottom: AppStyles.spacingM),
          decoration: AppStyles.cardDecoration,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  baziInfo.name ?? '未命名案例',
                  style: AppStyles.titleSmall,
                ),
                subtitle: Text(
                  _formatTime(item['createTime']),
                  style: AppStyles.bodySmall,
                ),
                trailing: Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textLight,
                ),
                onTap: () => _toggleBaziItem(index),
              ),
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('出生日期', baziInfo.birthDate),
                      _buildInfoRow('出生时间', baziInfo.birthTime),
                      _buildInfoRow('性别', baziInfo.gender == 'male' ? '男' : '女'),
                      if (item['baziAnalysis'] != null) ...[
                        const SizedBox(height: AppStyles.spacingM),
                        const Text(
                          '八字简评：',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppStyles.spacingS),
                        Text(
                          item['baziAnalysis'],
                          style: AppStyles.bodyMedium,
                        ),
                      ],
                      if (item['note'] != null && item['note'].isNotEmpty) ...[
                        const SizedBox(height: AppStyles.spacingM),
                        const Text(
                          '备注：',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppStyles.spacingS),
                        Text(
                          item['note'],
                          style: AppStyles.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: AppStyles.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _loadBaziCase(item),
                              style: AppStyles.primaryButtonStyle,
                              child: const Text('重新分析'),
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingM),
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
    if (_analysisHistory.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 80,
              color: AppColors.textLight,
            ),
            SizedBox(height: AppStyles.spacingL),
            Text(
              '暂无分析记录',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textLight,
              ),
            ),
            SizedBox(height: AppStyles.spacingS),
            Text(
              '去使用辅助功能或创作工坊分析吧',
              style: AppStyles.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      itemCount: _analysisHistory.length,
      itemBuilder: (context, index) {
        final item = _analysisHistory[index];
        final isExpanded = _expandedAnalysisItems.contains(index);

        return Container(
          margin: const EdgeInsets.only(bottom: AppStyles.spacingM),
          decoration: AppStyles.cardDecoration,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  item.functionName ?? _getAnalysisTypeName(item.type),
                  style: AppStyles.titleSmall,
                ),
                subtitle: Text(
                  _formatTime(item.createTime),
                  style: AppStyles.bodySmall,
                ),
                trailing: Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textLight,
                ),
                onTap: () => _toggleAnalysisItem(index),
              ),
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('分析类型', _getAnalysisTypeName(item.type)),
                      if (item.selectedLabels != null && item.selectedLabels!.isNotEmpty)
                        _buildInfoRow('选择标签', item.selectedLabels!.join(', ')),
                      if (item.customCareer != null && item.customCareer!.isNotEmpty)
                        _buildInfoRow('自定义职业', item.customCareer!),
                      if (item.functionName != null && item.functionName!.isNotEmpty)
                        _buildInfoRow('功能名称', item.functionName!),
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
                          borderRadius: BorderRadius.circular(AppStyles.radiusM),
                        ),
                        child: Text(
                          item.result,
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: AppStyles.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _shareResult(item),
                              style: AppStyles.secondaryButtonStyle,
                              child: const Text('分享'),
                            ),
                          ),
                          const SizedBox(width: AppStyles.spacingM),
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
          Expanded(
            child: Text(
              value,
              style: AppStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
