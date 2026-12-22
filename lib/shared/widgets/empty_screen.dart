import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import 'screen_title.dart';
import 'section_label.dart';

/// Ekran z dużym nagłówkiem i pustym stanem.
class EmptyScreen extends StatelessWidget {
  const EmptyScreen({
    super.key,
    required this.title,
    required this.label,
    required this.message,
    this.action,
  });

  final String title;
  final String label;
  final String message;

  /// Przycisk pod opisem.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            ScreenTitle(title),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(label),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: AppTypography.body.copyWith(color: colors.ink),
                  ),
                  if (action case final action?) ...[
                    const SizedBox(height: 16),
                    action,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
