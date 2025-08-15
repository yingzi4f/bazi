import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/bazi_api_service.dart';
import '../widgets/save_analysis_dialog.dart';
import '../widgets/bazi_case_selector.dart';

class WorkshopScreen extends StatefulWidget {
  const WorkshopScreen({super.key});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> {
  List<CustomPlugin> _plugins = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlugins();
  }

  Future<void> _loadPlugins() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final plugins = await StorageService.getCustomPlugins();
      // 同步插件标签
      await StorageService.syncCustomPluginTags();
      setState(() {
        _plugins = plugins;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('创作工坊'),
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showCreatePluginDialog,
            icon: const Icon(Icons.add),
            tooltip: '创建新插件',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppStyles.backgroundGradient),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppStyles.spacingM),
            Text('加载插件中...'),
          ],
        ),
      );
    }

    if (_plugins.isEmpty) {
      return _buildEmptyState();
    }

    return _buildPluginList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.extension,
            size: 80,
            color: AppColors.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: AppStyles.spacingL),
          const Text('还没有自定义插件', style: AppStyles.titleMedium),
          const SizedBox(height: AppStyles.spacingS),
          const Text('创建您的第一个八字分析插件', style: AppStyles.bodyMedium),
          const SizedBox(height: AppStyles.spacingL),
          ElevatedButton.icon(
            onPressed: _showCreatePluginDialog,
            style: AppStyles.primaryButtonStyle,
            icon: const Icon(Icons.add),
            label: const Text('创建插件'),
          ),
        ],
      ),
    );
  }

  Widget _buildPluginList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      itemCount: _plugins.length,
      itemBuilder: (context, index) {
        final plugin = _plugins[index];
        return _buildPluginCard(plugin, index);
      },
    );
  }

  Widget _buildPluginCard(CustomPlugin plugin, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppStyles.spacingM),
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.extension, color: AppColors.primary, size: 24),
            ),
            title: Text(plugin.name, style: AppStyles.titleSmall),
            subtitle: Text(
              plugin.description,
              style: AppStyles.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) => _handlePluginAction(value, plugin),
              itemBuilder:
                  (context) => [
                    const PopupMenuItem(
                      value: 'use',
                      child: Row(
                        children: [
                          Icon(Icons.play_arrow, size: 20),
                          SizedBox(width: 8),
                          Text('使用插件'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('编辑插件'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('删除插件', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppStyles.spacingS),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '创建时间: ${plugin.formattedCreateTime}',
                      style: AppStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (plugin.updateTime != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.update,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '更新时间: ${plugin.formattedUpdateTime}',
                        style: AppStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppStyles.spacingS),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _usePlugin(plugin),
                    style: AppStyles.primaryButtonStyle,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('使用插件'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handlePluginAction(String action, CustomPlugin plugin) {
    switch (action) {
      case 'use':
        _usePlugin(plugin);
        break;
      case 'edit':
        _showEditPluginDialog(plugin);
        break;
      case 'delete':
        _showDeleteConfirmDialog(plugin);
        break;
    }
  }

  void _showCreatePluginDialog() {
    showDialog(
      context: context,
      builder:
          (context) => _PluginEditorDialog(
            onSave: (plugin) async {
              await StorageService.saveCustomPlugin(plugin);
              await _loadPlugins();
            },
          ),
    );
  }

  void _showEditPluginDialog(CustomPlugin plugin) {
    showDialog(
      context: context,
      builder:
          (context) => _PluginEditorDialog(
            plugin: plugin,
            onSave: (updatedPlugin) async {
              await StorageService.saveCustomPlugin(updatedPlugin);
              await _loadPlugins();
            },
          ),
    );
  }

  void _showDeleteConfirmDialog(CustomPlugin plugin) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusM),
            ),
            title: const Text('确认删除'),
            content: Text('确定要删除插件"${plugin.name}"吗？删除后无法恢复。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  navigator.pop();
                  await StorageService.deleteCustomPlugin(plugin.id);
                  await _loadPlugins();
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('插件"${plugin.name}"已删除'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('删除'),
              ),
            ],
          ),
    );
  }

  void _usePlugin(CustomPlugin plugin) {
    showDialog(
      context: context,
      builder: (context) => _PluginRunnerDialog(plugin: plugin),
    );
  }
}

/// 插件编辑器对话框
class _PluginEditorDialog extends StatefulWidget {
  final CustomPlugin? plugin;
  final Function(CustomPlugin) onSave;

  const _PluginEditorDialog({this.plugin, required this.onSave});

  @override
  State<_PluginEditorDialog> createState() => _PluginEditorDialogState();
}

class _PluginEditorDialogState extends State<_PluginEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _promptController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.plugin != null) {
      _nameController.text = widget.plugin!.name;
      _descriptionController.text = widget.plugin!.description;
      _promptController.text = widget.plugin!.prompt;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.plugin == null ? Icons.add : Icons.edit,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppStyles.spacingS),
                Text(
                  widget.plugin == null ? '创建插件' : '编辑插件',
                  style: AppStyles.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),

            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 插件名称
                      const Text('插件名称', style: AppStyles.labelStyle),
                      const SizedBox(height: AppStyles.spacingS),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: '请输入插件名称',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入插件名称';
                          }
                          if (value.trim().length > 50) {
                            return '插件名称不能超过50个字符';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppStyles.spacingM),

                      // 插件描述
                      const Text('插件描述', style: AppStyles.labelStyle),
                      const SizedBox(height: AppStyles.spacingS),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          hintText: '请输入插件的功能描述',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入插件描述';
                          }
                          if (value.trim().length > 200) {
                            return '插件描述不能超过200个字符';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppStyles.spacingM),

                      // DeepSeek提示词
                      const Text('DeepSeek 提示词', style: AppStyles.labelStyle),
                      const SizedBox(height: AppStyles.spacingS),
                      Container(
                        padding: const EdgeInsets.all(AppStyles.spacingS),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(
                            AppStyles.radiusS,
                          ),
                        ),
                        child: const Text(
                          '提示词将与用户的八字信息一起发送给DeepSeek AI，用于生成分析结果。\n\n'
                          '示例：\n'
                          '请根据八字信息分析此人的事业发展潜力，包括适合的行业、发展时机、需要注意的问题等。',
                          style: AppStyles.bodySmall,
                        ),
                      ),
                      const SizedBox(height: AppStyles.spacingS),
                      TextFormField(
                        controller: _promptController,
                        decoration: const InputDecoration(
                          hintText: '请输入DeepSeek提示词...',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 8,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入DeepSeek提示词';
                          }
                          if (value.trim().length < 10) {
                            return '提示词至少需要10个字符';
                          }
                          if (value.trim().length > 2000) {
                            return '提示词不能超过2000个字符';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppStyles.spacingM),

            // 按钮区域
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: AppStyles.spacingS),
                ElevatedButton(
                  onPressed: _isLoading ? null : _savePlugin,
                  style: AppStyles.primaryButtonStyle,
                  child:
                      _isLoading
                          ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: AppStyles.spacingS),
                              Text('保存中...'),
                            ],
                          )
                          : const Text('保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _savePlugin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now().toIso8601String();
      final plugin =
          widget.plugin?.copyWith(
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            prompt: _promptController.text.trim(),
            updateTime: now,
          ) ??
          CustomPlugin(
            id: DateTime.now().millisecondsSinceEpoch,
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            prompt: _promptController.text.trim(),
            createTime: now,
          );

      await widget.onSave(plugin);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.plugin == null
                  ? '插件"${plugin.name}"创建成功！'
                  : '插件"${plugin.name}"更新成功！',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

/// 插件运行器对话框
class _PluginRunnerDialog extends StatefulWidget {
  final CustomPlugin plugin;

  const _PluginRunnerDialog({required this.plugin});

  @override
  State<_PluginRunnerDialog> createState() => _PluginRunnerDialogState();
}

class _PluginRunnerDialogState extends State<_PluginRunnerDialog> {
  bool _isLoading = false;
  bool _hasResult = false;
  String _result = '';
  String? _error;
  BaziInfo? _selectedBazi;
  String? _dayMaster;
  bool _hasValidBazi = false;
  int _currentAge = 0;
  SavedBaziCase? _selectedCase; // 选中的八字案例
  bool _isLoadingCase = false; // 防止重复加载

  @override
  void initState() {
    super.initState();
    _loadBaziData();
  }

  Future<void> _loadBaziData() async {
    try {
      // 如果没有手动选择的八字，则从存储中获取当前八字
      if (_selectedBazi == null) {
        _selectedBazi = await StorageService.getCurrentBazi();
      }

      if (_selectedBazi != null) {
        // 计算当前年龄
        final birthDate = DateTime.parse(_selectedBazi!.birthDate);
        _currentAge = DateTime.now().year - birthDate.year;

        // 获取日主信息（通过API计算）
        final birthTime = _selectedBazi!.birthTime;
        final isMale = _selectedBazi!.gender == 'male';

        try {
          final apiResponse = await BaziApiService.calculateBazi(
            birthDate: birthDate,
            birthTime: birthTime,
            isMale: isMale,
          );
          _dayMaster = apiResponse.dayMaster;
          if (mounted) {
            setState(() {
              _hasValidBazi = true;
            });
          }
        } catch (e) {
          print('获取八字信息失败: $e');
          if (mounted) {
            setState(() {
              _hasValidBazi = false;
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _hasValidBazi = false;
          });
        }
      }
    } catch (e) {
      print('加载八字数据错误: $e');
      if (mounted) {
        setState(() {
          _hasValidBazi = false;
        });
      }
    }
  }

  Future<void> _runPlugin() async {
    if (!_hasValidBazi || _selectedBazi == null) {
      setState(() {
        _error = '请先选择或载入八字信息';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _hasResult = false;
    });

    try {
      // 调用八字API获取分析数据
      final baziResponse = await BaziApiService.calculateBazi(
        birthDate: DateTime.parse(_selectedBazi!.birthDate),
        birthTime: _selectedBazi!.birthTime,
        isMale: _selectedBazi!.gender == 'male',
      );

      // 获取API服务实例
      final apiService = await ApiServiceManager.getApiInstance();

      // 执行插件
      final result = await apiService.runCustomPlugin(
        widget.plugin,
        baziResponse,
      );

      setState(() {
        _result = result;
        _hasResult = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveToHistory() async {
    if (!_hasResult || _selectedBazi == null) return;

    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => SaveAnalysisDialog(
            functionName: widget.plugin.name,
            defaultNote: _selectedBazi?.name,
          ),
    );

    if (result != null && mounted) {
      try {
        final analysisHistory = AnalysisHistory(
          id: DateTime.now().millisecondsSinceEpoch,
          type: '自定义插件',
          result: _result,
          functionName: widget.plugin.name,
          createTime: DateTime.now().toIso8601String(),
          baziInfo: _selectedBazi,
          userNote: result.trim().isEmpty ? null : result.trim(),
        );

        await StorageService.saveAnalysisToHistoryWithAutoTag(analysisHistory);

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('分析结果已保存到历史记录'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('保存失败: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  /// 显示载入案例对话框
  Future<void> _showLoadCaseDialog() async {
    final savedCases = await StorageService.getSavedBaziCases();

    if (!mounted) return;

    if (savedCases.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('还没有保存的案例'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selectedCase = await showDialog<SavedBaziCase>(
      context: context,
      builder: (context) => _CaseSelectionDialog(allCases: savedCases),
    );

    if (selectedCase != null && mounted) {
      await _loadSelectedCase(selectedCase);
    }
  }

  /// 载入选中的案例
  Future<void> _loadSelectedCase(SavedBaziCase selectedCase) async {
    if (_isLoadingCase) return; // 防止重复加载
    
    _isLoadingCase = true;
    try {
      // 设置为选中的八字信息
      _selectedBazi = selectedCase.baziInfo;

      // 重新加载八字数据
      await _loadBaziData();

      if (mounted) {
        // 延迟显示消息，确保在Dialog关闭后显示
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已载入案例：${selectedCase.displayTitle}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        });
      }
    } catch (e) {
      print('载入案例失败: $e');
      if (mounted) {
        // 延迟显示错误消息
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('载入失败: $e'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.red,
              ),
            );
          }
        });
      }
    } finally {
      _isLoadingCase = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题栏
            Row(
              children: [
                Icon(Icons.play_arrow, color: AppColors.primary),
                const SizedBox(width: AppStyles.spacingS),
                Expanded(
                  child: Text(
                    '运行插件: ${widget.plugin.name}',
                    style: AppStyles.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),

            // 插件描述
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppStyles.spacingS),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(AppStyles.radiusS),
              ),
              child: Text(
                widget.plugin.description,
                style: AppStyles.bodySmall,
              ),
            ),
            const SizedBox(height: AppStyles.spacingM),

            // 八字信息区域
            _buildBaziInfoSection(),
            const SizedBox(height: AppStyles.spacingM),

            // 内容区域
            Expanded(child: _buildContent()),

            // 按钮区域
            const SizedBox(height: AppStyles.spacingM),
            if (_hasValidBazi && !_isLoading && !_hasResult) ...[
              // 运行插件按钮
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _runPlugin,
                  style: AppStyles.primaryButtonStyle,
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('运行插件'),
                ),
              ),
            ] else if (_hasResult && !_isLoading) ...[
              // 重新生成和保存按钮
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _runPlugin,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('重新生成'),
                    ),
                  ),
                  const SizedBox(width: AppStyles.spacingS),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveToHistory,
                      style: AppStyles.primaryButtonStyle,
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('保存'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppStyles.spacingM),
            Text('正在运行插件...'),
            SizedBox(height: AppStyles.spacingS),
            Text('这可能需要几秒钟时间', style: AppStyles.bodySmall),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error,
              size: 64,
              color: Colors.red.withValues(alpha: 0.6),
            ),
            const SizedBox(height: AppStyles.spacingM),
            const Text('运行插件时发生错误', style: AppStyles.titleSmall),
            const SizedBox(height: AppStyles.spacingS),
            Text(
              _error!,
              style: AppStyles.bodySmall.copyWith(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppStyles.spacingL),
            ElevatedButton.icon(
              onPressed: _runPlugin,
              style: AppStyles.primaryButtonStyle,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('重新尝试'),
            ),
          ],
        ),
      );
    }

    if (_hasResult) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppStyles.radiusS),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppStyles.spacingM),
          child: Text(_result, style: AppStyles.bodyMedium),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  /// 构建八字信息选择区域
  Widget _buildBaziInfoSection() {
    if (!_hasValidBazi || _selectedBazi == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppStyles.spacingM),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(AppStyles.radiusS),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.orange, size: 20),
                const SizedBox(width: AppStyles.spacingS),
                const Text(
                  '需要选择八字信息',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingS),
            const Text('运行插件前请先选择要分析的八字信息', style: AppStyles.bodySmall),
            const SizedBox(height: AppStyles.spacingM),
            BaziCaseSelector(
              selectedCase: _selectedCase,
              onCaseSelected: (case_) {
                setState(() {
                  _selectedCase = case_;
                });
                if (case_ != null) {
                  _loadSelectedCase(case_).catchError((error) {
                    print('载入八字案例时出错: $error');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('载入失败: $error'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  });
                }
              },
              hintText: '选择要分析的八字案例',
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyles.spacingM),
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: AppColors.primary, size: 20),
              const SizedBox(width: AppStyles.spacingS),
              const Text('当前八字信息', style: AppStyles.labelStyle),
              const Spacer(),
              TextButton.icon(
                onPressed: _showLoadCaseDialog,
                icon: const Icon(Icons.folder_open, size: 16),
                label: const Text('切换'),
                style: TextButton.styleFrom(textStyle: AppStyles.bodySmall),
              ),
            ],
          ),
          const SizedBox(height: AppStyles.spacingS),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '姓名：${_selectedBazi?.name ?? '未填写'}',
                      style: AppStyles.bodySmall,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '性别：${_selectedBazi?.gender == 'male' ? '男' : '女'}',
                      style: AppStyles.bodySmall,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text('年龄：$_currentAge岁', style: AppStyles.bodySmall),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '出生日期：${_selectedBazi?.birthDate ?? ''}',
                      style: AppStyles.bodySmall,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '出生时间：${_selectedBazi?.birthTime ?? ''}',
                      style: AppStyles.bodySmall,
                    ),
                    const SizedBox(height: AppStyles.spacingXS),
                    Text(
                      '日主：${_dayMaster ?? '未知'}',
                      style: AppStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 保存分析结果对话框
class _SaveAnalysisDialog extends StatefulWidget {
  final String functionName;
  final String? defaultNote;

  const _SaveAnalysisDialog({required this.functionName, this.defaultNote});

  @override
  State<_SaveAnalysisDialog> createState() => _SaveAnalysisDialogState();
}

class _SaveAnalysisDialogState extends State<_SaveAnalysisDialog> {
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.defaultNote != null) {
      _noteController.text = widget.defaultNote!;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusM),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppStyles.spacingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.save, color: AppColors.primary),
                const SizedBox(width: AppStyles.spacingS),
                const Text('保存分析结果', style: AppStyles.titleMedium),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppStyles.spacingM),

            Text(
              '分析功能：${widget.functionName}',
              style: AppStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppStyles.spacingM),

            const Text('请设置备注（可选）：', style: AppStyles.labelStyle),
            const SizedBox(height: AppStyles.spacingS),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: '例如：王海八字、李明事业分析等',
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppStyles.spacingM,
                  vertical: AppStyles.spacingS,
                ),
              ),
              maxLength: 50,
              onChanged: (value) => setState(() {}),
            ),
            const SizedBox(height: AppStyles.spacingS),

            Container(
              padding: const EdgeInsets.all(AppStyles.spacingS),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(AppStyles.radiusS),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('预览标题：', style: AppStyles.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    _getPreviewTitle(),
                    style: AppStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppStyles.spacingL),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: AppStyles.spacingS),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(_noteController.text);
                  },
                  style: AppStyles.primaryButtonStyle,
                  child: const Text('保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPreviewTitle() {
    final note = _noteController.text.trim();
    if (note.isEmpty) {
      return widget.functionName;
    }
    return '$note---${widget.functionName}';
  }
}

