import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';

class PlaylistPickerSheet extends ConsumerWidget {
  const PlaylistPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final data = ref.watch(playlistsProvider);
    final formKey = GlobalKey<FormState>();

    final listed = data.valueOrNull?.items;
    final List<LibraryItem> playlists =
        listed ?? ref.watch(knownPlaylistsProvider);

    if (data.isLoading && playlists.isEmpty) {
      return _shell(
        context,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: TextLinesShimmer(
            count: 2,
            lineHeight: 28,
            alignment: CrossAxisAlignment.stretch,
          ),
        ),
      );
    }

    return _shell(
      context,
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Add to playlist',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              HoverIconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                iconSize: 24,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Form(
            key: formKey,
            child: DropdownButtonFormField<LibraryItem>(
              onSaved: (value) => Navigator.of(context).pop(value),
              hint: const Text(
                'Select a playlist',
                style: TextStyle(fontSize: 14),
              ),
              onChanged: (_) {},
              items: playlists
                  .where((p) => !p.readOnly)
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.name),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 36),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: AppColors.from(context).onPrimaryFill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                    }
                  },
                  child: const Text('Add to playlist'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shell(BuildContext context, {required Widget child}) => Container(
    decoration: BoxDecoration(
      color: AppColors.from(context).sheet,
      borderRadius: BorderRadius.zero,
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: child,
        ),
      ),
    ),
  );
}

Future<LibraryItem?> showPlaylistPicker(BuildContext context) {
  return showModalBottomSheet<LibraryItem>(
    backgroundColor: AppColors.from(context).sheetAlt,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => dismissOnEscape(context, const PlaylistPickerSheet()),
  );
}
