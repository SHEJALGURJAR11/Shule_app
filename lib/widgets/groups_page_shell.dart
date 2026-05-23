import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../utils/status_bar_config.dart';
import 'main_app_bar.dart';
import 'status_bar_strip.dart';

/// Groups/Chat shell: primaryDark status bar + shared white app bar (Figma).
class GroupsPageShell extends StatefulWidget {
  const GroupsPageShell({
    super.key,
    required this.body,
    this.onProfileTap,
    this.header,
  });

  final Widget body;
  final VoidCallback? onProfileTap;
  final Widget? header;

  @override
  State<GroupsPageShell> createState() => _GroupsPageShellState();
}

class _GroupsPageShellState extends State<GroupsPageShell> {
  @override
  void initState() {
    super.initState();
    _applyStatusBar();
  }

  @override
  void dispose() {
    StatusBarConfig.applyLogin();
    super.dispose();
  }

  void _applyStatusBar() {
    StatusBarConfig.applyPrimaryDark();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: StatusBarConfig.primaryDark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              const StatusBarStrip(),
              MainAppBar(onProfileTap: widget.onProfileTap),
              if (widget.header != null) widget.header!,
              Expanded(child: widget.body),
            ],
          ),
        ),
      ),
    );
  }
}
