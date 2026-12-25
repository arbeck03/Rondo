import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/presentation/widgets/artist_avatar_card.dart';

void main() {
  Finder artistPlaceholder() => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == Images.artist,
  );

  Future<void> pumpCard(WidgetTester tester, ImageProvider? image) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArtistAvatarCard(name: 'Nobody', size: 120, image: image),
          ),
        ),
      );

  testWidgets('an artist without a picture gets the grey artist tile', (
    tester,
  ) async {
    await pumpCard(tester, null);

    expect(artistPlaceholder(), findsOneWidget);
  });

  testWidgets('a picture the app turns down, such as the server star, gives '
      'way to the grey artist tile', (tester) async {
    // Not a picture: decoding fails as a refused server placeholder does.
    final refused = MemoryImage(Uint8List.fromList([1, 2, 3, 4]));
    await pumpCard(tester, refused);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(artistPlaceholder(), findsOneWidget);
  });
}
