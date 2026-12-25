import 'package:flutter/material.dart';
import 'package:travel_project/shared/widgets/others/custom_back_button.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.flexibleSpace,
    this.bottom,
    this.elevation = 0,
    this.backgroundColor,
    this.centerTitle = true,
    this.actionPadding,
    this.leadingWidth,
    this.automaticallyImplyLeading = true,
    this.forceMaterialTransparency = false,
    this.isBlur = false,
    this.borderRadius,
  });

  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final Widget? flexibleSpace;
  final PreferredSizeWidget? bottom;
  final double elevation;
  final Color? backgroundColor;
  final bool centerTitle;
  final EdgeInsets? actionPadding;
  final double? leadingWidth;
  final bool automaticallyImplyLeading;
  final bool forceMaterialTransparency;
  final bool isBlur;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        backgroundColor ?? Theme.of(context).appBarTheme.backgroundColor;
    final appBar = AppBar(
      forceMaterialTransparency: forceMaterialTransparency,
      centerTitle: centerTitle,
      backgroundColor: isBlur ? bgColor?.withValues(alpha: 0.9) : bgColor,
      leading: leading ?? CustomBackButton(),
      title: title,
      flexibleSpace: flexibleSpace,
      actions: actions,
      bottom: bottom,
      elevation: elevation,
      actionsPadding: actionPadding,
      leadingWidth: leadingWidth,
      automaticallyImplyLeading: automaticallyImplyLeading,
      surfaceTintColor: Colors.transparent,
      shape: borderRadius != null
          ? RoundedRectangleBorder(borderRadius: borderRadius!)
          : null,
    );

    return isBlur
        ? ClipRect(
            child: BackdropFilter(
              filter: .blur(sigmaX: 2, sigmaY: 2),
              child: appBar,
            ),
          )
        : appBar;
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}
