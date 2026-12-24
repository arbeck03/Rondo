import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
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

/// "Rondo 1.3.0 is ready", above the pages until closed or updated.
class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final update = ref.watch(appUpdateProvider);
    final release = update.release;
    if (release == null) return const SizedBox.shrink();
    return SafeArea(
      bottom: false,
      top: false,
      child: NoticeBanner(
        icon: RondoIcons.download,
        title: update.phase == UpdatePhase.downloading
            ? s.downloadingVersion(release.version)
            : s.versionReady(release.version),
        actions: [
          if (!update.busy)
            (
              label: s.later,
              onTap: () => unawaited(
                ref.read(appUpdateProvider.notifier).dismiss(),
              ),
            ),
          (
            label: update.busy ? s.showIt : s.updateIt,
            onTap: () => unawaited(showAppUpdateSheet(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// `Update`: what's new in the announced version, and the button that
/// installs it.
class AppUpdateSheet extends ConsumerWidget {
  const AppUpdateSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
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
            release == null ? s.newestVersion : s.versionReady(release.version),
          ),
          if (release != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  update.error ??
                      switch (update.phase) {
                        UpdatePhase.downloading => s.downloadingUpdate(
                          '$percent',
                          release.sizeLabel,
                        ),
                        UpdatePhase.installing => s.installingUpdate,
                        _ => s.updateText(release.sizeLabel),
                      },
                  style: RondoText.body.copyWith(
                    fontSize: 15,
                    height: 1.5,
                    color: update.error == null ? p.muted : p.error,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final note in release.notes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 14,
                        children: [
                          RondoIcon(
                            RondoIcons.check,
                            size: 21,
                            color: p.muted,
                          ),
                          Expanded(
                            child: Text(
                              note,
                              style: RondoText.body.copyWith(
                                height: 1.4,
                                color: p.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (update.busy)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: ProgressLine(
                  value: update.phase == UpdatePhase.downloading
                      ? update.progress
                      : null,
                  height: 4,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: switch (update.phase) {
                UpdatePhase.downloading => SecondaryButton(
                  label: s.cancelDownload,
                  expand: true,
                  onPressed: updates.cancelDownload,
                ),
                UpdatePhase.installing => PrimaryButton(
                  label: s.installing,
                  busy: true,
                  onPressed: null,
                ),
                _ => ButtonPair(
                  first: SecondaryButton(
                    label: s.later,
                    expand: true,
                    onPressed: () {
                      unawaited(updates.dismiss());
                      Navigator.of(context).pop();
                    },
                  ),
                  second: PrimaryButton(
                    label: update.error == null ? s.updateNow : s.tryAgain,
                    onPressed: () => unawaited(updates.install()),
                  ),
                ),
              },
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// Whether this is the newest version, on the About page.
class AppUpdateSettings extends ConsumerWidget {
  const AppUpdateSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final update = ref.watch(appUpdateProvider);
    final release = update.release;
    final checking = update.phase == UpdatePhase.checking;
    void open() => unawaited(showAppUpdateSheet(context, ref));
    void check() => unawaited(ref.read(appUpdateProvider.notifier).check());
    return SheetRow(
      icon: release != null ? RondoIcons.download : RondoIcons.check,
      label: release != null
          ? update.busy
                ? s.updatingTo(release.version)
                : s.versionReady(release.version)
          : switch (update.phase) {
              UpdatePhase.checking => s.lookingForVersion,
              UpdatePhase.upToDate => s.newestVersion,
              _ => s.lookForVersion,
            },
      subtitle: release == null && update.error != null
          ? s.updateCheckFailed
          : null,
      onTap: release != null
          ? open
          : checking
          ? null
          : check,
      trailing: release != null
          ? SecondaryButton(
              label: update.busy ? s.showIt : s.updateIt,
              height: 48,
              onPressed: open,
            )
          : SecondaryButton(
              label: s.check,
              height: 48,
              onPressed: checking ? null : check,
            ),
    );
  }
}

class AppUpdateNotifySwitch extends ConsumerWidget {
  const AppUpdateNotifySwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return SettingsSwitch(
      title: s.tellNewVersions,
      subtitle: s.tellNewVersionsText,
      value: ref.watch(appUpdateProvider.select((u) => u.notify)),
      onChanged: (on) => unawaited(
        ref.read(appUpdateProvider.notifier).setNotify(notify: on),
      ),
    );
  }
}
