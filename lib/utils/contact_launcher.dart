import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a tel: dialer for [phone] (Ugandan digits, no +256 prefix needed).
Future<void> callPhone(BuildContext context, String? phone) async {
  final uri = Uri(scheme: 'tel', path: _normalize(phone));
  if (!await _open(context, uri)) return;
}

/// Opens WhatsApp chat with [phone], optionally pre-filled with [text].
Future<void> openWhatsApp(
  BuildContext context,
  String? phone,
  String text,
) async {
  final uri = Uri.https('wa.me', _normalize(phone), {'text': text});
  if (!await _open(context, uri)) return;
}

String _normalize(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.length == 9) return '256$digits'; // local 7XX XXX XXX
  return digits;
}

Future<bool> _open(BuildContext context, Uri uri) async {
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw Exception('not handled');
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.scheme} on this device.')),
      );
    }
    return false;
  }
}
