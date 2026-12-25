import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/widgets/others/up_to_percent_widget.dart';

class PriceWidget extends StatelessWidget {
  const PriceWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: GradientColors.orangeLL22(),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(22),
          bottomLeft: Radius.circular(22),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: const [
            UpToPercentWidget(),
            SizedBox(width: 11),
            Text(
              '\$78 ',
              style: AppTextStyle(
                color: AppColors.whiteDarker,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            AppText(
              text: '\$ ',
              color: AppColors.red,
              fontWeight: FontWeight.w500,
              enableResponsive: false,
            ),
            AppText(
              text: '48',
              color: AppColors.red,
              fontWeight: FontWeight.w600,
              fontSize: 22,
              enableResponsive: false,
            ),
          ],
        ),
      ),
    );
  }
}
