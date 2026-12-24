import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';

class AlbumCardMetrics {
  const AlbumCardMetrics._();

  static double maxWidth(DeviceType device) => width(device);

  static double width(DeviceType device) => 175;

  static double mainAxisSpacing(DeviceType device) => device.isMobile ? 16 : 24;

  static double crossAxisSpacing(DeviceType device) =>
      device.isMobile ? 16 : 28;

  static double carouselWidth(DeviceType device) => device.isMobile
      ? 140
      : device.isTabletLandscape
      ? 160
      : width(device);

  static double carouselSpacing(DeviceType device) => device.isMobile ? 14 : 20;

  /// Two lines of text under the cover, at the reader's size.
  static double carouselHeight(
    DeviceType device, [
    TextScaler text = TextScaler.noScaling,
  ]) {
    final width = carouselWidth(device);
    final lines = height(width) - width - AlbumView.coverTextSpacing;
    return height(width) - lines + lines * text.scale(14) / 14;
  }

  static double height(double width) =>
      width +
      AlbumView.coverTextSpacing +
      AlbumView.titleFontSize * AlbumView.lineHeight +
      AlbumView.subtitleFontSize * AlbumView.lineHeight;

  static SliverGridDelegate gridDelegate(DeviceType device) {
    final cardWidth = maxWidth(device);
    return SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: cardWidth,
      mainAxisSpacing: mainAxisSpacing(device),
      crossAxisSpacing: crossAxisSpacing(device),
      childAspectRatio: cardWidth / height(cardWidth),
    );
  }
}
