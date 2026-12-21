import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import 'section_label.dart';

/// Ekran z dużym nagłówkiem i pustym stanem.
class EmptyScreen extends StatelessWidget {
  const EmptyScreen({
    super.key,
    required this.title,
    required this.label,
    required this.message,
    this.leading,
  });

  final String title;
  final String label;
  final String message;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            if (leading != null) ...[
              // Wyrównuje ikonę przycisku (z marginesem 12) do nagłówka.
              Transform.translate(
                offset: const Offset(-12, 0),
                child: Align(alignment: Alignment.centerLeft, child: leading),
              ),
              const SizedBox(height: 16),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                style: AppTypography.title.copyWith(color: colors.ink),
              ),
            ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
