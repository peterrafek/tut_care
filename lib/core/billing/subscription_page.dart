import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The store's own page where the user manages or cancels a subscription, for
/// a screen that only sends them there.
abstract final class SubscriptionPage {
  static bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;

  /// A brand name: the same in every language.
  static String get storeName => _isApple ? 'App Store' : 'Google Play';

  /// The page of [productId] in Google Play, or the list of subscriptions
  /// when the product isn't known. The App Store only has the list.
  static Future<Uri> address({String? productId}) async {
    if (_isApple) return Uri.https('apps.apple.com', '/account/subscriptions');
    return Uri.https(
      'play.google.com',
      '/store/account/subscriptions',
      productId == null
          ? null
          : {
              'sku': productId,
              'package': (await PackageInfo.fromPlatform()).packageName,
            },
    );
  }

  /// False when no app on the phone can open [address].
  static Future<bool> open(Uri address) async {
    try {
      return await launchUrl(address, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
