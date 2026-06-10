import 'package:flutter/foundation.dart';

/// Returns true on mobile browsers (Android/iOS) when running as Flutter web.
bool get isMobileWeb {
  if (!kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}

bool get isAndroidWeb => kIsWeb && defaultTargetPlatform == TargetPlatform.android;

bool get isIosWeb => kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
