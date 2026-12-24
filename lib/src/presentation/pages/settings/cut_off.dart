import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// Says that everything but the server is cut off, with the way back.
class CutOffNotice extends ConsumerWidget {
  const CutOffNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    if (!ref.watch(onlyMyServerProvider)) return const SizedBox.shrink();
    return NoticeBanner(
      icon: RondoIcons.lock,
      title: s.everythingCut,
      actions: [
        (
          label: s.switchBackOn,
          onTap: () => ref
              .read(appSettingsProvider.notifier)
              .setEnabled(AppSetting.onlyMyServer, value: false),
        ),
      ],
    );
  }
}
