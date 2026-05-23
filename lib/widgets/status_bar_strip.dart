import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../utils/status_bar_config.dart';

/// Only the system status-bar area uses primaryDark (not the app bar).
class StatusBarStrip extends StatelessWidget {
  const StatusBarStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: StatusBarConfig.primaryDark,
      child: ColoredBox(
        color: AppColors.primaryDark,
        child: SizedBox(height: height),
      ),
    );
  }
}
