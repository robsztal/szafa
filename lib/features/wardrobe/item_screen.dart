import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/item_tags.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/lines_editor.dart';
import '../../shared/widgets/tag_group.dart';
import 'align_screen.dart';

/// Edycja rzeczy: linie na zdjęciu, tagi, nazwa, archiwum.
class ItemScreen extends ConsumerStatefulWidget {
  const ItemScreen({super.key, required this.item});

  final Item item;

  @override
  ConsumerState<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends ConsumerState<ItemScreen> {
  late final _name = TextEditingController(text: widget.item.name);
  late Set<Style> _styles = widget.item.styles;
  late Set<Season> _seasons = widget.item.seasons;
  late Set<ItemColor> _colors = widget.item.colors;
  late double? _top = widget.item.cropTop;
  late double? _bottom = widget.item.cropBottom;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _changed {
    final item = widget.item;
    return _name.text.trim() != (item.name ?? '') ||
        !setEquals(_styles, item.styles) ||
        !setEquals(_seasons, item.seasons) ||
        !setEquals(_colors, item.colors) ||
        _top != item.cropTop ||
        _bottom != item.cropBottom;
  }

  /// Wykonuje zapis i zamyka ekran; przy błędzie zostaje na miejscu.
  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _saving = true);
    try {
      await action();
      return true;
    } on Exception {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nie udało się zapisać. Spróbuj ponownie.'),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _save() async {
    final saved = await _run(
      () => ref
          .read(itemsRepositoryProvider)
          .update(
            widget.item.id,
            ItemTags(
              styles: _styles,
              seasons: _seasons,
              colors: _colors,
              name: _name.text,
            ),
            cropTop: _top,
            cropBottom: _bottom,
          ),
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  Future<void> _toggleArchived() async {
    final repository = ref.read(itemsRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final id = widget.item.id;
    final archive = !widget.item.archived;
    final done = await _run(
      () => repository.setArchived(id, archived: archive),
    );
    if (!done || !mounted) return;
    Navigator.of(context).pop();
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            archive ? 'Przeniesiono do archiwum' : 'Przywrócono do szafy',
          ),
          persist: false,
          action: SnackBarAction(
            label: 'Cofnij',
            onPressed: () => repository.setArchived(id, archived: !archive),
          ),
        ),
      );
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Odrzucić zmiany?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Edytuj dalej'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Odrzuć'),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final item = widget.item;
    final photo = ref.watch(imageStoreProvider).file(item.photoPath);
    final top = _top;
    final bottom = _bottom;
    const gap = BodyLines.minGap;
    final base = ref.watch(templateProvider).value;

    return PopScope(
      canPop: !_changed && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const CloseButton(),
                    const Spacer(),
                    if (base != null && item.cropTop != null)
                      IconButton(
                        tooltip: 'Dopasuj do sylwetki',
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (context) => AlignScreen(
                                    photoPath: item.photoPath,
                                    base: base,
                                  ),
                                ),
                              ),
                        icon: const Icon(Icons.accessibility_new),
                      ),
                    IconButton(
                      tooltip: item.archived
                          ? 'Przywróć do szafy'
                          : 'Przenieś do archiwum',
                      onPressed: _saving ? null : _toggleArchived,
                      icon: Icon(
                        item.archived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 440),
                        child: AspectRatio(
                          aspectRatio: poseAspectRatio,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: top == null || bottom == null
                                ? Image.file(
                                    photo,
                                    fit: BoxFit.cover,
                                    semanticLabel: 'Zdjęcie',
                                  )
                                : LinesEditor(
                                    photo: photo,
                                    lines: [
                                      EditorLine(
                                        'Od',
                                        top,
                                        (y) => setState(
                                          () =>
                                              _top = y.clamp(gap, bottom - gap),
                                        ),
                                      ),
                                      // Buty sięgają zawsze do końca kadru.
                                      if (!item.slots.contains(Slot.feet))
                                        EditorLine(
                                          'Do',
                                          bottom,
                                          (y) => setState(
                                            () => _bottom = y.clamp(
                                              top + gap,
                                              1 - gap,
                                            ),
                                          ),
                                        ),
                                    ],
                                    dimmed: [
                                      (0, top),
                                      if (bottom < 1) (bottom, 1),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    if (item.cropTop != null &&
                        item.slots.contains(Slot.bottom)) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Krótki dół? Ustaw „Do” na jego brzegu, a wysokie '
                        'buty będą widoczne w całości.',
                        style: AppTypography.body.copyWith(color: colors.muted),
                      ),
                    ],
                    const SizedBox(height: 24),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: false,
                      style: AppTypography.body.copyWith(color: colors.ink),
                      decoration: const InputDecoration(
                        labelText: 'Nazwa (opcjonalnie)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TagGroup(
                      title: 'Styl',
                      values: Style.values,
                      selected: _styles,
                      label: (style) => style.label,
                      onChanged: (value) => setState(() => _styles = value),
                    ),
                    const SizedBox(height: 24),
                    TagGroup(
                      title: 'Pora roku',
                      values: Season.values,
                      selected: _seasons,
                      label: (season) => season.label,
                      onChanged: (value) => setState(() => _seasons = value),
                    ),
                    const SizedBox(height: 24),
                    ColorGroup(
                      selected: _colors,
                      onChanged: (value) => setState(() => _colors = value),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _changed && !_saving ? _save : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Zapisz zmiany'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
