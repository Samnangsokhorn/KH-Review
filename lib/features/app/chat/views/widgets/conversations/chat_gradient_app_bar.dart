import 'package:flutter/material.dart';
import 'package:flutter_gradient_app_bar_plus/flutter_gradient_app_bar_plus.dart';
import 'package:travel_project/features/app/chat/view_models/conversations_controller.dart';
import 'package:travel_project/shared/widgets/others/app_bar_title_text.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class ChatGradientAppBar extends GradientAppBar {
  final BuildContext context;

  ChatGradientAppBar({
    super.key,
    required ConversationsController controller,
    required this.context,
  }) : super(
         automaticallyImplyLeading: false,
         elevation: 0,
         titleSpacing: 0,
         centerTitle: true,
         gradient: Theme.brightnessOf(context) == .dark
             ? null
             : LinearGradient(
                 begin: Alignment.topCenter,
                 end: Alignment.bottomCenter,
                 colors: [const Color(0xFFB9DAFF), Theme.of(context).cardColor],
               ),
         title: AppBarTitleText(title: LocaleKeys.chat),
       );
}
