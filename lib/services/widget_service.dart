import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// Bridge between the Flutter app and the Android home-screen widgets.
///
/// All of the widget machinery lives natively (see
/// `android/app/src/main/kotlin/com/example/gheymato/`); this service only
/// pushes the latest market payload over a MethodChannel and asks the
/// widgets to re-render.
class WidgetService {
  static const MethodChannel _channel = MethodChannel('gheymato/widget');

  /// Stores [jsonString] (the raw API payload) in the widget-side
  /// preferences and re-renders every placed widget. No-op on non-Android
  /// platforms; failures are swallowed so widget sync can never break the
  /// app's own data flow.
  static Future<void> pushMarketData(String jsonString) async {
    if (!Platform.isAndroid) return;

    try {
      await _channel.invokeMethod<bool>('updateMarketData', {
        'data': jsonString,
      });
    } on PlatformException catch (_) {
      // Ignore - the background worker will refresh the widgets anyway.
    } on MissingPluginException catch (_) {
      // Method channel not registered (e.g. running tests).
    }
  }
}
