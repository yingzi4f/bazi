# APP图标和名称设置指南

## 已完成的配置

### 1. APP名称修改 ✅
- **Android**: 修改 `android/app/src/main/AndroidManifest.xml` 中的 `android:label="八字命盘"`
- **iOS**: 修改 `ios/Runner/Info.plist` 中的 `CFBundleDisplayName` 和 `CFBundleName` 为 "八字命盘"
- **pubspec.yaml**: 修改 `description` 为 "八字命盘 - 专业的八字算命应用"

### 2. 图标文件准备 ✅
- SVG源文件位置: `assets/icons/logo.svg`
- 图标设计: 512x512，橙色渐变背景，阴阳太极图案，"八字命盘"文字

## 需要手动完成的步骤

### 第一步：SVG转PNG
由于flutter_launcher_icons不支持SVG格式，需要将SVG转换为PNG：

1. **在线转换工具**:
   - 访问 https://convertio.co/svg-png/ 
   - 或 https://cloudconvert.com/svg-to-png
   - 上传 `assets/icons/logo.svg`
   - 设置输出尺寸为 1024x1024 (高分辨率)
   - 下载生成的PNG文件，保存为 `assets/icons/logo.png`

2. **设计软件方法**:
   - 使用Adobe Illustrator、Figma、Sketch等
   - 打开SVG文件，导出为PNG
   - 分辨率设置为1024x1024或512x512

### 第二步：配置flutter_launcher_icons
完成PNG转换后，修改 `pubspec.yaml`:

```yaml
flutter_launcher_icons:
  android: "ic_launcher"
  ios: true
  image_path: "assets/icons/logo.png"
  remove_alpha_ios: true
  background_color_ios: "#e67e22"
```

### 第三步：生成图标
运行以下命令生成所有平台的图标：

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

### 第四步：清理和重新构建
```bash
flutter clean
flutter pub get
flutter build apk  # Android
flutter build ios  # iOS (需要Mac环境)
```

## 手动图标替换方法（备选）

如果自动生成有问题，可以手动替换：

### Android图标位置:
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)

### iOS图标位置:
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` 目录下的各种尺寸PNG文件

## 图标尺寸要求

### Android:
- mdpi: 48x48
- hdpi: 72x72  
- xhdpi: 96x96
- xxhdpi: 144x144
- xxxhdpi: 192x192

### iOS:
- App Store: 1024x1024
- iPhone: 60x60@2x, 60x60@3x
- iPad: 76x76@1x, 76x76@2x
- Settings: 29x29@1x, 29x29@2x, 29x29@3x
- Spotlight: 40x40@1x, 40x40@2x, 40x40@3x

## 验证步骤

1. 构建应用后，检查设备上的图标是否正确显示
2. 确认应用名称显示为"八字命盘"
3. 测试不同设备和系统版本的兼容性

## 故障排除

如果图标没有更新：
1. 确保完全卸载旧版本应用
2. 清理Flutter缓存: `flutter clean`
3. 重新安装应用
4. 在某些Android设备上可能需要重启设备