import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/features/app/map/views/widgets/gradient_bttn.dart';
import 'package:travel_project/features/app/map/views/widgets/map_action.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class LivePanel extends StatelessWidget {
  const LivePanel({super.key, required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!c.isLive) return const SizedBox.shrink();

      final secs = c.liveRemainingS.value;
      final mins = (secs / 60).ceil();
      final left = mins >= 60
          ? '${mins ~/ 60} ម៉ោង ${mins % 60} នាទី'
          : '$mins នាទី';
      final eta = TimeOfDay.fromDateTime(
        DateTime.now().add(Duration(seconds: secs.round())),
      ).format(context);
      final dist = DistanceUtil.format(c.liveRemainingM.value);

      return Column(
        mainAxisSize: .min,
        crossAxisAlignment: .end,
        children: [
          Padding(
            padding: const .only(right: 10),
            child: MapAction(c: c, showOnlyCurrentLocation: true),
          ),
          Container(
            width: .infinity,
            padding: .fromLTRB(20, 16, 20, AppSize.sb + 20),
            decoration: BoxDecoration(
              color: Theme.of(context).bottomSheetTheme.backgroundColor,
              borderRadius: bottomSheetRadius,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        text: left,
                        color: Color(0xFF1E8E3E),
                        fontSize: 20,
                        fontWeight: .w700,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        text: '$dist · $eta',
                        fontSize: 11,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),
                GradientBttn(
                  label: 'Stop',
                  width: 110,
                  colors: const [Color(0xFFFF6B6B), Color(0xFFE53935)],
                  onTap: c.stopLive,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
