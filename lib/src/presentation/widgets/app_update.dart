import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/core/update/update_platform.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Opens the update sheet. With [install] the download starts at once.
Future<void> showAppUpdateSheet(
  BuildContext context,
  WidgetRef ref, {
  bool install = false,
}) {
  final updates = ref.read(appUpdateProvider.notifier);
  unawaited(install ? updates.install() : updates.seen());
  return showRondoSheet<void>(
    context,
    builder: (_) => const AppUpdateSheet(),
  );
}

/// Runs the update check for the signed-in app around [child], and opens the
/// sheet when the "new version" notification was tapped.
class AppUpdateHost extends ConsumerStatefulWidget {
  const AppUpdateHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppUpdateHost> createState() => _AppUpdateHostState();
}

class _AppUpdateHostState extends ConsumerState<AppUpdateHost> {
  late final AppLifecycleListener _lifecycle;
  var _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    final updates = ref.read(appUpdateProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(updates.resumed()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(updates.start(onLaunch: (l) => unawaited(_launch(l))));
      }
    });
  }

  Future<void> _launch(UpdateLaunch launch) async {
    final updates = ref.read(appUpdateProvider.notifier);
    await updates.check();
    if (!mounted || ref.read(appUpdateProvider).release == null) return;
    final install = launch == UpdateLaunch.install;
    if (_sheetOpen) {
      if (install) await updates.install();
      return;
    }
    _sheetOpen = true;
    await showAppUpdateSheet(context, ref, install: install);
    _sheetOpen = false;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Rondo 1.3.0 is available", above the pages until closed or updated.
class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final release = update.release;
    if (release == null) return const SizedBox.shrink();
    return SafeArea(
      bottom: false,
      child: NoticeBanner(
        icon: Icons.system_update_rounded,
        message: update.phase == UpdatePhase.downloading
            ? 'Downloading Rondo ${release.version}'
            : 'Rondo ${release.version} is available',
        actions: [
          if (!update.busy)
            (
              label: 'Later',
              onTap: () => unawaited(
                ref.read(appUpdateProvider.notifier).dismiss(),
              ),
            ),
          (
            label: update.busy ? 'Show' : 'Update',
            onTap: () => unawaited(showAppUpdateSheet(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// What's new in the announced version, and the button that installs it.
class AppUpdateSheet extends ConsumerWidget {
  const AppUpdateSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final update = ref.watch(appUpdateProvider);
    final updates = ref.read(appUpdateProvider.notifier);
    final release = update.release;
    final percent = (update.progress * 100).round();
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(
            release == null
                ? 'Rondo is up to date'
                : 'Rondo ${release.version} is available',
          ),
          if (release != null && release.notes.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: Text(
                  release.notes.map((note) => '• $note').join('\n'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    color: p.text,
                  ),
                ),
              ),
            ),
          if (release != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  update.error ??
                      switch (update.phase) {
                        UpdatePhase.downloading =>
                          'Downloading: $percent % of ${release.sizeLabel}',
                        UpdatePhase.installing =>
                          'Installing. Rondo closes to finish the update.',
                        _ =>
                          '${release.sizeLabel} to download. Music stops '
                              'while the update installs.',
                      },
                  style: RondoText.caption.copyWith(
                    color: update.error == null ? p.muted : p.error,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            if (update.busy)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: ProgressLine(
                  value: update.phase == UpdatePhase.downloading
                      ? update.progress
                      : null,
                  height: 4,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: switch (update.phase) {
                UpdatePhase.downloading => SecondaryButton(
                  label: 'Cancel download',
                  expand: true,
                  onPressed: updates.cancelDownload,
                ),
                UpdatePhase.installing => const PrimaryButton(
                  label: 'Installing',
                  busy: true,
                  onPressed: null,
                ),
                _ => PrimaryButton(
                  label: update.error == null ? 'Update' : 'Try again',
                  onPressed: () => unawaited(updates.install()),
                ),
              },
            ),
          ] else
            const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// The updates part of Settings › About.
class AppUpdateSettings extends ConsumerWidget {
  const AppUpdateSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final updates = ref.read(appUpdateProvider.notifier);
    final release = update.release;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: release != null
              ? PrimaryButton(
                  label: update.busy
                      ? 'Updating to Rondo ${release.version}'
                      : 'Update to Rondo ${release.version}',
                  onPressed: () => unawaited(showAppUpdateSheet(context, ref)),
                )
              : SecondaryButton(
                  label: switch (update.phase) {
                    UpdatePhase.checking => 'Checking for updates',
                    UpdatePhase.upToDate => 'Rondo is up to date',
                    _ => 'Check for updates',
                  },
                  expand: true,
                  onPressed: update.phase == UpdatePhase.checking
                      ? null
                      : () => unawaited(updates.check()),
                ),
        ),
        if (release == null && update.error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: Text(
              update.error!,
              textAlign: TextAlign.center,
              style: RondoText.caption.copyWith(
                color: AppPalette.from(context).error,
                height: 1.5,
              ),
            ),
          ),
        SettingsSwitch(
          title: 'Notify about new versions',
          subtitle: 'Rondo looks for one every 15 minutes or so',
          value: update.notify,
          onChanged: (value) => unawaited(updates.setNotify(notify: value)),
        ),
      ],
    );
  }
}
