import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/helper.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.resizeToAvoidBottomInset,
    this.backgroundColor,
    this.appBar,
    this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.bottomSheet,
    this.fLocation,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
    this.onTap,
  });

  final bool? resizeToAvoidBottomInset;
  final Color? backgroundColor;
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget? bottomSheet;
  final FloatingActionButtonLocation? fLocation;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap?.call ?? dismissKeyboard,
      child: Scaffold(
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        floatingActionButtonLocation: fLocation ?? .miniCenterDocked,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        backgroundColor: backgroundColor,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        bottomSheet: bottomSheet,
        extendBody: extendBody,
      ),
    );
  }
}
