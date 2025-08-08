import 'package:flutter/foundation.dart';

class PlatformService {
  static String getPlatformName() {
    if (kIsWeb) return 'Web';
    
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return 'Android';
      case TargetPlatform.iOS: return 'iOS';
      default: return 'Bilinmeyen Platform';
    }
  }
}