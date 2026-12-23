import 'dart:async';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every reading with its place. A tap goes on in it.
Future<void> showReadings(BuildContext context) async {
  final goesOn = await _show<bool>(context, const _ReadingList());
  if ((goesOn ?? false) && context.mounted) continueReading(context);
}

Future<T?> _show<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        // The keyboard must not cover the name.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: child,
          ),
        ),
      ),
    );

class _ReadingList extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final readings = ref.watch(readingsProvider).value;
    final order = ref.watch(verseOrderProvider).value;
    final counts = ref.watch(readCountsProvider).value ?? const {};
    if (readings == null || order == null) return const SizedBox(height: 200);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.readings, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          l10n.readingsHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final reading in readings.all)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              tileColor: colors.surfaceContainerHigh,
              selected: reading.id == readings.current.id,
              selectedTileColor: colors.secondaryContainer,
              selectedColor: colors.onSecondaryContainer,
              title: Text(reading.nameIn(context)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    [
                      placeName(context, format, order.surahs, reading.place),
                      format.percent((counts[reading.id] ?? 0) / order.total),
                    ].join(' · '),
                  ),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: (counts[reading.id] ?? 0) / order.total,
                      minHeight: 4 * ref.progressThickness,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: colors.outlineVariant,
                    ),
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: l10n.editReading,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => unawaited(
                  _show<void>(
                    context,
                    _ReadingForm(order: order, edits: reading),
                  ),
                ),
              ),
              onTap: () async {
                await ref.read(readingsProvider.notifier).choose(reading.id);
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
          ),
        const SizedBox(height: 4),
        FilledButton.tonalIcon(
          onPressed: () =>
              unawaited(_show<void>(context, _ReadingForm(order: order))),
          icon: const Icon(Icons.add_outlined),
          label: Text(l10n.newReading),
        ),
      ],
    );
  }
}

/// Name and place of a new reading, or of the one it [edits].
class _ReadingForm extends ConsumerStatefulWidget {
  const new({required this.order, this.edits});

  final VerseOrder order;
  final Reading? edits;

  @override
  ConsumerState<_ReadingForm> createState() => _ReadingFormState();
}

class _ReadingFormState extends ConsumerState<_ReadingForm> {
  late final _name = TextEditingController(text: widget.edits?.name);
  late AyahRef _at = widget.edits?.place ?? (surah: 1, ayah: 1);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final readings = ref.read(readingsProvider.notifier);
    final typed = _name.text.trim();
    // Without a name it keeps the one it has.
    final name = typed.isEmpty
        ? widget.edits?.name ?? context.l10n.newReading
        : typed;
    switch (widget.edits) {
      case null:
        await readings.add(name, _at);
      case Reading(last: null) && final reading:
        await readings.save(reading.copyWith(name: name, start: _at));
      case final reading:
        await readings.save(reading.copyWith(name: name, last: _at));
    }
    navigator.pop();
  }

  Future<void> _delete(Reading reading) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteReading),
        content: Text(l10n.deleteReadingHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteReading),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;
    await ref.read(readingsProvider.notifier).delete(reading.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final surahs = widget.order.surahs;
    final edits = widget.edits;
    final isOnly = ref.watch(readingsProvider).value?.all.length == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          edits == null ? l10n.newReading : l10n.editReading,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.readingName,
            hintText: edits?.nameIn(context) ?? l10n.readingNameHint,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          edits?.last == null ? l10n.startsAt : l10n.lastVerseRead,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        DropdownMenu<int>(
          label: Text(l10n.surah),
          expandedInsets: EdgeInsets.zero,
          menuHeight: 320,
          enableFilter: true,
          requestFocusOnTap: true,
          initialSelection: _at.surah,
          dropdownMenuEntries: [
            for (final surah in surahs)
              DropdownMenuEntry(
                value: surah.number,
                label: format.digits('${surah.number}. ${surah.name(context)}'),
              ),
          ],
          onSelected: (surah) {
            if (surah != null) setState(() => _at = (surah: surah, ayah: 1));
          },
        ),
        const SizedBox(height: 8),
        SliderTile(
          label: l10n.verse,
          value: _at.ayah.toDouble(),
          format: (v) => format.digits(v.round()),
          min: 1,
          max: surahs[_at.surah - 1].ayahCount.toDouble(),
          defaultValue: 1,
          onChanged: (v) =>
              setState(() => _at = (surah: _at.surah, ayah: v.round())),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => unawaited(_save()),
          child: Text(l10n.save),
        ),
        if (edits != null && !isOnly)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: () => unawaited(_delete(edits)),
            child: Text(l10n.deleteReading),
          ),
      ],
    );
  }
}
