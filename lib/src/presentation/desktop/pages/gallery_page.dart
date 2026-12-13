import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';

/// Every shared component on one page, for comparing with the boards. Debug
/// builds only reach it by its path, `/gallery`.
class DeskGalleryPage extends StatefulWidget {
  const DeskGalleryPage({super.key});

  @override
  State<DeskGalleryPage> createState() => _DeskGalleryPageState();
}

class _DeskGalleryPageState extends State<DeskGalleryPage> {
  var _view = 0;
  var _on = true;
  var _level = 0.4;

  @override
  Widget build(BuildContext context) {
    const columns = [
      SongColumn(label: 'Album', width: 220),
      SongColumn(label: 'Genre', width: 110),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide,
        DeskMetrics.contentBottom,
      ),
      children: [
        DeskPageHeader(
          title: 'Components',
          actions: [
            const PillButton(
              label: 'Name',
              icon: DeskIcons.sort,
              onPressed: _no,
            ),
            const DeskSelect(label: 'All genres', onPressed: _no),
            const DeskChip(
              label: 'Downloaded',
              icon: DeskIcons.checkCircle,
              onPressed: _no,
            ),
            DeskSegmented(
              segments: const {0: 'Cards', 1: 'Rows'},
              value: _view,
              onChanged: (v) => setState(() => _view = v),
            ),
            const PillButton(
              label: 'Shuffle',
              icon: DeskIcons.shuffle,
              style: PillStyle.primary,
              onPressed: _no,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          spacing: 12,
          children: [
            Builder(
              builder: (context) => PillButton(
                label: 'Menu',
                onPressed: () => showDeskMenu(
                  context,
                  position: menuAnchorBelow(context),
                  entries: const [
                    DeskMenuHeader('Sort by'),
                    DeskMenuItem(label: 'Name', checked: true, onSelected: _no),
                    DeskMenuItem(
                      label: 'Date added',
                      checked: false,
                      onSelected: _no,
                    ),
                    DeskMenuDivider(),
                    DeskMenuItem(
                      label: 'Add to playlist',
                      icon: DeskIcons.plus,
                      children: [DeskMenuItem(label: 'Gym', onSelected: _no)],
                    ),
                  ],
                ),
              ),
            ),
            PillButton(
              label: 'Dialog',
              onPressed: () => confirmDesk(
                context,
                title: 'Delete “Gym”?',
                message:
                    'The playlist is removed from your server for every '
                    'device. Songs stay in your library.',
                confirmLabel: 'Delete',
                cancelLabel: 'Cancel',
              ),
            ),
            const PillButton(
              label: 'Delete',
              style: PillStyle.danger,
              onPressed: _no,
            ),
            const DeskBadge('FLAC'),
            const DeskBadge('3', accent: true),
            const KeyCap('Ctrl'),
            SizedBox(
              width: 160,
              child: DeskSlider(
                label: 'Level',
                value: _level,
                onChanged: (v) => setState(() => _level = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const DeskSectionHeader(
          title: 'Cards',
          actionLabel: 'See all',
          onAction: _no,
        ),
        const SizedBox(height: 12),
        const Row(
          spacing: 24,
          children: [
            SizedBox(
              width: 168,
              child: DeskMediaCard(
                title: 'Album title',
                subtitle: 'Artist',
                detail: '14 November 2026',
                onPressed: _no,
              ),
            ),
            SizedBox(
              width: 168,
              child: DeskMediaCard(
                title: 'Artist name',
                subtitle: 'Artist',
                circle: true,
                onPressed: _no,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const SongTableHeader(titleLabel: 'Title', columns: columns),
        SongTableColumns(
          columns: columns,
          child: Column(
            children: [
              for (final (index, title) in ['First', 'Second'].indexed)
                SongRow(
                  data: SongRowData(
                    number: '${index + 1}',
                    title: '$title song',
                    artist: 'Artist',
                    values: const ['Album', 'Genre'],
                    duration: '3:42',
                    favourite: index == 0,
                  ),
                  playing: index == 0,
                  selected: index == 1,
                  favouriteLabel: 'Favourite',
                  menuLabel: 'Options',
                  onPressed: _no,
                  onFavourite: _no,
                  onMenu: (_) {},
                ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        DeskSettingsGroup(
          label: 'Window',
          children: [
            const DeskSettingsRow(
              title: 'When I close the window',
              trailing: DeskSelect(
                label: 'Keep playing in tray',
                width: 210,
                onPressed: _no,
              ),
            ),
            DeskSettingsRow(
              title: 'Start minimised',
              subtitle: 'Rondo opens in the background.',
              trailing: DeskSwitch(
                value: _on,
                label: 'Start minimised',
                onChanged: (v) => setState(() => _on = v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

void _no() {}
