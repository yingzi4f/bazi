import 'package:flutter/material.dart';

class AppColors {
  // 主色调
  static const Color primary = Color(0xFF8B4513); // 深棕色
  static const Color primaryLight = Color(0xFFA0522D); // 浅棕色
  static const Color secondary = Color(0xFFF5F7FA); // 浅灰蓝色
  static const Color accent = Color(0xFF4CAF50); // 强调色
  
  // 文本颜色
  static const Color textPrimary = Color(0xFF333333); // 主文本
  static const Color textSecondary = Color(0xFF666666); // 次文本
  static const Color textLight = Color(0xFF999999); // 浅文本
  
  // 边框颜色
  static const Color border = Color(0xFFE0E0E0);
  
  // 状态颜色
  static const Color success = Color(0xFF28A745);
  static const Color warning = Color(0xFFFFC107);
  static const Color danger = Color(0xFFDC3545);
  
  // 五行颜色
  static const Color wuxingJin = Color(0xFFFFD700); // 金
  static const Color wuxingMu = Color(0xFF228B22); // 木
  static const Color wuxingShui = Color(0xFF4169E1); // 水
  static const Color wuxingHuo = Color(0xFFFF4500); // 火
  static const Color wuxingTu = Color(0xFF8B4513); // 土
  
  // 背景颜色
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color cardBackground = Colors.white;
  static const Color surfaceColor = Color(0xFFF9F9F9);

  // 五行颜色简化版（用于天干地支显示）
  static const Color wood = Color(0xFF228B22); // 木
  static const Color fire = Color(0xFFFF4500); // 火
  static const Color earth = Color(0xFF8B4513); // 土
  static const Color metal = Color(0xFFFFD700); // 金
  static const Color water = Color(0xFF4169E1); // 水

  /// 根据五行获取对应颜色
  static Color getWuxingColor(String wuxing) {
    switch (wuxing) {
      case '金':
        return wuxingJin;
      case '木':
        return wuxingMu;
      case '水':
        return wuxingShui;
      case '火':
        return wuxingHuo;
      case '土':
        return wuxingTu;
      default:
        return textPrimary;
    }
  }
}
