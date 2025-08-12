import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

class WorkshopScreen extends StatelessWidget {
  const WorkshopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('创作工坊'),
        automaticallyImplyLeading: false,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.create,
              size: 80,
              color: AppColors.primary,
            ),
            SizedBox(height: AppStyles.spacingL),
            Text(
              '创作工坊开发中...',
              style: AppStyles.titleMedium,
            ),
            SizedBox(height: AppStyles.spacingS),
            Text(
              '敬请期待',
              style: AppStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
