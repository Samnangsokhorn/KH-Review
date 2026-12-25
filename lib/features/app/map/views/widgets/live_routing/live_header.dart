import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class LiveHeader extends StatelessWidget {
  const LiveHeader({super.key, required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: AppSize.st + 10),
      child: Obx(() {
        if (!c.isLive || c.upcomingStep == null) {
          return const SizedBox.shrink();
        }
        return _NavStepBanner(c: c);
      }),
    );
  }
}

class _NavStepBanner extends StatelessWidget {
  const _NavStepBanner({required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) => Obx(() => _body(context));

  Widget _body(BuildContext context) {
    final s = c.upcomingStep;
    if (s == null) return const SizedBox.shrink();
    final isArrive = s.type == 'arrive';
    final d = DistanceUtil.format(c.distToNext.value);

    final stepText = isArrive ? 'កំពុងមកដល់ក្នុងចម្ងាយ $d' : 'ចម្ងាយ $d';

    return Container(
      margin: const .fromLTRB(10, 8, 10, 0),
      padding: const .all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E8E3E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12)],
      ),
      child: Row(
        children: [
          Icon(s.icon, color: Colors.white, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  text: stepText,
                  color: AppColors.white.withValues(alpha: 0.6),
                ),
                AppText(
                  text: s.instruction,
                  maxLine: 2,
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: .w700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
