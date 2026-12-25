import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/env/app_env.dart';
import 'package:travel_project/core/utils/file_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/utils/image_util.dart';
import 'package:travel_project/core/widgets/loader/dialog_loader.dart';
import 'package:travel_project/features/app/account/view_models/account_controller.dart';
import 'package:travel_project/features/app_setting/view_models/app_setting_controller.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/app_theme_controller.dart';
import 'package:travel_project/features/web_view/web_view_screen.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class RowRequestButton extends StatelessWidget {
  const RowRequestButton({super.key, required this.accountCtl});

  final AccountController accountCtl;

  bool get canRequestToBecomeCreator =>
      AppSettingController.instance.canRequestToBecomeCreator;

  Future<void> _onDownloadFile(String url) async {
    if (url.isEmpty) return;
    if (isImageUrl(url)) {
      try {
        DialogLoader.show();
        await ImageUtil.saveImageToGallery(url);
      } finally {
        DialogLoader.hide();
      }
    } else if (isOfficeFile(url)) {
      try {
        DialogLoader.show();

        await FileUtil.saveFile(url);
      } finally {
        DialogLoader.hide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userID = UserService.instance.myUserModel?.sId;
    final language = AppTranslationController.find.getLanguageCode();
    final systemIsDark = MediaQuery.platformBrightnessOf(context) == .dark;
    String themeStr = 'light';
    final themeMode = AppThemeController.find.themeMode;
    if (themeMode.isSystem) {
      themeStr = systemIsDark ? 'dark' : 'light';
    } else {
      themeStr = themeMode.name;
    }

    return SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Row(
        children: [
          const SizedBox(width: 10),
          _actionCard(
            title: LocaleKeys.yourRequest,
            subTitle: LocaleKeys.trackingRequest,
            icon: AssetSVG.requestClaimPlace,
            subTitleColor: HexColor.fromHex('#6B9287'),
            bgColor: themeStr == 'dark'
                ? HexColor.fromHex('#A6A9AC').withValues(alpha: 0.4)
                : HexColor.fromHex('#A6A9AC').withValues(alpha: 0.08),
            borderColor: HexColor.fromHex('#A6A9AC').withValues(alpha: 0.4),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WebViewScreen(
                    url:
                        "${AppEnv.webBaseUrl}/webview/claim-business-place/submissions?place_id=''&user_id=$userID&language=$language&theme_mode=$themeStr",
                    isWithHeader: false,
                    events: [
                      WebEvent(
                        name: 'closeWebView',
                        callBack: (p0) {
                          Navigator.pop(context);
                        },
                      ),
                      WebEvent(
                        name: 'downloadFile',
                        callBack: (v) {
                          if (v.isEmpty) return;
                          final url = v.first['url'] as String? ?? '';
                          _onDownloadFile(url);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          _actionCard(
            title: LocaleKeys.request,
            subTitle: LocaleKeys.addNewPlace,
            icon: AssetSVG.requestAddPlace,
            subTitleColor: HexColor.fromHex('#6B9287'),
            bgColor: HexColor.fromHex('#FFFCF0'),
            borderColor: HexColor.fromHex('#E8BB29').withValues(alpha: 0.15),
            onTap: () {},
          ),
          _actionCard(
            title: LocaleKeys.create,
            subTitle: LocaleKeys.yourBusinessProfile,
            icon: AssetSVG.requestToCreatBusinessPF,
            subTitleColor: HexColor.fromHex('#6B9287'),
            bgColor: HexColor.fromHex('#F2FDF6'),
            borderColor: HexColor.fromHex('#28C598').withValues(alpha: 0.15),
            onTap: () {},
          ),
          if (!accountCtl.isContentCreator && canRequestToBecomeCreator) ...[
            _actionCard(
              title: LocaleKeys.join,
              subTitle: LocaleKeys.isContentCreator,
              icon: AssetSVG.requestToBecomeCreator,
              subTitleColor: HexColor.fromHex('#7B90AA'),
              bgColor: HexColor.fromHex('#EFF6FF'),
              borderColor: HexColor.fromHex('#0070FF').withValues(alpha: 0.15),
              onTap: () {
                List<WebEvent> events = [
                  WebEvent(
                    name: 'creatorRequestSuccess',
                    callBack: (args) {
                      AppToast.show('submmited request');
                      return "OK";
                    },
                  ),
                  WebEvent(
                    name: 'creatorRequestError',
                    callBack: (args) {
                      String? msg = args[0]['data']['message'];
                      if (msg == null) return 'No';
                      AppToast.show(msg);
                      return "NO";
                    },
                  ),
                ];

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WebViewScreen(
                      url:
                          '${AppEnv.webBaseUrl}/webview/creator-request?user_id=$userID&language=$language&theme_mode=$themeStr',
                      title:
                          LocaleKeys.request.tr +
                          LocaleKeys.isContentCreator.tr,
                      events: events,
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _actionCard({
    required String title,
    required String subTitle,
    required String icon,
    required Color subTitleColor,
    required Color bgColor,
    required Color borderColor,
    VoidCallback? onTap,
    bool showLastMargin = true,
  }) {
    final child = Padding(
      padding: showLastMargin ? const .only(right: 7) : .zero,
      child: Stack(
        children: [
          Container(
            height: 65,
            padding: const .only(left: 15, right: 60),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: .circular(10),
              border: .all(width: 0.5, color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .center,
              children: [
                AppText(
                  text: title,
                  enableResponsive: false,
                  fontWeight: .bold,
                  color: AppColors.black,
                ),
                const SizedBox(height: 2),
                AppText(
                  text: subTitle,
                  enableResponsive: false,
                  color: subTitleColor,
                ),
              ],
            ),
          ),

          Positioned(
            right: -10,
            top: 15,
            child: Transform.rotate(angle: -0.3, child: SvgWidget(svg: icon)),
          ),
        ],
      ),
    );
    return Platform.isIOS
        ? CupertinoButton(
            onPressed: () {
              onTap?.call();
            },
            padding: .zero,
            child: child,
          )
        : ElevatedButton(
            style: ButtonStyle(
              padding: .all(.zero),
              fixedSize: .all(const .fromHeight(65)),
            ),
            onPressed: () {
              onTap?.call();
            },
            child: child,
          );
  }
}
