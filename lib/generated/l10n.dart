// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: 'Dismisses a dialog without doing anything.',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message(
      'Close',
      name: 'close',
      desc: 'Tooltip of the button that closes a sheet.',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message(
      'Retry',
      name: 'retry',
      desc: 'Tries a failed request again.',
      args: [],
    );
  }

  /// `Options for {name}`
  String optionsFor(String name) {
    return Intl.message(
      'Options for $name',
      name: 'optionsFor',
      desc: 'Tooltip and screen-reader label of the ⋯ button on a row.',
      args: [name],
    );
  }

  /// `See all`
  String get seeAll {
    return Intl.message(
      'See all',
      name: 'seeAll',
      desc: 'Opens the full list behind a home-page section.',
      args: [],
    );
  }

  /// `A to Z index`
  String get letterIndex {
    return Intl.message(
      'A to Z index',
      name: 'letterIndex',
      desc:
          'Screen-reader label of the letter strip used to jump through a list.',
      args: [],
    );
  }

  /// `Home`
  String get tabHome {
    return Intl.message(
      'Home',
      name: 'tabHome',
      desc: 'Bottom tab: home page.',
      args: [],
    );
  }

  /// `Browse`
  String get tabBrowse {
    return Intl.message(
      'Browse',
      name: 'tabBrowse',
      desc: 'Bottom tab: the library browser.',
      args: [],
    );
  }

  /// `Downloads`
  String get tabDownloads {
    return Intl.message(
      'Downloads',
      name: 'tabDownloads',
      desc: 'Bottom tab: downloaded music.',
      args: [],
    );
  }

  /// `Settings`
  String get tabSettings {
    return Intl.message(
      'Settings',
      name: 'tabSettings',
      desc: 'Bottom tab: settings.',
      args: [],
    );
  }

  /// `Play`
  String get play {
    return Intl.message(
      'Play',
      name: 'play',
      desc: 'Button that starts playback.',
      args: [],
    );
  }

  /// `Pause`
  String get pause {
    return Intl.message(
      'Pause',
      name: 'pause',
      desc: 'Button that pauses playback.',
      args: [],
    );
  }

  /// `Next track`
  String get nextTrack {
    return Intl.message(
      'Next track',
      name: 'nextTrack',
      desc: 'Button that skips to the next song.',
      args: [],
    );
  }

  /// `Previous track`
  String get previousTrack {
    return Intl.message(
      'Previous track',
      name: 'previousTrack',
      desc: 'Button that goes back to the previous song.',
      args: [],
    );
  }

  /// `Play on another device`
  String get playOnDevice {
    return Intl.message(
      'Play on another device',
      name: 'playOnDevice',
      desc: 'Button that opens the device picker.',
      args: [],
    );
  }

  /// `Open player`
  String get openPlayer {
    return Intl.message(
      'Open player',
      name: 'openPlayer',
      desc: 'Screen-reader action of the mini player.',
      args: [],
    );
  }

  /// `Close player`
  String get closePlayer {
    return Intl.message(
      'Close player',
      name: 'closePlayer',
      desc: 'Button that closes the full-screen player.',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[Locale.fromSubtags(languageCode: 'en')];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
