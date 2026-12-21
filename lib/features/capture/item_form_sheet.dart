import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/providers.dart';
import '../../domain/item_draft.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/section_label.dart';
import '../../shared/widgets/tag_chip.dart';

/// Pokazuje formularz tagów. Zwraca true, gdy rzecz została zapisana.
Future<bool> showItemFormSheet(
  BuildContext context, {
  required String photoPath,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Przypadkowe przeciągnięcie nie może skasować wybranych tagów.
    isDismissible: false,
    enableDrag: false,
    backgroundColor: AppColors.of(context).background,
    builder: (context) => ItemFormSheet(photoPath: photoPath),
  );
  return saved ?? false;
}

class ItemFormSheet extends ConsumerStatefulWidget {
  const ItemFormSheet({super.key, required this.photoPath});

  final String photoPath;

  @override
  ConsumerState<ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends ConsumerState<ItemFormSheet> {
  final _slots = <Slot>{};
  final _styles = <Style>{};
  final _seasons = <Season>{};
  final _colors = <ItemColor>{};
  final _name = TextEditingController();
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(itemsRepositoryProvider)
          .add(
            ItemDraft(
              slots: _slots,
              styles: _styles,
              seasons: _seasons,
              colors: _colors,
              name: _name.text,
            ),
            photoPath: widget.photoPath,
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

  Widget _group<T>(
    String title,
    List<T> values,
    Set<T> selected,
    String Function(T) label, {
    Color Function(T)? swatch,
  }) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(title),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in values)
              TagChip(
                label: label(value),
                swatch: swatch?.call(value),
                selected: selected.contains(value),
                onTap: () => setState(() {
                  if (!selected.remove(value)) selected.add(value);
                }),
              ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            File(widget.photoPath),
                            width: 108,
                            height: 144,
                            cacheWidth: 432,
                            fit: BoxFit.cover,
                            semanticLabel: 'Przycięte zdjęcie',
                          ),
                        ),
                        const Spacer(),
                        CloseButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(false),
                        ),
                      ],
                    ),
                    _group(
                      'Część garderoby',
                      Slot.values,
                      _slots,
                      (slot) => slot.numberedLabel,
                    ),
                    _group('Styl', Style.values, _styles, (s) => s.label),
                    _group(
                      'Pora roku',
                      Season.values,
                      _seasons,
                      (s) => s.label,
                    ),
                    _group(
                      'Kolor',
                      ItemColor.values,
                      _colors,
                      (c) => c.label,
                      swatch: (c) => c.swatch,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTypography.body.copyWith(color: colors.ink),
                      decoration: const InputDecoration(
                        labelText: 'Nazwa (opcjonalnie)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                children: [
                  if (_failed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          'Nie udało się zapisać. Sprawdź wolne miejsce '
                          'i spróbuj ponownie.',
                          style: AppTypography.body.copyWith(color: colors.ink),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _slots.isEmpty || _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(
                        _saving
                            ? 'Zapisuję…'
                            : _slots.isEmpty
                            ? 'Wybierz część garderoby'
                            : 'Dodaj do szafy',
                      ),
                    ),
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
