import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _offlineMode = false;
  bool _isLoading = false;
  bool _isTestingApi = false;
  String? _apiTestResult;
  Timer? _testTimer;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _testTimer?.cancel();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final settings = await StorageService.getAppSettings();

      if (!mounted) return;

      setState(() {
        _apiKeyController.text = settings['apiKey'] ?? '';
        _offlineMode = settings['offlineMode'] ?? false;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载设置失败: $error'),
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

  Future<void> _saveSettings() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final settings = {
        'apiKey': _apiKeyController.text.trim(),
        'offlineMode': _offlineMode,
      };

      await StorageService.saveAppSettings(settings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('设置保存成功'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存设置失败: $error'),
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

  Future<void> _debugApiStatus() async {
    setState(() {
      _isTestingApi = true;
      _apiTestResult = null;
    });

    try {
      // 检查SharedPreferences直接存储
      final prefs = await SharedPreferences.getInstance();
      final directApiKey = prefs.getString('apiKey');
      final directOfflineMode = prefs.getBool('offlineMode') ?? false;

      // 检查StorageService存储
      final settings = await StorageService.getAppSettings();
      final storageApiKey = settings['apiKey'] as String?;
      final storageOfflineMode = settings['offlineMode'] as bool? ?? false;

      // 检查当前输入框的值
      final currentInputKey = _apiKeyController.text.trim();

      final apiService = await ApiServiceManager.getApiInstance();
      final isUsingRealApi = await ApiServiceManager.isUsingRealApi();

      final debugInfo = '''
🔍 详细API配置调试信息：

📋 当前输入：
• 输入框API密钥: ${currentInputKey.isNotEmpty ? '${currentInputKey.substring(0, 8)}...' : '❌ 空'}
• 输入框密钥长度: ${currentInputKey.length} 字符
• 离线模式开关: ${_offlineMode ? '✅ 已启用' : '❌ 已禁用'}

💾 SharedPreferences直接存储：
• 直接API密钥: ${directApiKey != null ? '${directApiKey.substring(0, 8)}...' : '❌ 未设置'}
• 直接离线模式: ${directOfflineMode ? '✅ 已启用' : '❌ 已禁用'}

🗄️ StorageService存储：
• 存储API密钥: ${storageApiKey != null ? '${storageApiKey.substring(0, 8)}...' : '❌ 未设置'}
• 存储离线模式: ${storageOfflineMode ? '✅ 已启用' : '❌ 已禁用'}

🔧 服务状态：
• 当前服务: ${apiService.runtimeType}
• 使用真实API: ${isUsingRealApi ? '✅ 是' : '❌ 否'}
• 判断逻辑: ${!storageOfflineMode && storageApiKey != null && storageApiKey.trim().isNotEmpty ? '✅ 应该使用真实API' : '❌ 应该使用模拟API'}

💡 问题诊断：
${storageApiKey == null ? '❌ StorageService中没有API密钥 - 保存可能失败' : '✅ StorageService中有API密钥'}
${currentInputKey != storageApiKey ? '⚠️ 输入框与存储的密钥不一致' : '✅ 输入框与存储一致'}
${!isUsingRealApi ? '❌ 当前使用模拟API' : '✅ 当前使用真实API'}
''';

      setState(() {
        _apiTestResult = debugInfo;
      });
    } catch (error) {
      setState(() {
        _apiTestResult = '❌ 调试失败：$error';
      });
    } finally {
      setState(() {
        _isTestingApi = false;
      });
    }
  }

  Future<void> _testNetworkConnection() async {
    setState(() {
      _isTestingApi = true;
      _apiTestResult = null;
    });

    try {
      // 在Web环境中，直接测试API端点而不是根域名
      final apiService = DeepSeekApiService();
      apiService.setApiKey('test-key'); // 使用测试密钥

      // 尝试访问API端点来测试网络连接
      final response = await http
          .get(
            Uri.parse('https://api.deepseek.com/v1/models'),
            headers: {'Authorization': 'Bearer test-key'},
          )
          .timeout(const Duration(seconds: 10));

      // 任何响应都表示网络连接正常（包括401未授权）
      if (response.statusCode == 401) {
        setState(() {
          _apiTestResult =
              '✅ 网络连接正常！可以访问DeepSeek API服务器\n（收到401响应表示服务器可达，但需要有效的API密钥）';
        });
      } else if (response.statusCode == 200) {
        setState(() {
          _apiTestResult = '✅ 网络连接正常！DeepSeek API服务器响应正常';
        });
      } else {
        setState(() {
          _apiTestResult = '⚠️ 网络连接可能有问题，状态码：${response.statusCode}';
        });
      }
    } catch (error) {
      setState(() {
        final errorStr = error.toString();
        if (errorStr.contains('TimeoutException') ||
            errorStr.contains('timeout')) {
          _apiTestResult =
              '❌ 网络连接超时\n\n可能的解决方案：\n• 检查网络连接\n• 使用VPN或科学上网工具\n• 稍后重试';
        } else if (errorStr.contains('SocketException') ||
            errorStr.contains('Connection refused')) {
          _apiTestResult =
              '❌ 无法连接到DeepSeek服务器\n\n可能的解决方案：\n• 检查网络连接\n• 使用科学上网工具\n• 检查防火墙设置';
        } else if (errorStr.contains('HandshakeException')) {
          _apiTestResult = '❌ SSL连接失败\n\n可能的解决方案：\n• 检查系统时间是否正确\n• 检查网络安全设置';
        } else if (errorStr.contains('ClientException') ||
            errorStr.contains('CORS')) {
          _apiTestResult =
              '⚠️ 浏览器安全限制\n\n这是正常的浏览器安全机制。\n实际的API调用会通过不同的方式处理。\n\n建议：直接测试API密钥功能。';
        } else {
          _apiTestResult =
              '❌ 网络测试失败\n\n错误详情：${errorStr.length > 100 ? '${errorStr.substring(0, 100)}...' : errorStr}';
        }
      });
    } finally {
      setState(() {
        _isTestingApi = false;
      });
    }
  }

  Future<void> _testApiKey() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      if (mounted) {
        setState(() {
          _apiTestResult = '请先输入API密钥';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isTestingApi = true;
        _apiTestResult = null;
      });
    }

    try {
      // 设置超时保护（比API调用超时时间长一些）
      _testTimer?.cancel(); // 先取消之前的定时器
      _testTimer = Timer(const Duration(seconds: 35), () {
        if (mounted && _isTestingApi) {
          setState(() {
            _isTestingApi = false;
            _apiTestResult =
                'API测试超时（35秒）\n\n可能的原因：\n• 网络连接不稳定\n• 需要科学上网工具\n• DeepSeek服务器繁忙\n\n建议：稍后重试或启用离线模式';
          });
        }
      });

      // 创建临时API服务实例进行测试
      final apiService = DeepSeekApiService();
      apiService.setApiKey(apiKey);
      apiService.createNewConversation();

      // 先测试网络连接
      if (mounted) {
        setState(() {
          _apiTestResult = '正在测试网络连接...';
        });
      }

      final networkOk = await apiService.testNetworkConnection();
      if (!networkOk) {
        if (mounted) {
          setState(() {
            _apiTestResult = 'API测试失败：无法连接到DeepSeek服务器，请检查网络连接或API密钥';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _apiTestResult =
              '网络连接正常，正在测试API...\n\n正在发送测试请求到DeepSeek服务器\n请耐心等待（最多30秒）';
        });
      }

      // 发送简单的测试请求
      final testMessages = <Map<String, String>>[
        {'role': 'user', 'content': '你好，请简单回复'},
      ];

      final response = await apiService.testApiConnection(
        testMessages,
        maxTokens: 50,
      );

      // 取消超时定时器
      _testTimer?.cancel();

      if (mounted) {
        if (response.isNotEmpty) {
          setState(() {
            _apiTestResult =
                '✅ API测试成功！\n\n🔗 连接状态：正常\n🔑 API密钥：有效\n📡 服务器响应：正常\n\n响应内容：\n${response.length > 100 ? '${response.substring(0, 100)}...' : response}';
          });
        } else {
          setState(() {
            _apiTestResult = '❌ API测试失败：服务器响应为空\n\n请检查API密钥是否正确';
          });
        }
      }
    } catch (error) {
      String errorMessage = error.toString();

      if (errorMessage.contains('401') ||
          errorMessage.contains('Invalid API key')) {
        errorMessage = 'API密钥无效，请检查密钥是否正确';
      } else if (errorMessage.contains('403')) {
        errorMessage = 'API密钥权限不足或已过期';
      } else if (errorMessage.contains('429')) {
        errorMessage = 'API调用频率超限，请稍后重试';
      } else if (errorMessage.contains('TimeoutException') ||
          errorMessage.contains('timeout')) {
        errorMessage =
            'API调用超时（30秒）\n\n可能的原因：\n• 网络连接不稳定\n• 需要科学上网工具\n• DeepSeek服务器响应慢\n\n建议：\n• 检查网络连接\n• 使用VPN或科学上网工具\n• 稍后重试';
      } else if (errorMessage.contains('SocketException') ||
          errorMessage.contains('Connection refused')) {
        errorMessage = '无法连接到DeepSeek服务器\n\n可能需要科学上网工具访问';
      } else if (errorMessage.contains('HandshakeException')) {
        errorMessage = 'SSL连接失败，请检查网络设置';
      } else if (errorMessage.contains('FormatException')) {
        errorMessage = 'API响应格式错误';
      } else if (errorMessage.contains('ClientException') ||
          errorMessage.contains('CORS')) {
        errorMessage = '浏览器安全限制（CORS）\n这是正常现象，不影响实际功能使用';
      }

      if (mounted) {
        setState(() {
          _apiTestResult = 'API测试失败：$errorMessage';
        });
      }
    } finally {
      _testTimer?.cancel();
      if (mounted) {
        setState(() {
          _isTestingApi = false;
        });
      }
    }
  }

  Future<void> _clearAllData() async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('确认清空'),
            content: const Text('确定要清空所有数据吗？此操作不可撤销。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('确定'),
              ),
            ],
          ),
    );

    if (result == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        await StorageService.clearAllData();

        // 重置表单
        _apiKeyController.clear();
        setState(() {
          _offlineMode = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('数据清空成功'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('清空数据失败: $error'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 导出数据
  Future<void> _exportData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final file = await StorageService.exportDataToFile();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('数据已导出到: ${file.path}'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: '分享',
              onPressed: () {
                // 这里可以添加分享功能，比如使用 share_plus 包
                // Share.shareFiles([file.path], text: '八字助手数据备份');
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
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

  /// 导入数据
  Future<void> _importData() async {
    // 显示导入确认对话框
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('导入数据'),
        content: const Text(
          '导入数据将覆盖当前所有数据，建议先导出当前数据作为备份。\n\n'
          '目前需要手动将备份文件复制到应用文档目录，然后选择文件进行导入。\n\n'
          '确定要继续吗？'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('继续'),
          ),
        ],
      ),
    );

    if (result != true) return;

    // 显示文件名输入对话框
    final controller = TextEditingController();
    final fileName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择备份文件'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('请输入备份文件名（不含路径）：'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: '例如：bazism_backup_1234567890.json',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('导入'),
          ),
        ],
      ),
    );

    if (fileName == null || fileName.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      
      await StorageService.importDataFromFile(file);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('数据导入成功！请重启应用以刷新界面。'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // 重新加载设置
        await _loadSettings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导入失败: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Container(
        color: AppColors.background,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppStyles.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // API设置
              Container(
                decoration: AppStyles.cardDecoration,
                padding: const EdgeInsets.all(AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('API 设置', style: AppStyles.titleMedium),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text('DeepSeek API 密钥', style: AppStyles.labelStyle),
                    const SizedBox(height: AppStyles.spacingS),
                    TextField(
                      controller: _apiKeyController,
                      decoration: AppStyles.inputDecoration.copyWith(
                        hintText: '请输入您的 DeepSeek API 密钥',
                        suffixIcon: IconButton(
                          onPressed: () {
                            _apiKeyController.clear();
                            setState(() {
                              _apiTestResult = null;
                            });
                          },
                          icon: const Icon(Icons.clear),
                        ),
                      ),
                      obscureText: true,
                      maxLines: 1,
                      onChanged: (value) {
                        // 当API密钥改变时清除测试结果
                        if (_apiTestResult != null) {
                          setState(() {
                            _apiTestResult = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppStyles.spacingS),
                    Text(
                      '获取API密钥请访问：https://platform.deepseek.com',
                      style: AppStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    // 测试按钮区域
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                (_isTestingApi || _isLoading)
                                    ? null
                                    : _testNetworkConnection,
                            style: AppStyles.secondaryButtonStyle.copyWith(
                              backgroundColor: WidgetStateProperty.all(
                                AppColors.warning.withValues(alpha: 0.1),
                              ),
                              foregroundColor: WidgetStateProperty.all(
                                AppColors.warning,
                              ),
                            ),
                            child:
                                _isTestingApi
                                    ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Text('测试网络'),
                          ),
                        ),
                        const SizedBox(width: AppStyles.spacingS),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                (_isTestingApi ||
                                        _isLoading ||
                                        _apiKeyController.text.trim().isEmpty)
                                    ? null
                                    : _testApiKey,
                            style: AppStyles.secondaryButtonStyle,
                            child:
                                _isTestingApi
                                    ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Text('测试API'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppStyles.spacingS),
                    // 调试按钮
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _debugApiStatus,
                        style: AppStyles.secondaryButtonStyle.copyWith(
                          backgroundColor: WidgetStateProperty.all(
                            Colors.blue.withValues(alpha: 0.1),
                          ),
                          foregroundColor: WidgetStateProperty.all(Colors.blue),
                        ),
                        child: const Text('🔍 调试API状态'),
                      ),
                    ),
                    // 测试结果显示
                    if (_apiTestResult != null) ...[
                      const SizedBox(height: AppStyles.spacingM),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color:
                              _apiTestResult!.contains('成功')
                                  ? AppColors.success.withValues(alpha: 0.1)
                                  : AppColors.danger.withValues(alpha: 0.1),
                          border: Border.all(
                            color:
                                _apiTestResult!.contains('成功')
                                    ? AppColors.success
                                    : AppColors.danger,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppStyles.radiusM,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _apiTestResult!.contains('成功')
                                  ? Icons.check_circle
                                  : Icons.error,
                              color:
                                  _apiTestResult!.contains('成功')
                                      ? AppColors.success
                                      : AppColors.danger,
                              size: 20,
                            ),
                            const SizedBox(width: AppStyles.spacingS),
                            Expanded(
                              child: Text(
                                _apiTestResult!,
                                style: TextStyle(
                                  color:
                                      _apiTestResult!.contains('成功')
                                          ? AppColors.success
                                          : AppColors.danger,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    
                    // 保存按钮
                    const SizedBox(height: AppStyles.spacingL),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSettings,
                        style: AppStyles.primaryButtonStyle,
                        child:
                            _isLoading
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                                : const Text('保存设置'),
                      ),
                    ),
                    
                    const SizedBox(height: AppStyles.spacingL),
                    Row(
                      children: [
                        Switch(
                          value: _offlineMode,
                          onChanged: (value) {
                            setState(() {
                              _offlineMode = value;
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                        const SizedBox(width: AppStyles.spacingM),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('离线模式', style: AppStyles.labelStyle),
                              Text(
                                '启用后将使用模拟数据进行演示',
                                style: AppStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppStyles.spacingL),

              // 连接问题解决指南
              Container(
                decoration: AppStyles.cardDecoration,
                padding: const EdgeInsets.all(AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.help_outline, color: AppColors.primary),
                        SizedBox(width: AppStyles.spacingS),
                        Text('连接问题解决指南', style: AppStyles.titleMedium),
                      ],
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text(
                      '如果API测试失败，请尝试以下解决方案：',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingS),
                    _buildSolutionItem('1. 检查API密钥', '确保API密钥正确且有效'),
                    _buildSolutionItem(
                      '2. 网络连接测试显示CORS错误',
                      '这是浏览器的正常安全机制，不影响实际功能',
                    ),
                    _buildSolutionItem('3. 使用科学上网工具', 'DeepSeek API可能需要科学上网访问'),
                    _buildSolutionItem('4. 直接测试API密钥', '点击"测试API"按钮验证密钥是否有效'),
                    _buildSolutionItem('5. 稍后重试', '服务器可能暂时繁忙'),
                    const SizedBox(height: AppStyles.spacingS),
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingM),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppStyles.radiusS),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '💡 Web环境说明：',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '• 网络测试可能显示CORS错误，这是浏览器的正常安全机制',
                            style: AppStyles.bodySmall,
                          ),
                          Text(
                            '• 实际的API调用功能不受影响，可以正常使用',
                            style: AppStyles.bodySmall,
                          ),
                          Text(
                            '• 如果无法连接，可启用"离线模式"体验功能',
                            style: AppStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppStyles.spacingL),

              // 应用信息
              Container(
                decoration: AppStyles.cardDecoration,
                padding: const EdgeInsets.all(AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('应用信息', style: AppStyles.titleMedium),
                    const SizedBox(height: AppStyles.spacingM),
                    _buildInfoRow('应用名称', '八字助手'),
                    _buildInfoRow('版本号', '2.0.0'),
                    _buildInfoRow('开发者', '7tchat'),
                    _buildInfoRow('微信', 'chinaoldwang'),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text('说明', style: AppStyles.labelStyle),
                    const SizedBox(height: AppStyles.spacingS),
                    const Text(
                      '这是一个基于传统八字命理学的智能分析应用，提供专业的命理分析和人生指导建议。请前往Deepseek.com 官网申请API秘钥填入其中',
                      style: AppStyles.bodyMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppStyles.spacingL),

              // 数据管理
              Container(
                decoration: AppStyles.cardDecoration,
                padding: const EdgeInsets.all(AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('数据管理', style: AppStyles.titleMedium),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text(
                      '所有数据均存储在本地设备上，不会上传到服务器。更换手机时可以导出数据到新设备。',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingL),
                    
                    // 数据统计信息
                    FutureBuilder<Map<String, int>>(
                      future: StorageService.getExportDataStats(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          final stats = snapshot.data!;
                          return Container(
                            padding: const EdgeInsets.all(AppStyles.spacingM),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(AppStyles.radiusS),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('八字案例', style: AppStyles.bodyMedium),
                                    Text('${stats['savedCases']} 个', style: AppStyles.bodyMedium),
                                  ],
                                ),
                                const SizedBox(height: AppStyles.spacingXS),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('分析记录', style: AppStyles.bodyMedium),
                                    Text('${stats['analysisHistory']} 个', style: AppStyles.bodyMedium),
                                  ],
                                ),
                                const SizedBox(height: AppStyles.spacingXS),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('自定义插件', style: AppStyles.bodyMedium),
                                    Text('${stats['customPlugins']} 个', style: AppStyles.bodyMedium),
                                  ],
                                ),
                                const SizedBox(height: AppStyles.spacingXS),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('标签分类', style: AppStyles.bodyMedium),
                                    Text('${stats['tags']} 个', style: AppStyles.bodyMedium),
                                  ],
                                ),
                              ],
                            ),
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                    
                    const SizedBox(height: AppStyles.spacingL),
                    
                    // 导出数据按钮
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _exportData,
                        style: AppStyles.primaryButtonStyle,
                        icon: const Icon(Icons.file_download),
                        label: const Text('导出数据'),
                      ),
                    ),
                    
                    const SizedBox(height: AppStyles.spacingM),
                    
                    // 导入数据按钮
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _importData,
                        icon: const Icon(Icons.file_upload),
                        label: const Text('导入数据'),
                      ),
                    ),
                    
                    const SizedBox(height: AppStyles.spacingL),
                    
                    // 清空数据按钮
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _clearAllData,
                        style: AppStyles.dangerButtonStyle,
                        child: const Text('清空所有数据'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppStyles.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.spacingS),
      child: Row(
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

  Widget _buildSolutionItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppStyles.spacingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  description,
                  style: AppStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
