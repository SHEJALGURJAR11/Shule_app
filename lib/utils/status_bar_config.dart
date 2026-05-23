import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

/// Login: light background, dark status-bar icons.
class StatusBarConfig {
  StatusBarConfig._();

  static const SystemUiOverlayStyle login = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// Groups / Chat: primaryDark bar, light icons.
  static const SystemUiOverlayStyle primaryDark = SystemUiOverlayStyle(
    statusBarColor: AppColors.primaryDark,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static void applyPrimaryDark() {
    SystemChrome.setSystemUIOverlayStyle(primaryDark);
  }

  static void applyLogin() {
    SystemChrome.setSystemUIOverlayStyle(login);
  }
}
