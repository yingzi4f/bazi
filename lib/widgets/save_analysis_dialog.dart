import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

/// 保存分析结果对话框
class SaveAnalysisDialog extends StatefulWidget {
  final String functionName;
  final String? defaultNote;

  const SaveAnalysisDialog({
    super.key,
    required this.functionName,
    this.defaultNote,
  });

  @override
  State<SaveAnalysisDialog> createState() => _SaveAnalysisDialogState();
}

class _SaveAnalysisDialogState extends State<SaveAnalysisDialog> {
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
