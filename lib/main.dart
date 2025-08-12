import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/storage_service.dart';
import 'screens/main_screen.dart';
import 'constants/app_colors.dart';
import 'constants/app_styles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化应用数据
  await StorageService.initDefaultData();
  
  runApp(const BaziApp());
}

class BaziApp extends StatelessWidget {
  const BaziApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '八字算命',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      locale: const Locale('zh', 'CN'),
      theme: ThemeData(
        primarySwatch: MaterialColor(
          AppColors.primary.hashCode,
          <int, Color>{
            50: AppColors.primary.withValues(alpha: 0.1),
            100: AppColors.primary.withValues(alpha: 0.2),
            200: AppColors.primary.withValues(alpha: 0.3),
            300: AppColors.primary.withValues(alpha: 0.4),
            400: AppColors.primary.withValues(alpha: 0.5),
            500: AppColors.primary,
            600: AppColors.primary.withValues(alpha: 0.7),
            700: AppColors.primary.withValues(alpha: 0.8),
            800: AppColors.primary.withValues(alpha: 0.9),
            900: AppColors.primary.withValues(alpha: 1.0),
          },
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.primaryLight,
          surface: AppColors.cardBackground,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppStyles.primaryButtonStyle,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusM),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
        fontFamily: 'PingFang SC',
        textTheme: const TextTheme(
          headlineLarge: AppStyles.titleLarge,
          headlineMedium: AppStyles.titleMedium,
          headlineSmall: AppStyles.titleSmall,
          bodyLarge: AppStyles.bodyLarge,
          bodyMedium: AppStyles.bodyMedium,
          bodySmall: AppStyles.bodySmall,
          labelLarge: AppStyles.labelStyle,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
