# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个Flutter开发的八字算命应用，提供八字输入、分析、历史记录等功能。应用使用中文界面，主要面向中文用户。

## 常用开发命令

### 依赖管理
```bash
flutter pub get                    # 安装依赖
flutter pub upgrade                # 升级依赖
flutter pub outdated               # 检查过时的依赖
```

### 代码生成
```bash
flutter packages pub run build_runner build              # 生成代码（如JSON序列化）
flutter packages pub run build_runner build --delete-conflicting-outputs  # 强制重新生成
flutter packages pub run build_runner watch             # 监听文件变化自动生成
```

### 代码检查和格式化
```bash
flutter analyze                    # 静态代码分析
flutter format lib/                # 格式化代码
```

### 测试
```bash
flutter test                       # 运行单元测试
flutter test test/widget_test.dart # 运行特定测试文件
```

### 构建和运行
```bash
flutter run                        # 运行调试版本
flutter run --release             # 运行发布版本
flutter build apk                 # 构建Android APK
flutter build appbundle           # 构建Android App Bundle
flutter build ios                 # 构建iOS应用
```

## 代码架构

### 目录结构
- `lib/main.dart` - 应用入口，配置主题和国际化
- `lib/screens/` - 页面组件
  - `main_screen.dart` - 主界面，包含底部导航
  - `bazi_input_screen.dart` - 八字输入页面
  - `assistant_screen.dart` - 辅助功能页面
  - `workshop_screen.dart` - 创作工坊页面
  - `history_screen.dart` - 历史记录页面
  - `result_screen.dart` - 结果展示页面
  - `settings_screen.dart` - 设置页面
- `lib/services/` - 业务逻辑服务
  - `bazi_api_service.dart` - 八字API调用服务
  - `storage_service.dart` - 本地存储服务
  - `api_service.dart` - 通用API服务
  - `shishen_calculator.dart` - 十神计算服务
  - `deepseek_prompts.dart` - AI分析提示词
- `lib/models/` - 数据模型
  - `bazi_info.dart` - 八字相关数据模型
- `lib/constants/` - 常量定义
  - `app_colors.dart` - 应用颜色定义
  - `app_styles.dart` - 应用样式定义

### 关键架构特点

1. **主界面结构**: 使用`BottomNavigationBar`和`IndexedStack`实现四个主要功能页面切换

2. **数据模型**: 使用`json_annotation`和`json_serializable`实现JSON序列化
   - `BaziInfo` - 用户输入的基本信息
   - `BaziData` - 完整的八字分析数据
   - `BaziPillar` - 单个八字柱（年月日时）
   - `DayunData` - 大运数据
   - `AnalysisHistory` - 分析历史记录

3. **八字计算**: 通过第三方API (`https://bzapi2.iwzbz.com/getbasebz7.php`) 获取准确的八字计算结果

4. **本地存储**: 使用`SharedPreferences`保存用户数据和历史记录

5. **主题系统**: 统一的颜色和样式管理，支持中文字体配置

6. **国际化**: 配置了中文本地化支持

### JSON代码生成

项目使用`json_serializable`进行JSON序列化代码生成。当修改模型类时，需要运行代码生成命令更新`.g.dart`文件。

### API集成

应用依赖外部八字计算API，需要网络连接。API响应包含八字四柱、十神、藏干、大运等完整信息。

### 状态管理

目前使用基础的`StatefulWidget`管理状态。应用使用`provider`包，但具体使用情况需要进一步查看各页面实现。