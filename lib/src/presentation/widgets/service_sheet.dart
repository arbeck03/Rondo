import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// The sheet of one connection (`OctoSet`, `Connect`): what it is for, its
/// fields and one main button.
class ServiceSheet extends StatelessWidget {
  const ServiceSheet({
    required this.title,
    required this.children,
    this.text,
    super.key,
  });

  final String title;
  final String? text;
  final List<Widget> children;

  static Future<void> show(BuildContext context, Widget sheet) =>
      showRondoSheet<void>(context, builder: (_) => sheet);

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        bottom: keyboard == 0,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              SheetTitle(title),
              if (text case final text?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: ServiceText(text),
                ),
              ...children,
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceText extends StatelessWidget {
  const ServiceText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: RondoText.caption.copyWith(
      fontSize: 14,
      height: 1.5,
      color: AppPalette.from(context).muted,
    ),
  );
}

/// Fields and buttons under each other, at the sheet's margins.
class ServiceFields extends StatelessWidget {
  const ServiceFields({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: children,
    ),
  );
}

/// How it went: a check in the accent colour, or what is wrong.
class ServiceOutcome extends StatelessWidget {
  const ServiceOutcome(this.text, {this.isError = false, super.key});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final color = isError ? p.error : p.accent;
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: 12,
        children: [
          RondoIcon(
            isError ? RondoIcons.warning : RondoIcons.check,
            size: 20,
            color: color,
          ),
          Expanded(
            child: Text(
              text,
              style: RondoText.caption.copyWith(
                fontSize: 14,
                height: 1.4,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A quiet link to a page in the browser.
class ServiceLink extends StatelessWidget {
  const ServiceLink({required this.label, required this.uri, super.key});

  final String label;
  final Uri uri;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextAction(
      label: label,
      padding: 0,
      onPressed: () =>
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication)),
    ),
  );
}
