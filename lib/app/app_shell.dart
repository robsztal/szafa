import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_typography.dart';

/// Rama aplikacji: treść aktywnej zakładki i dolny tab bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    Widget tab(int index, String label, IconData icon) => Expanded(
      child: _TabItem(
        label: label,
        icon: icon,
        selected: shell.currentIndex == index,
        // Ponowne dotknięcie aktywnej zakładki wraca na jej początek.
        onTap: () =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Row(
                children: [
                  tab(0, 'Kreator', Icons.layers_outlined),
                  tab(1, 'Szafa', Icons.grid_view_outlined),
                  const Expanded(child: _CaptureButton()),
                  tab(2, 'Looki', Icons.bookmark_border),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = selected ? colors.ink : colors.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: selected ? 16 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              maxLines: 1,
              style: AppTypography.label.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: IconButton.filled(
        tooltip: 'Dodaj ubranie',
        onPressed: () => context.push(Routes.capture),
        style: IconButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          fixedSize: const Size.square(52),
        ),
        icon: const Icon(Icons.add, size: 26),
      ),
    );
  }
}
