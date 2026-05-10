import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = '修理依頼アプリ';
  static const String appNameLong = '賃貸管理 修理依頼サービス';

  static bool get isWebAdmin => kIsWeb;

  static const Duration shortAnimDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimDuration = Duration(milliseconds: 350);
  static const Duration longAnimDuration = Duration(milliseconds: 600);

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
}

class AppPaddings {
  AppPaddings._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}
