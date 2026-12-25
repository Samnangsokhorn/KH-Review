import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/moment/repository/moment_repository.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/shared/dialog/confirm_dialog.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_action.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ManageMomentBottomSheet extends AppBottomSheet {
  final MomentModel momentModel;
  final void Function(bool isPinned)? onTogglePin;
  final void Function(MomentModel momentModel, EnumAction action)? onEdited;
  final VoidCallback? onDelete;

  ManageMomentBottomSheet({
    required this.momentModel,
    this.onTogglePin,
    this.onEdited,
    this.onDelete,
  }) : super(
         child: _Child(
           momentModel: momentModel,
           onDelete: onDelete,
           onEdit: onEdited,
           onTogglePin: onTogglePin,
         ),
       );
}

class _Child extends StatelessWidget {
  _Child({
    required this.momentModel,
    this.onTogglePin,
    this.onEdit,
    this.onDelete,
  });

  final MomentModel momentModel;
  final void Function(bool isPinned)? onTogglePin;
  final void Function(MomentModel momentModel, EnumAction action)? onEdit;
  final VoidCallback? onDelete;

  String get momentID => checkNull(momentModel.momentID);

  bool get isPinned => momentModel.isPinned ?? false;

  final _momentRepository = MomentRepository();

  Future<void> _togglePin(bool pinStatus) async {
    try {
      final res = await _momentRepository.togglePinMoment(
        momentID: momentID,
        isPinned: pinStatus,
      );

      res.handle(
        onSuccess: (data) {
          onTogglePin?.call(pinStatus);
          if (pinStatus) {
            AppToast.show('You pinned a moment.');
          } else {
            AppToast.show('You unpinned a moment.');
          }
        },
      );
    } catch (_) {}
  }

  Future<void> _deleteMoment() async {
    try {
      final res = await _momentRepository.deleteMoment(momentID);

      res.handle(
        onSuccess: (data) {
          onDelete?.call();
          AppToast.show('You deleted a moment.');
          if (Get.isBottomSheetOpen == true) {
            routeBack();
          }
          if (Get.currentRoute == RouteName.viewPostMomentScreen
          // ||
          //     Get.currentRoute == RouteName.noTransitionViewPostMomentScreen
          ) {
            routeBack(
              result: {'momentModel': momentModel, 'action': EnumAction.delete},
            );
          }
        },
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        _buildRowItem(
          icon: isPinned ? AssetSVG.pinOutlined : AssetSVG.pinOutlined,
          label: isPinned ? LocaleKeys.unpin : LocaleKeys.pin,
          onTap: () async {
            dynamic result;
            if (!isPinned) {
              result = await ConfirmDialog(
                title: LocaleKeys.titlePinMoment,
                description: LocaleKeys.descPinMoment,
                labelCancel: LocaleKeys.cancel,
                labelOkay: LocaleKeys.pin,
                onOkay: () {
                  _togglePin(true);
                  routeBack(result: 1);
                },
                onCancel: routeBack,
              ).show();
            } else {
              result = await ConfirmDialog(
                title: LocaleKeys.titleUnpinComment,
                description: LocaleKeys.descUnpinComment,
                labelCancel: LocaleKeys.cancel,
                labelOkay: LocaleKeys.unpin,
                okayColor: AppColors.red,
                onOkay: () {
                  _togglePin(false);
                  routeBack(result: 1);
                },
                onCancel: routeBack,
              ).show();
            }
            if (result != null) {
              if (Get.isBottomSheetOpen == true) {
                routeBack();
              }
            }
          },
        ),
        _buildDivider(),
        _buildRowItem(
          icon: AssetSVG.edit,
          label: LocaleKeys.edit,
          onTap: () async {
            final result = await GoRoutes(
              routeName: momentModel.isPostAsVideo
                  ? RouteName.editAsVideoMomentDetailScreen
                  : RouteName.editAsPostMomentDetailScreen,
              arguments: {'momentModel': momentModel},
            ).toNamed();
            if (result != null) {
              if (Get.isBottomSheetOpen == true) routeBack();
              final momentModel = result['momentModel'] as MomentModel;
              final action = result['action'] as EnumAction;
              onEdit?.call(momentModel, action);
            }
          },
        ),
        _buildDivider(),
        _buildRowItem(
          icon: AssetSVG.delete,
          label: LocaleKeys.delete,
          onTap: () async {
            await ConfirmDialog(
              title: LocaleKeys.titleDeleteMoment,
              description: LocaleKeys.descDeleteMoment,
              labelCancel: LocaleKeys.cancel,
              labelOkay: LocaleKeys.okay,
              okayColor: AppColors.red,
              onCancel: routeBack,
              onOkay: () {
                _deleteMoment();
                routeBack(result: 1);
              },
            ).show();
          },
        ),

        const Gap(10),
      ],
    );
  }

  static Widget _buildRowItem({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 50,
        margin: const .symmetric(horizontal: 10),
        alignment: .center,
        decoration: BoxDecoration(
          color: AppColors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            SvgWidget(
              svg: icon,
              color: Get.theme.textTheme.displayMedium?.color,
            ),
            const Gap(11),
            AppText(text: label, fontSize: 12.5),
          ],
        ),
      ),
    );
  }

  static Widget _buildDivider() => Divider(
    height: 5,
    color: Get.theme.textTheme.displayMedium?.color?.withValues(alpha: 0.5),
    thickness: 0.1,
    indent: 10,
    endIndent: 10,
  );
}