/// 案例选择对话框（增强版，包含搜索和标签过滤）
class _CaseSelectionDialog extends StatefulWidget {
  final List<SavedBaziCase> allCases;

  const _CaseSelectionDialog({required this.allCases});

  @override
  State<_CaseSelectionDialog> createState() => _CaseSelectionDialogState();
}

class _CaseSelectionDialogState extends State<_CaseSelectionDialog> {
  List<SavedBaziCase> _filteredCases = [];
  List<String> _availableTags = [];
  String? _selectedTag;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final tagManager = await StorageService.getTagManager();
    setState(() {
      _availableTags = tagManager.baziTags;
      _filteredCases = widget.allCases;
      _applyFilters();
    });
  }

  void _applyFilters() {
    final searchText = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredCases = widget.allCases.where((case_) {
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusL),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 450,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题
            Padding(
              padding: const EdgeInsets.all(AppStyles.spacingL),
              child: Row(
                children: [
                  const Icon(Icons.folder_open, color: AppColors.primary),
                  const SizedBox(width: AppStyles.spacingS),
                  const Text('选择要载入的案例', style: AppStyles.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            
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
            Expanded(
              child: _filteredCases.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppStyles.spacingL),
                      child: Center(
                        child: Text(
                          '没有找到匹配的案例',
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredCases.length,
                      itemBuilder: (context, index) {
                        final caseItem = _filteredCases[index];
                        return ListTile(
                          title: Text(caseItem.displayTitle),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${caseItem.baziInfo.name ?? '未命名'} (${caseItem.baziInfo.gender == 'male' ? '男' : '女'})',
                                style: AppStyles.bodySmall,
                              ),
                              Text(
                                '${caseItem.baziInfo.birthDate} ${caseItem.baziInfo.birthTime}',
                                style: AppStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (caseItem.baziInfo.tags != null && caseItem.baziInfo.tags!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 4,
                                  children: caseItem.baziInfo.tags!.map((tag) {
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
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              caseItem.baziInfo.name?.isNotEmpty == true
                                  ? caseItem.baziInfo.name![0]
                                  : '八',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          isThreeLine: true,
                          onTap: () => Navigator.of(context).pop(caseItem),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
