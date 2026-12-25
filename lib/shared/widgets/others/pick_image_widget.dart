import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class PickImageWidget extends StatefulWidget {
  const PickImageWidget({
    super.key,
    required this.listImage,
    this.crossAxisCount = 3,
    this.onSelectMultiImage,
    this.onRemove,
  });

  final List<File> listImage;
  final int crossAxisCount;
  final VoidCallback? onSelectMultiImage;
  final Function(int index)? onRemove;

  @override
  State<PickImageWidget> createState() => _PickImageWidgetState();
}

class _PickImageWidgetState extends State<PickImageWidget> {
  @override
  Widget build(BuildContext context) {
    return GridView(
      padding: .only(top: 10),
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      children: [
        for (int i = 0; i < widget.listImage.length + 1; i++)
          Container(
            margin: EdgeInsets.only(top: 5),
            child: i == 0
                ? _pickerWidget()
                : _imageWidget(
                    index: i,
                    onRemove: () {
                      widget.onRemove?.call(i);
                    },
                  ),
          ),
      ],
    );
  }

  Widget _imageWidget({required int index, VoidCallback? onRemove}) => Stack(
    children: [
      Positioned.fill(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            fit: BoxFit.cover,
            File(widget.listImage[index - 1].path),
            height: getResponsive(80),
            width: double.infinity,
          ),
        ),
      ),
      Positioned(
        top: 5,
        right: 5,
        child: GestureDetector(
          onTap: () {
            if (onRemove != null) onRemove();
          },
          child: CircleAvatar(
            radius: 10,
            backgroundColor: AppColors.black.withValues(alpha: 0.4),
            child: SvgWidget(svg: AssetSVG.cancel, width: 15),
          ),
        ),
      ),
    ],
  );

  Widget _pickerWidget() => GestureDetector(
    onTap: () {
      widget.onSelectMultiImage?.call();
    },
    child: Stack(
      children: [
        Positioned.fill(
          bottom: 0,
          right: 5,
          left: 0,
          top: 5,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              strokeCap: StrokeCap.round,
              dashPattern: [6],
              radius: Radius.circular(10),
              color: AppColors.whiteDarker.withValues(alpha: 0.2),
            ),
            child: Center(
              child: Container(
                width: AppSize.appWidth / widget.crossAxisCount - 25,
                height: getResponsive(80),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_a_photo,
                      color: AppColors.whiteDarker.withValues(alpha: 0.6),
                    ),
                    SizedBox(height: 5),
                    AppText(
                      text: LocaleKeys.addPhotos,
                      color: AppColors.whiteDarker.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      maxLine: 2,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
