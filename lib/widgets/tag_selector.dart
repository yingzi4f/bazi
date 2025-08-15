import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/storage_service.dart';
import '../models/bazi_info.dart';

class TagSelector extends StatefulWidget {
  final List<String>? selectedTags;
  final Function(List<String>) onTagsChanged;
  final String hintText;
  final bool isCollapsible; // 是否可折叠

  const TagSelector({
    super.key,
    this.selectedTags,
    required this.onTagsChanged,
    this.hintText = '选择标签',
    this.isCollapsible = true, // 默认可折叠
  });

  @override
  State<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<TagSelector> with WidgetsBindingObserver {
  List<String> _availableTags = [];
  List<String> _selectedTags = [];
  final TextEditingController _newTagController = TextEditingController();
  bool _isExpanded = false; // 是否展开

  @override
  void initState() {
    super.initState();
    _selectedTags = widget.selectedTags ?? [];
    _loadTags();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _newTagController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 应用恢复时重新加载标签
      _loadTags();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 页面重新获得焦点时重新加载标签
    _loadTags();
  }

  Future<void> _loadTags() async {
    final tagManager = await StorageService.getTagManager();
    setState(() {
      _availableTags = tagManager.baziTags;
    });
  }

  void _addNewTag() async {
    final newTag = _newTagController.text.trim();
    if (newTag.isNotEmpty && !_availableTags.contains(newTag)) {
      await StorageService.addBaziTag(newTag);
      await _loadTags();
      _newTagController.clear();
      
      if (!_selectedTags.contains(newTag)) {
        setState(() {
          _selectedTags.add(newTag);
        });
        widget.onTagsChanged(_selectedTags);
      }
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
    widget.onTagsChanged(_selectedTags);
  }

  Future<void> _showTagManageDialog() async {
    await showDialog(
      context: context,
      builder: (context) => TagManageDialog(
        availableTags: _availableTags,
        onTagsChanged: () {
          _loadTags();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCollapsible) {
      return _buildCollapsibleWidget();
    } else {
      return _buildExpandedWidget();
    }
  }

  Widget _buildCollapsibleWidget() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 可点击的标题行
          Container(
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
                      if (_selectedTags.isNotEmpty) ...[
                        const SizedBox(height: AppStyles.spacingXS),
                        Text(
                          _selectedTags.join(', '),
                          style: AppStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
          
          // 展开的内容
          if (_isExpanded) ...[
            const SizedBox(height: AppStyles.spacingS),
            _buildExpandedWidget(),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandedWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 管理按钮（仅在非折叠模式或已展开时显示）
        if (!widget.isCollapsible || _isExpanded) ...[
          Row(
            children: [
              if (!widget.isCollapsible)
                Expanded(
                  child: Text(
                    widget.hintText,
                    style: AppStyles.labelStyle,
                  ),
                ),
              if (!widget.isCollapsible)
                IconButton(
                  icon: const Icon(Icons.settings, size: 20),
                  onPressed: _showTagManageDialog,
                  tooltip: '管理标签',
                ),
              if (widget.isCollapsible && _isExpanded)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.settings, size: 20),
                        onPressed: _showTagManageDialog,
                        tooltip: '管理标签',
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingS),
        ],
        
        // 可选标签
        if (_availableTags.isNotEmpty) ...[
          Wrap(
            spacing: AppStyles.spacingS,
            runSpacing: AppStyles.spacingXS,
            children: _availableTags.map((tag) {
              final isSelected = _selectedTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: isSelected,
                onSelected: (_) => _toggleTag(tag),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppStyles.spacingM),
        ],
        
        // 添加新标签
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newTagController,
                decoration: AppStyles.inputDecoration.copyWith(
                  hintText: '添加新标签',
                  isDense: true,
                ),
                onSubmitted: (_) => _addNewTag(),
              ),
            ),
            const SizedBox(width: AppStyles.spacingS),
            ElevatedButton(
              onPressed: _addNewTag,
              style: AppStyles.primaryButtonStyle,
              child: const Text('添加'),
            ),
          ],
        ),
        
        // 已选择的标签
        if (_selectedTags.isNotEmpty) ...[
          const SizedBox(height: AppStyles.spacingM),
          const Text('已选择：', style: AppStyles.bodySmall),
          const SizedBox(height: AppStyles.spacingS),
          Wrap(
            spacing: AppStyles.spacingXS,
            runSpacing: AppStyles.spacingXS,
            children: _selectedTags.map((tag) {
              return Chip(
                label: Text(tag),
                backgroundColor: AppColors.primary,
                labelStyle: const TextStyle(color: Colors.white),
                deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
                onDeleted: () => _toggleTag(tag),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class TagManageDialog extends StatefulWidget {
  final List<String> availableTags;
  final VoidCallback onTagsChanged;

  const TagManageDialog({
    super.key,
    required this.availableTags,
    required this.onTagsChanged,
  });

  @override
  State<TagManageDialog> createState() => _TagManageDialogState();
}

class _TagManageDialogState extends State<TagManageDialog> {
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _tags = List.from(widget.availableTags);
  }

  void _renameTag(String tag) async {
    final controller = TextEditingController(text: tag);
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
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != tag) {
                Navigator.of(context).pop(newName);
              } else {
                Navigator.of(context).pop();
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != tag) {
      // 更新全局TagManager
      final currentTagManager = await StorageService.getTagManager();
      final tempTagManager = currentTagManager.removeBaziTag(tag);
      final newTagManager = tempTagManager.addBaziTag(result);
      await StorageService.saveTagManager(newTagManager);
      
      // 更新所有使用该标签的案例
      await _updateAllCasesWithTag(tag, result);
      
      setState(() {
        final index = _tags.indexOf(tag);
        if (index != -1) {
          _tags[index] = result;
        }
      });
      widget.onTagsChanged();
    }
  }

  // 更新所有使用指定标签的案例
  Future<void> _updateAllCasesWithTag(String oldTag, String newTag) async {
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

  void _deleteTag(String tag) async {
    // 不允许删除"其他"标签
    if (tag == '其他') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('"其他"标签不可删除'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除标签"$tag"吗？\n使用该标签的案例将移动到"其他"标签中。'),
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

    if (confirm == true) {
      await StorageService.removeBaziTag(tag);
      setState(() {
        _tags.remove(tag);
      });
      widget.onTagsChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('管理标签'),
      content: SizedBox(
        width: double.maxFinite,
        child: _tags.isEmpty
            ? const Text('暂无标签')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: _tags.length,
                itemBuilder: (context, index) {
                  final tag = _tags[index];
                  return ListTile(
                    title: Text(tag),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (tag != '其他') // "其他"标签不能重命名
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _renameTag(tag),
                            tooltip: '重命名',
                          ),
                        if (tag == '其他')
                          const Icon(Icons.lock, color: Colors.grey)
                        else
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTag(tag),
                            tooltip: '删除',
                          ),
                      ],
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}