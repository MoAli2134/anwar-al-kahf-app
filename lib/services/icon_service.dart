import 'package:flutter/services.dart';

/// Switches the Android launcher icon via activity aliases declared in
/// AndroidManifest.xml (MainActivity + MainActivityAliasCream +
/// MainActivityAliasGold). One alias is enabled at a time; the others are
/// disabled with PackageManager.setComponentEnabledSetting.
abstract class IconService {
  Future<void> setVariant(String variant);
  String get currentVariant;
}

/// Real implementation: MethodChannel to MainActivity.
class MethodChannelIconService implements IconService {
  static const _channel = MethodChannel('anwar_al_kahf/icon');
  String _current = 'default';

  @override
  String get currentVariant => _current;

  @override
  Future<void> setVariant(String variant) async {
    _current = variant;
    try {
      await _channel.invokeMethod('setIcon', {'variant': variant});
    } on MissingPluginException {
      // Not running on Android (tests, other platforms): ignore.
    }
  }
}

/// Fake for widget tests: records the chosen variant.
class FakeIconService implements IconService {
  String _current = 'default';
  final List<String> chosen = [];
  @override
  String get currentVariant => _current;
  @override
  Future<void> setVariant(String variant) async {
    _current = variant;
    chosen.add(variant);
  }
}

/// The three launcher-icon variants (ids match the manifest aliases).
const List<Map<String, String>> iconVariants = [
  {'id': 'default', 'nameKey': 'iconDefault', 'asset': 'assets/images/icon_default.png'},
  {'id': 'cream', 'nameKey': 'iconCream', 'asset': 'assets/images/icon_cream.png'},
  {'id': 'gold', 'nameKey': 'iconGold', 'asset': 'assets/images/icon_gold.png'},
];
