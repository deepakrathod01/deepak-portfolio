import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

Future<void> openExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
    if (!launched && context.mounted) {
      _showToast(context, 'Could not open $url');
    }
  } catch (_) {
    if (context.mounted) {
      _showToast(context, 'Could not open $url');
    }
  }
}

Future<void> copyToClipboard(
  BuildContext context,
  String text, {
  String message = 'Copied to clipboard!',
}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    _showToast(context, message);
  }
}

void _showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: AppTheme.mono(size: 13, color: AppTheme.textPrimary),
      ),
      backgroundColor: AppTheme.cardSurface,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.cyan, width: 1),
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}
