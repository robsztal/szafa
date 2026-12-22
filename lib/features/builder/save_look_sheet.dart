import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/providers.dart';
import 'builder_state.dart';

/// Nazwa i zapis looku. Zwraca true po zapisaniu.
Future<bool?> showSaveLookSheet(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.of(context).background,
      builder: (context) => const _SaveLookSheet(),
    );

class _SaveLookSheet extends ConsumerStatefulWidget {
  const _SaveLookSheet();

  @override
  ConsumerState<_SaveLookSheet> createState() => _SaveLookSheetState();
}

class _SaveLookSheetState extends ConsumerState<_SaveLookSheet> {
  late final _edited = ref.read(builderProvider).look?.outfit;
  late final _name = TextEditingController(text: _edited?.name);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save({String? id}) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(outfitsRepositoryProvider)
          .save(
            id: id,
            name: _name.text,
            items: ref
                .read(wornProvider)
                .map((slot, item) => MapEntry(slot, item.id)),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final edited = _edited;
    const size = Size.fromHeight(52);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              autocorrect: false,
              style: AppTypography.body.copyWith(color: colors.ink),
              decoration: const InputDecoration(
                labelText: 'Nazwa looku (opcjonalnie)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
              ),
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    'Nie udało się zapisać. Spróbuj ponownie.',
                    style: AppTypography.body.copyWith(color: colors.ink),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (edited != null) ...[
              FilledButton(
                onPressed: _saving ? null : () => _save(id: edited.id),
                style: FilledButton.styleFrom(minimumSize: size),
                child: const Text('Zapisz zmiany'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _saving ? null : _save,
                style: OutlinedButton.styleFrom(minimumSize: size),
                child: const Text('Zapisz jako nowy'),
              ),
            ] else
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(minimumSize: size),
                child: const Text('Zapisz'),
              ),
          ],
        ),
      ),
    );
  }
}
