import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/themes/app_palette.dart';
import 'package:jplayer/src/presentation/themes/rondo_text.dart';

export 'app_colors.dart';
export 'app_palette.dart';
export 'rondo_text.dart';

abstract class Themes {
  static const tooltipDelay = Duration(milliseconds: 350);

  static const tooltipPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 6,
  );

  static const _tooltipText = TextStyle(fontSize: 13, height: 1.2);

  static TextStyle tooltipTextStyle(BuildContext context) =>
      _tooltipText.copyWith(color: AppPalette.from(context).text);

  static BoxDecoration tooltipDecoration(BuildContext context) =>
      _tooltipBox(AppPalette.from(context).raised);

  static BoxDecoration _tooltipBox(Color color) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(6),
    boxShadow: const [
      BoxShadow(
        color: Colors.black54,
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );

  static final Map<(ColorTheme, AppFont), ThemeData> _cache = {};

  static ThemeData of(ColorTheme theme, {AppFont font = AppFont.onest}) =>
      _cache.putIfAbsent(
        (theme, font),
        () => build(AppPalette.of(theme), fontFamily(font)),
      );

  static String fontFamily(AppFont font) => switch (font) {
    AppFont.manrope => FontFamily.manrope,
    AppFont.inter => FontFamily.inter,
    AppFont.onest => FontFamily.onest,
  };

  static ColorScheme colorScheme(AppPalette p) => ColorScheme(
    brightness: p.brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    primaryContainer: p.raised,
    onPrimaryContainer: p.text,
    secondary: p.accent,
    onSecondary: p.onAccent,
    secondaryContainer: p.raised,
    onSecondaryContainer: p.text,
    tertiary: p.accent,
    onTertiary: p.onAccent,
    error: p.error,
    onError: p.isLight ? Colors.white : Colors.black,
    surface: p.background,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    surfaceContainerLowest: p.background,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surface,
    surfaceContainerHigh: p.raised,
    surfaceContainerHighest: p.raised,
    outline: p.muted,
    outlineVariant: p.divider,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: p.text,
    onInverseSurface: p.background,
    inversePrimary: p.accent,
    surfaceTint: Colors.transparent,
  );

  static ThemeData build(AppPalette p, String font) {
    final colors = AppColors.fromPalette(p);
    const clickable = ButtonStyle(
      mouseCursor: WidgetStateMouseCursor.clickable,
    );
    const field = BorderRadius.all(Radius.circular(16));
    final base = ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      brightness: p.brightness,
      fontFamily: font,
      colorScheme: colorScheme(p),
      extensions: [p, colors],
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      dividerColor: p.divider,
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.text, size: 24),
      cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
        primaryColor: p.text,
        primaryContrastingColor: p.accent,
        barBackgroundColor: p.surface,
        scaffoldBackgroundColor: p.background,
        textTheme: CupertinoTextThemeData(primaryColor: p.text),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.text,
        contentTextStyle: RondoText.button.copyWith(color: p.background),
        actionTextColor: p.background,
        elevation: 0,
        shape: const StadiumBorder(),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.text,
        linearTrackColor: p.track,
        linearMinHeight: 2,
        circularTrackColor: Colors.transparent,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: p.text,
        inactiveTrackColor: p.track,
        overlayColor: Colors.transparent,
        thumbColor: p.text,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      switchTheme: SwitchThemeData(
        mouseCursor: WidgetStateMouseCursor.clickable,
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onAccent : p.text,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.track,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStatePropertyAll(p.onAccent),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : null,
        ),
        mouseCursor: WidgetStateMouseCursor.clickable,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.muted,
        ),
        mouseCursor: WidgetStateMouseCursor.clickable,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.text,
        textColor: p.text,
        minTileHeight: 48,
        mouseCursor: WidgetStateMouseCursor.clickable,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: field,
          side: BorderSide(color: p.divider),
        ),
        mouseCursor: WidgetStateMouseCursor.clickable,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.text,
        unselectedLabelColor: p.muted,
        indicatorColor: p.text,
        dividerColor: Colors.transparent,
        mouseCursor: WidgetStateMouseCursor.clickable,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.text,
          minimumSize: const Size.square(48),
        ).merge(clickable),
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: clickable),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.text,
          foregroundColor: p.background,
          minimumSize: const Size(48, 48),
          textStyle: RondoText.button.copyWith(fontFamily: font),
          shape: const StadiumBorder(),
        ).merge(clickable),
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(style: clickable),
      menuButtonTheme: const MenuButtonThemeData(style: clickable),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(p.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          side: WidgetStatePropertyAll(BorderSide(color: p.divider)),
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: p.scrim,
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        dragHandleColor: p.sheetHandle,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: p.scrim,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        titleTextStyle: RondoText.sheetTitle.copyWith(
          color: p.text,
          fontFamily: font,
        ),
        contentTextStyle: RondoText.body.copyWith(
          color: p.muted,
          fontFamily: font,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.raised,
        hintStyle: RondoText.input.copyWith(color: p.placeholder),
        labelStyle: RondoText.label.copyWith(color: p.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: const OutlineInputBorder(
          borderRadius: field,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: field,
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: field,
          borderSide: BorderSide(color: p.error, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.35),
        selectionHandleColor: p.accent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: p.background,
        selectedItemColor: p.text,
        unselectedItemColor: p.muted,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        height: 56,
      ),
      navigationRailTheme: NavigationRailThemeData(backgroundColor: p.surface),
      chipTheme: ChipThemeData(
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        backgroundColor: p.raised,
        selectedColor: p.text,
        checkmarkColor: p.background,
        labelStyle: RondoText.chip.copyWith(color: p.text),
        secondaryLabelStyle: RondoText.chip.copyWith(color: p.background),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: p.text,
          textStyle: TextStyle(
            fontFamily: font,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ).merge(clickable),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: _tooltipBox(p.raised),
        textStyle: _tooltipText.copyWith(color: p.text),
        padding: tooltipPadding,
        waitDuration: tooltipDelay,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
    );
  }
}
