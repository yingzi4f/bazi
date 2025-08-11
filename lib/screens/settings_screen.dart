import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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
    setState(() {
      _isLoading = true;
    });

    try {
      final settings = await StorageService.getAppSettings();
      setState(() {
        _apiKeyController.text = settings['apiKey'] ?? '';
        _offlineMode = settings['offlineMode'] ?? false;
      });
    } catch (error) {
      print('加载设置失败: $error');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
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
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testNetworkConnection() async {
    setState(() {
      _isTestingApi = true;
      _apiTestResult = null;
    });

    try {
      // 先测试基本网络连接
      final response = await http.get(
        Uri.parse('https://api.deepseek.com'),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 404 || response.statusCode == 200) {
        setState(() {
          _apiTestResult = '网络连接正常，可以访问DeepSeek服务器';
        });
      } else {
        setState(() {
          _apiTestResult = '网络连接异常，状态码：${response.statusCode}';
        });
      }
    } catch (error) {
      setState(() {
        if (error.toString().contains('TimeoutException')) {
          _apiTestResult = '网络连接超时，可能需要VPN或检查网络设置';
        } else if (error.toString().contains('SocketException')) {
          _apiTestResult = '网络连接失败：无法连接到DeepSeek服务器，请检查网络连接或防火墙设置';
        } else if (error.toString().contains('HandshakeException')) {
          _apiTestResult = 'SSL连接失败：无法建立安全连接，请检查网络设置';
        } else if (error.toString().contains('ClientException')) {
          _apiTestResult = '客户端错误：请检查应用权限设置';
        } else {
          _apiTestResult = '无法连接到DeepSeek服务器：${error.toString()}';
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
      // 设置超时保护
      _testTimer = Timer(const Duration(seconds: 12), () {
        if (mounted && _isTestingApi) {
          setState(() {
            _isTestingApi = false;
            _apiTestResult = 'API测试超时，请检查网络连接';
          });
        }
      });

      // 创建临时API服务实例进行测试
      final apiService = DeepSeekApiService();
      apiService.setApiKey(apiKey);
      apiService.createNewConversation();

      // 发送简单的测试请求
      final testMessages = <Map<String, String>>[
        {'role': 'user', 'content': '你好'}
      ];

      final response = await apiService.testApiConnection(testMessages, maxTokens: 20);

      // 取消超时定时器
      _testTimer?.cancel();

      if (mounted) {
        if (response.isNotEmpty) {
          setState(() {
            _apiTestResult = 'API测试成功！连接正常\n响应：${response.length > 50 ? response.substring(0, 50) + '...' : response}';
          });
        } else {
          setState(() {
            _apiTestResult = 'API测试失败：响应为空';
          });
        }
      }
    } catch (error) {
      print('API测试错误: $error');
      String errorMessage = error.toString();

      if (errorMessage.contains('401') || errorMessage.contains('Invalid API key')) {
        errorMessage = 'API密钥无效，请检查密钥是否正确';
      } else if (errorMessage.contains('403')) {
        errorMessage = 'API密钥权限不足或已过期';
      } else if (errorMessage.contains('429')) {
        errorMessage = 'API调用频率超限，请稍后重试';
      } else if (errorMessage.contains('TimeoutException') || errorMessage.contains('timeout')) {
        errorMessage = '网络超时（15秒），可能是网络连接不稳定\n建议：\n1. 检查网络连接\n2. 使用VPN或更换网络\n3. 稍后重试';
      } else if (errorMessage.contains('SocketException') || errorMessage.contains('Connection refused')) {
        errorMessage = '无法连接到DeepSeek服务器\n可能需要科学上网工具';
      } else if (errorMessage.contains('HandshakeException')) {
        errorMessage = 'SSL连接失败，请检查网络设置';
      } else if (errorMessage.contains('FormatException')) {
        errorMessage = 'API响应格式错误';
      } else if (errorMessage.contains('ClientException')) {
        errorMessage = '客户端错误，请检查网络权限设置';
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
      builder: (context) => AlertDialog(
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
                    const Text(
                      'API 设置',
                      style: AppStyles.titleMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text(
                      'DeepSeek API 密钥',
                      style: AppStyles.labelStyle,
                    ),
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
                            onPressed: (_isTestingApi || _isLoading) 
                                ? null 
                                : _testNetworkConnection,
                            style: AppStyles.secondaryButtonStyle.copyWith(
                              backgroundColor: WidgetStateProperty.all(AppColors.warning.withValues(alpha: 0.1)),
                              foregroundColor: WidgetStateProperty.all(AppColors.warning),
                            ),
                            child: _isTestingApi
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('测试网络'),
                          ),
                        ),
                        const SizedBox(width: AppStyles.spacingS),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: (_isTestingApi || _isLoading || _apiKeyController.text.trim().isEmpty) 
                                ? null 
                                : _testApiKey,
                            style: AppStyles.secondaryButtonStyle,
                            child: _isTestingApi
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('测试API'),
                          ),
                        ),
                      ],
                    ),
                    // 测试结果显示
                    if (_apiTestResult != null) ...[
                      const SizedBox(height: AppStyles.spacingM),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppStyles.spacingM),
                        decoration: BoxDecoration(
                          color: _apiTestResult!.contains('成功') 
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.danger.withValues(alpha: 0.1),
                          border: Border.all(
                            color: _apiTestResult!.contains('成功') 
                                ? AppColors.success 
                                : AppColors.danger,
                          ),
                          borderRadius: BorderRadius.circular(AppStyles.radiusM),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _apiTestResult!.contains('成功') 
                                  ? Icons.check_circle 
                                  : Icons.error,
                              color: _apiTestResult!.contains('成功') 
                                  ? AppColors.success 
                                  : AppColors.danger,
                              size: 20,
                            ),
                            const SizedBox(width: AppStyles.spacingS),
                            Expanded(
                              child: Text(
                                _apiTestResult!,
                                style: TextStyle(
                                  color: _apiTestResult!.contains('成功') 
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
                              Text(
                                '离线模式',
                                style: AppStyles.labelStyle,
                              ),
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

              // 应用信息
              Container(
                decoration: AppStyles.cardDecoration,
                padding: const EdgeInsets.all(AppStyles.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '应用信息',
                      style: AppStyles.titleMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    _buildInfoRow('应用名称', '八字算命'),
                    _buildInfoRow('版本号', '1.0.0'),
                    _buildInfoRow('开发者', 'Flutter Team'),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text(
                      '说明',
                      style: AppStyles.labelStyle,
                    ),
                    const SizedBox(height: AppStyles.spacingS),
                    const Text(
                      '这是一个基于传统八字命理学的智能分析应用，提供专业的命理分析和人生指导建议。',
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
                    const Text(
                      '数据管理',
                      style: AppStyles.titleMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingM),
                    const Text(
                      '所有数据均存储在本地设备上，不会上传到服务器。',
                      style: AppStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppStyles.spacingL),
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

              const SizedBox(height: AppStyles.spacingL),

              // 保存按钮
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveSettings,
                  style: AppStyles.primaryButtonStyle,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('保存设置'),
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
