import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/backup.dart';
import '../../data/providers.dart';
import '../../shared/counts.dart';
import '../../shared/widgets/screen_title.dart';
import '../../shared/widgets/section_label.dart';
import '../builder/builder_state.dart';
import 'backup_files.dart';

void openBackupScreen(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (context) => const BackupScreen()));

/// Skrót na pustych ekranach, na przykład po zmianie telefonu.
class RestoreBackupButton extends StatelessWidget {
  const RestoreBackupButton({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => openBackupScreen(context),
    child: const Text('Mam kopię zapasową'),
  );
}

/// Zapis całej szafy do pliku i przywracanie jej z pliku.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// Opis trwającej pracy; w tym czasie nie da się wyjść z ekranu.
  String? _working;
  String? _message;

  Future<void> _run(String failure, Future<String?> Function() work) async {
    setState(() => _message = null);
    String? message;
    try {
      message = await work();
    } on BackupException catch (error) {
      message = error.problem.message;
    } on Exception catch (error) {
      debugPrint('Kopia zapasowa: $error');
      message = failure;
    }
    if (!mounted) return;
    setState(() {
      _working = null;
      _message = message;
    });
  }

  Future<void> _save(BuildContext button) => _run(
    'Nie udało się zapisać kopii. Sprawdź, czy telefon ma wolne miejsce.',
    () async {
      setState(() => _working = 'Przygotowuję kopię…');
      final box = button.findRenderObject()! as RenderBox;
      final origin = box.localToGlobal(Offset.zero) & box.size;
      final service = ref.read(backupProvider);
      final backup = await service.create();
      try {
        final shared = await ref
            .read(backupFilesProvider)
            .share(backup, origin);
        return shared ? 'Kopia gotowa.' : null;
      } finally {
        await service.discard(backup);
      }
    },
  );

  Future<void> _restore() => _run(
    'Nie udało się przywrócić kopii. Sprawdź, czy telefon ma wolne miejsce.',
    () async {
      // Od razu, żeby drugie stuknięcie nie otworzyło kolejnego okna.
      setState(() => _working = 'Sprawdzam kopię…');
      final files = ref.read(backupFilesProvider);
      final path = await files.pick();
      if (path == null) return null;
      final service = ref.read(backupProvider);
      final OpenedBackup backup;
      try {
        backup = await service.open(path);
      } finally {
        await files.discardPicked(path);
      }
      try {
        if (!mounted) return null;
        setState(() => _working = null);
        if (!await _confirm(backup) || !mounted) return null;
        setState(() => _working = 'Przywracam szafę…');
        await service.restore(backup);
        ref
          ..invalidate(builderProvider)
          ..invalidate(analyzeMissingProvider);
        return 'Przywrócono: ${_content(backup)}.';
      } finally {
        await backup.close();
      }
    },
  );

  static String _content(OpenedBackup backup) =>
      '${itemCount(backup.itemCount)}, ${lookCount(backup.lookCount)}';

  Future<bool> _confirm(OpenedBackup backup) async {
    final items = await ref.read(itemsProvider.future);
    final archived = await ref.read(archivedItemsProvider.future);
    final looks = await ref.read(looksProvider.future);
    final template = await ref.read(templateProvider.future);
    if (!mounted) return false;
    final current = items.length + archived.length;
    final day = backup.createdAt;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Przywrócić tę kopię?'),
        content: Text(
          'Kopia z ${day.day}.${day.month.toString().padLeft(2, '0')}.'
          '${day.year}: ${_content(backup)}.'
          '${current == 0 && looks.isEmpty && template == null ? '' : '\n\n'
                    'Zastąpi wszystko, co masz teraz w aplikacji '
                    '(${itemCount(current)}, ${lookCount(looks.length)}). '
                    'Tego nie da się cofnąć.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Przywróć'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final body = AppTypography.body.copyWith(color: colors.ink);
    final idle = _working == null;
    // Bez słuchacza strumień stoi, a [_confirm] czeka na jego wartość.
    ref.watch(looksProvider);
    final hasContent =
        ref.watch(templateProvider).value != null ||
        (ref.watch(itemsProvider).value ?? const []).isNotEmpty ||
        (ref.watch(archivedItemsProvider).value ?? const []).isNotEmpty;
    const buttonSize = Size.fromHeight(52);

    return PopScope(
      canPop: idle,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Transform.translate(
                  offset: const Offset(-12, 0),
                  child: BackButton(
                    onPressed: idle ? () => Navigator.of(context).pop() : null,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const ScreenTitle('Kopia zapasowa'),
              const SizedBox(height: 32),
              const SectionLabel('Zapisz'),
              const SizedBox(height: 12),
              Text(
                'Cała szafa w jednym pliku: ubrania, looki i zdjęcia. Zapisz '
                'go poza telefonem, na przykład w iCloud Drive. Są w nim '
                'zdjęcia Twojej sylwetki, więc uważaj, komu go wysyłasz.',
                style: body,
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (button) => FilledButton(
                  onPressed: idle && hasContent ? () => _save(button) : null,
                  style: FilledButton.styleFrom(minimumSize: buttonSize),
                  child: const Text('Zapisz kopię'),
                ),
              ),
              const SizedBox(height: 40),
              const SectionLabel('Przywróć'),
              const SizedBox(height: 12),
              Text(
                'Wskaż plik kopii. Zastąpi on obecną zawartość aplikacji.',
                style: body,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: idle ? _restore : null,
                style: OutlinedButton.styleFrom(minimumSize: buttonSize),
                child: const Text('Przywróć z pliku'),
              ),
              const SizedBox(height: 24),
              if (_working ?? _message case final status?)
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      if (!idle) ...[
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(child: Text(status, style: body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
