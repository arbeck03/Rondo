import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Asks whether an unknown certificate belongs to the listener's own server
/// (`Certificate`).
class CertificateTrustDialog extends StatelessWidget {
  const CertificateTrustDialog({required this.certificate, super.key});

  final ServerCertificate certificate;

  /// Eight pairs to a line, so that it can be compared with another screen.
  static String _lines(ServerCertificate certificate) => [
    for (final part in certificate.readableFingerprint.split(':').slices(8))
      part.join(':'),
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final validTo = MaterialLocalizations.of(
      context,
    ).formatShortDate(certificate.validTo.toLocal());

    return RondoDialog(
      title: s.isThisYourServer,
      message: certificate.selfSigned
          ? s.certificateSelfSigned(certificate.host)
          : s.certificateUnknown(certificate.host),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Fact(s.certificateName, certificate.commonName),
          if (!certificate.selfSigned)
            _Fact(s.certificateIssuer, certificate.issuerName),
          _Fact(
            certificate.expired
                ? s.certificateExpired
                : s.certificateValidUntil,
            validTo,
            color: certificate.expired ? p.error : null,
          ),
          _Fact(s.certificateFingerprint, _lines(certificate)),
          const SizedBox(height: 10),
          Text(
            s.certificateTrusted(certificate.host),
            style: RondoText.caption.copyWith(color: p.muted),
          ),
        ],
      ),
      actions: [
        SecondaryButton(
          label: s.noStop,
          expand: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        PrimaryButton(
          label: s.yesItsMine,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    const style = TextStyle(fontSize: 15, height: 1.35);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(label, style: style.copyWith(color: p.muted)),
          Expanded(
            child: SelectableText(
              value,
              textAlign: TextAlign.end,
              style: style.copyWith(
                color: color ?? p.text,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
