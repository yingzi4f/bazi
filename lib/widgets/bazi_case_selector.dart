import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';

class BaziCaseSelector extends StatefulWidget {
  final SavedBaziCase? selectedCase;
  final Function(SavedBaziCase?) onCaseSelected;
  final String hintText;

  const BaziCaseSelector({
    super.key,
    this.selectedCase,
    required this.onCaseSelected,
    this.hintText = '选择八字案例',
  });

  @override
  State<BaziCaseSelector> createState() => _BaziCaseSelectorState();
}

/// 全局刷新通知器，用于通知所有BaziCaseSelector刷新数据
class BaziCaseSelectorRefreshNotifier {
  static final ValueNotifier<int> _refreshNotifier = ValueNotifier<int>(0);
  
  /// 通知所有选择器刷新数据
  static void notifyRefresh() {
    _refreshNotifier.value++;
  }
  
  /// 获取刷新通知器
  static ValueNotifier<int> get refreshNotifier => _refreshNotifier;
}

class _BaziCaseSelectorState extends State<BaziCaseSelector> 
    with WidgetsBindingObserver {
  List<SavedBaziCase> _allCases = [];
  List<SavedBaziCase> _filteredCases = [];
  List<String> _availableTags = [];
  String? _selectedTag;
  final TextEditingController _searchController = TextEditingController();
  bool _isExpanded = false;
  bool _isLoadingData = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    WidgetsBinding.instance.addObserver(this);
    
    // 监听全局刷新通知
    BaziCaseSelectorRefreshNotifier.refreshNotifier.addListener(_refreshData);
    
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    BaziCaseSelectorRefreshNotifier.refreshNotifier.removeListener(_refreshData);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      // 应用恢复时刷新数据
      _refreshData();
    }
  }

  /// 刷新数据（避免重复调用）
  void _refreshData() {
    if (!_isLoadingData && mounted) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (_isLoadingData) return;
    
    _isLoadingData = true;
    try {
      final cases = await StorageService.getSavedBaziCases();
      final tagManager = await StorageService.getTagManager();
      
      if (mounted) {
        setState(() {
          _allCases = cases;
          _availableTags = tagManager.baziTags;
          _applyFilters();
        });
      }
    } finally {
      _isLoadingData = false;
    }
  }

  void _applyFilters() {
    final searchText = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredCases = _allCases.where((case_) {
        // 搜索过滤
        final matchesSearch = searchText.isEmpty ||
            case_.baziInfo.name?.toLowerCase().contains(searchText) == true ||
            case_.userNote?.toLowerCase().contains(searchText) == true ||
            case_.displayTitle.toLowerCase().contains(searchText);
        
        // 标签过滤
        final matchesTag = _selectedTag == null ||
            case_.baziInfo.tags?.contains(_selectedTag) == true;
        
        return matchesSearch && matchesTag;
      }).toList();
    });
  }

  void _selectCase(SavedBaziCase case_) {
    widget.onCaseSelected(case_);
    setState(() {
      _isExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 可点击的选择框
        GestureDetector(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: BoxDecoration(
              color: AppStyles.inputDecoration.fillColor,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppStyles.radiusM),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hintText,
                        style: AppStyles.labelStyle,
                      ),
                      if (widget.selectedCase != null) ...[
                        const SizedBox(height: AppStyles.spacingXS),
                        Text(
                          widget.selectedCase!.displayTitle,
                          style: AppStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          '${widget.selectedCase!.baziInfo.name ?? '未命名'} (${widget.selectedCase!.baziInfo.gender == 'male' ? '男' : '女'})',
                          style: AppStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: AppStyles.spacingXS),
                        Text(
                          '点击选择八字案例',
                          style: AppStyles.bodyMedium.copyWith(
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textLight,
                ),
              ],
            ),
          ),
        ),
        
        // 展开的选择器内容
        if (_isExpanded) ...[
          const SizedBox(height: AppStyles.spacingS),
          Container(
            decoration: AppStyles.cardDecoration,
            child: Column(
              children: [
                // 搜索框
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: '搜索姓名、备注...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppStyles.radiusS),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                
                // 标签过滤
                if (_availableTags.isNotEmpty) ...[
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingM),
                      itemCount: _availableTags.length + 1, // +1 for "全部"
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          final isSelected = _selectedTag == null;
                          return Container(
                            margin: const EdgeInsets.only(right: AppStyles.spacingS),
                            child: FilterChip(
                              label: const Text('全部'),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedTag = null;
                                  _applyFilters();
                                });
                              },
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          );
                        }
                        
                        final tag = _availableTags[index - 1];
                        final isSelected = _selectedTag == tag;
                        return Container(
                          margin: const EdgeInsets.only(right: AppStyles.spacingS),
                          child: FilterChip(
                            label: Text(tag),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                _selectedTag = tag;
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
                  ),
                  const Divider(),
                ],
                
                // 案例列表
                if (_filteredCases.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.all(AppStyles.spacingL),
                    child: Text(
                      '没有找到匹配的案例',
                      style: AppStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ] else ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredCases.length,
                      itemBuilder: (context, index) {
                        final case_ = _filteredCases[index];
                        final isSelected = widget.selectedCase?.id == case_.id;
                        
                        return ListTile(
                          title: Text(case_.displayTitle),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${case_.baziInfo.name ?? '未命名'} (${case_.baziInfo.gender == 'male' ? '男' : '女'})',
                                style: AppStyles.bodySmall,
                              ),
                              Text(
                                '${case_.baziInfo.birthDate} ${case_.baziInfo.birthTime}',
                                style: AppStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (case_.baziInfo.tags != null && case_.baziInfo.tags!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 4,
                                  children: case_.baziInfo.tags!.map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: AppColors.primary)
                              : null,
                          selected: isSelected,
                          onTap: () => _selectCase(case_),
                        );
                      },
                    ),
                  ),
                ],
                
                // 关闭按钮
                Padding(
                  padding: const EdgeInsets.all(AppStyles.spacingM),
                  child: Row(
                    children: [
                      if (widget.selectedCase != null)
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              widget.onCaseSelected(null);
                              setState(() {
                                _isExpanded = false;
                              });
                            },
                            child: const Text('清除选择'),
                          ),
                        ),
                      if (widget.selectedCase != null)
                        const SizedBox(width: AppStyles.spacingM),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isExpanded = false;
                            });
                          },
                          style: AppStyles.primaryButtonStyle,
                          child: const Text('关闭'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}