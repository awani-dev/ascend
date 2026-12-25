import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Picks one of the 114 surahs, also by typing its name or number.
class SurahMenu extends ConsumerWidget {
  const new({
    required this.surahs,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<Surah> surahs;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return DropdownMenu<int>(
      label: Text(context.l10n.surah),
      expandedInsets: EdgeInsets.zero,
      menuHeight: 320,
      enableFilter: true,
      requestFocusOnTap: true,
      initialSelection: value,
      dropdownMenuEntries: [
        for (final surah in surahs)
          DropdownMenuEntry(
            value: surah.number,
            label: format.digits('${surah.number}. ${surah.name(context)}'),
          ),
      ],
      onSelected: (surah) {
        if (surah != null) onChanged(surah);
      },
    );
  }
}
