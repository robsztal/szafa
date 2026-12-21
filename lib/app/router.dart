import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/builder/builder_screen.dart';
import '../features/capture/capture_screen.dart';
import '../features/looks/looks_screen.dart';
import '../features/wardrobe/wardrobe_screen.dart';
import 'app_shell.dart';

abstract final class Routes {
  static const builder = '/kreator';
  static const wardrobe = '/szafa';
  static const looks = '/looki';
  static const capture = '/aparat';

  /// Przekazane jako `extra` do [capture] zaczyna od nowego zdjęcia bazowego.
  static const retakeBase = 'baza';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.builder,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        // Kolejność gałęzi odpowiada zakładkom w AppShell.
        branches: [
          _tab(Routes.builder, const BuilderScreen()),
          _tab(Routes.wardrobe, const WardrobeScreen()),
          _tab(Routes.looks, const LooksScreen()),
        ],
      ),
      // Aparat otwiera się na pełnym ekranie, nad tab barem.
      GoRoute(
        path: Routes.capture,
        pageBuilder: (context, state) => MaterialPage(
          fullscreenDialog: true,
          child: CaptureScreen(retakeBase: state.extra == Routes.retakeBase),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);
