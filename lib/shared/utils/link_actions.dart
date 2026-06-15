import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centralized share + external link helpers. Only opens validated https URLs.
class LinkActions {
  const LinkActions._();

  static Future<void> share(String text) => Share.share(text);

  static Future<bool> openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return false;
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
