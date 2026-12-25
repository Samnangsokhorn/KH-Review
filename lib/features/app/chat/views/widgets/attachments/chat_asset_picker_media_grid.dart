import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/core/asset/asset_svg.dart';

class ChatAssetPickerLoadingGrid extends StatelessWidget {
  const ChatAssetPickerLoadingGrid({super.key, required this.scrollController});

  static const int initialItemCount = 18;
  static const int loadMoreItemCount = 3;

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
      ),
      itemCount: initialItemCount,
      itemBuilder: (_, __) => const ChatAssetPickerShimmerTile(),
    );
  }
}

class ChatAssetPickerShimmerTile extends StatelessWidget {
  const ChatAssetPickerShimmerTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppSkeletonLoading(radius: 0);
  }
}

class ChatAssetPickerCameraTile extends GetView<ChatAssetPickerController> {
  const ChatAssetPickerCameraTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final camera = controller.cameraController;
      final isReady = controller.isCameraReady.value;

      return GestureDetector(
        onTap: controller.openCamera,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isReady && camera != null && camera.value.isInitialized)
              CameraPreview(camera)
            else if (controller.cameraErrorMessage.value != null)
              Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.error_outline, size: 36),
              )
            else
              const AppSkeletonLoading(radius: 0),
            Positioned(
              right: 5,
              top: 5,
              child: SvgWidget(
                svg: AssetSVG.chatCamera,
                width: 20,
                height: 20,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      );
    });
  }
}
