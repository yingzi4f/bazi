import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/bazi_info.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/bazi_api_service.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  BaziInfo? _baziInfo;
  BaziResult? _baziResult;
  bool _isLoading = true;
  String? _errorMessage;
  String _briefAnalysis = '';
  List<String> _dayunAnalyses = [];
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _loadBaziData();
  }

  Future<void> _loadBaziData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // 从存储中获取八字信息
      _baziInfo = await StorageService.getCurrentBazi();
      if (_baziInfo == null) {
        throw Exception('未找到八字信息');
      }

      // 解析日期和时间
      final birthDate = DateTime.parse(_baziInfo!.birthDate);
      final birthTime = _baziInfo!.birthTime;
      final isMale = _baziInfo!.gender == 'male';

      print('开始调用八字API...');
      print('出生日期: ${_baziInfo!.birthDate}');
      print('出生时间: $birthTime');
      print('性别: ${isMale ? '男' : '女'}');

      // 调用API获取八字数据
      final apiResponse = await BaziApiService.calculateBazi(
        birthDate: birthDate,
        birthTime: birthTime,
        isMale: isMale,
      );

      // 转换为BaziResult
      final baziData = apiResponse.toBaziData();
      final dayunData = apiResponse.toDayunDataList();

      _baziResult = BaziResult(
        baziData: baziData,
        dayunData: dayunData,
        dayMaster: apiResponse.dayMaster,
      );

      print('=== API八字计算结果 ===');
      print('八字: ${baziData.yearPillar.pillar} ${baziData.monthPillar.pillar} ${baziData.dayPillar.pillar} ${baziData.hourPillar.pillar}');
      print('日主: ${apiResponse.dayMaster}');
      print('阴历日期: ${apiResponse.lunarDate}');
      print('大运数量: ${dayunData.length}');

      setState(() {
        _isLoading = false;
      });

      // 开始AI分析
      _startAIAnalysis(apiResponse);

    } catch (e) {
      print('加载八字数据错误: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = '加载八字数据失败: $e';
      });
    }
  }

  Future<void> _startAIAnalysis(BaziApiResponse apiResponse) async {
    if (_baziResult == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final apiService = await ApiServiceManager.getApiInstance();
      
      // 获取八字简评
      _briefAnalysis = await apiService.getBaziAnalysis(apiResponse);

      // 获取大运分析
      final dayunAnalysis = await apiService.getDayunAnalysis(apiResponse);
      _dayunAnalyses = [dayunAnalysis]; // 现在返回单个分析而不是列表

    } catch (e) {
      print('AI分析错误: $e');
      _briefAnalysis = 'AI分析暂不可用';
      _dayunAnalyses = [];
    }

    setState(() {
      _isAnalyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('八字分析结果'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppStyles.backgroundGradient,
        ),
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
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: AppStyles.spacingM),
            Text('正在计算八字...', style: AppStyles.bodyLarge),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: AppStyles.spacingM),
            Text(
              _errorMessage!,
              style: AppStyles.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppStyles.spacingL),
            ElevatedButton(
              onPressed: _loadBaziData,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    if (_baziResult == null) {
      return const Center(
        child: Text('未找到八字数据', style: AppStyles.bodyLarge),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppStyles.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 阴历日期显示
          _buildLunarDateHeader(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 完整八字表格（包含主星、天干、地支、藏干、副星）
          _buildCompleteBaziTable(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 八字简评
          _buildBriefAnalysis(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 大运表格
          _buildDayunTable(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 大运分析
          _buildDayunAnalysis(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 流年表格
          _buildLiuNianTable(),
          const SizedBox(height: AppStyles.spacingL),
          
          // 保存案例按钮
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildLunarDateHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppStyles.spacingM),
      decoration: AppStyles.cardDecoration,
      child: Column(
        children: [
          Text(
            _baziResult!.baziData.lunarDate,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppStyles.spacingS),
          Text(
            '${_baziInfo?.name ?? '未命名'} ${_baziInfo?.gender == 'male' ? '男' : '女'}',
            style: AppStyles.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteBaziTable() {
    final pillars = _baziResult!.baziData.pillars;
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
                decoration: const BoxDecoration(color: AppColors.backgroundLight),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '日期',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...columnLabels.map((label) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ).toList(),
                ],
              ),
              // 主星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '主星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.mainStar,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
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
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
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
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children: pillar.hiddenStems.map((stem) => 
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Text(
                              stem,
                              style: TextStyle(
                                color: _getTianGanColor(stem),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ).toList(),
                      ),
                    ),
                  ).toList(),
                ],
              ),
              // 副星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '副星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children: pillar.hiddenStars.map((star) => 
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Text(
                              star,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ).toList(),
                      ),
                    ),
                  ).toList(),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBriefAnalysis() {
    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.psychology, color: Colors.white),
                SizedBox(width: AppStyles.spacingS),
                Text(
                  '八字简评',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: _isAnalyzing
                ? const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: AppStyles.spacingS),
                      Text('AI正在分析中...'),
                    ],
                  )
                : Text(
                    _briefAnalysis.isEmpty ? '暂无分析内容' : _briefAnalysis,
                    style: AppStyles.bodyMedium,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayunTable() {
    final dayunData = _baziResult!.dayunData.take(12).toList(); // 显示前12步大运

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
                  '大运排盘',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              border: TableBorder.all(color: AppColors.border),
              columns: const [
                DataColumn(label: Text('大运')),
                DataColumn(label: Text('年龄')),
                DataColumn(label: Text('天干')),
                DataColumn(label: Text('地支')),
              ],
              rows: dayunData.map((dayun) => DataRow(
                cells: [
                  DataCell(Text(dayun.pillar)),
                  DataCell(Text(dayun.ageRange)),
                  DataCell(Text(
                    dayun.tianGan,
                    style: TextStyle(
                      color: _getTianGanColor(dayun.tianGan),
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                  DataCell(Text(
                    dayun.diZhi,
                    style: TextStyle(
                      color: _getDiZhiColor(dayun.diZhi),
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                ],
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
              // 主星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '主星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        pillar.mainStar,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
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
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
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
                  ).toList(),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCangGanTable() {
    final pillars = _baziResult!.baziData.pillars;
    const columnLabels = ['年柱', '月柱', '日柱', '时柱'];

    // 计算最大藏干数量以确定需要多少行
    int maxHiddenStems = 0;
    for (final pillar in pillars) {
      if (pillar.hiddenStems.length > maxHiddenStems) {
        maxHiddenStems = pillar.hiddenStems.length;
      }
    }

    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  '藏干详解',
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
                decoration: const BoxDecoration(color: AppColors.backgroundLight),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...columnLabels.map((label) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ).toList(),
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
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children: pillar.hiddenStems.map((stem) => 
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Text(
                              stem,
                              style: TextStyle(
                                color: _getTianGanColor(stem),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ).toList(),
                      ),
                    ),
                  ).toList(),
                ],
              ),
              // 副星行
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppStyles.spacingS),
                    child: const Text(
                      '副星',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...pillars.map((pillar) => 
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingS),
                      child: Column(
                        children: pillar.hiddenStars.map((star) => 
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Text(
                              star,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ).toList(),
                      ),
                    ),
                  ).toList(),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBriefAnalysis() {
    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.psychology, color: Colors.white),
                SizedBox(width: AppStyles.spacingS),
                Text(
                  '八字简评',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            child: _isAnalyzing
                ? const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: AppStyles.spacingS),
                      Text('AI正在分析中...'),
                    ],
                  )
                : Text(
                    _briefAnalysis.isEmpty ? '暂无分析内容' : _briefAnalysis,
                    style: AppStyles.bodyMedium,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayunTable() {
    final dayunData = _baziResult!.dayunData.take(12).toList(); // 显示前12步大运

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
                  '大运排盘',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              border: TableBorder.all(color: AppColors.border),
              columns: const [
                DataColumn(label: Text('大运')),
                DataColumn(label: Text('年龄')),
                DataColumn(label: Text('天干')),
                DataColumn(label: Text('地支')),
              ],
              rows: dayunData.map((dayun) => DataRow(
                cells: [
                  DataCell(Text(dayun.pillar)),
                  DataCell(Text(dayun.ageRange)),
                  DataCell(Text(
                    dayun.tianGan,
                    style: TextStyle(
                      color: _getTianGanColor(dayun.tianGan),
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                  DataCell(Text(
                    dayun.diZhi,
                    style: TextStyle(
                      color: _getDiZhiColor(dayun.diZhi),
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                ],
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayunAnalysis() {
    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.timeline, color: Colors.white),
                const SizedBox(width: AppStyles.spacingS),
                const Text(
                  '大运分析',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_isAnalyzing)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
              ],
            ),
          ),
          if (_dayunAnalyses.isEmpty && !_isAnalyzing)
            const Padding(
              padding: EdgeInsets.all(AppStyles.spacingM),
              child: Text('暂无大运分析内容'),
            )
          else
            ...(_dayunAnalyses.asMap().entries.map((entry) {
              final index = entry.key;
              final analysis = entry.value;
              final dayun = _baziResult!.dayunData[index];
              
              return ExpansionTile(
                title: Text('${dayun.pillar} (${dayun.ageRange})'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppStyles.spacingM),
                    child: Text(analysis, style: AppStyles.bodyMedium),
                  ),
                ],
              );
            }).toList()),
        ],
      ),
    );
  }

  Widget _buildLiuNianTable() {
    // 生成未来10年的流年数据
    final currentYear = DateTime.now().year;
    final liuNianData = List.generate(10, (index) {
      final year = currentYear + index;
      final ganzhi = _calculateYearGanZhi(year);
      return LiuNianData(
        year: year,
        ganzhi: ganzhi,
        wuxing: '',
        shishen: '',
      );
    });

    return Container(
      decoration: AppStyles.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppStyles.spacingM),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppStyles.radiusM),
                topRight: Radius.circular(AppStyles.radiusM),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  '流年预览',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              border: TableBorder.all(color: AppColors.border),
              columns: const [
                DataColumn(label: Text('年份')),
                DataColumn(label: Text('干支')),
              ],
              rows: liuNianData.map((liunian) => DataRow(
                cells: [
                  DataCell(Text(liunian.year.toString())),
                  DataCell(Text(liunian.ganzhi)),
                ],
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // TODO: 实现保存案例功能
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('保存功能将在后续版本中实现')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: AppStyles.spacingM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
          ),
        ),
        child: const Text(
          '保存案例',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Color _getTianGanColor(String tianGan) {
    final ganColors = {
      '甲': AppColors.wood, '乙': AppColors.wood,
      '丙': AppColors.fire, '丁': AppColors.fire,
      '戊': AppColors.earth, '己': AppColors.earth,
      '庚': AppColors.metal, '辛': AppColors.metal,
      '壬': AppColors.water, '癸': AppColors.water,
    };
    return ganColors[tianGan] ?? AppColors.textPrimary;
  }

  Color _getDiZhiColor(String diZhi) {
    final zhiColors = {
      '寅': AppColors.wood, '卯': AppColors.wood,
      '巳': AppColors.fire, '午': AppColors.fire,
      '辰': AppColors.earth, '戌': AppColors.earth, '丑': AppColors.earth, '未': AppColors.earth,
      '申': AppColors.metal, '酉': AppColors.metal,
      '亥': AppColors.water, '子': AppColors.water,
    };
    return zhiColors[diZhi] ?? AppColors.textPrimary;
  }

  String _calculateYearGanZhi(int year) {
    const tianGan = ['庚', '辛', '壬', '癸', '甲', '乙', '丙', '丁', '戊', '己'];
    const diZhi = ['申', '酉', '戌', '亥', '子', '丑', '寅', '卯', '辰', '巳', '午', '未'];
    
    final ganIndex = (year - 4) % 10;
    final zhiIndex = (year - 4) % 12;
    
    return '${tianGan[ganIndex]}${diZhi[zhiIndex]}';
  }
}