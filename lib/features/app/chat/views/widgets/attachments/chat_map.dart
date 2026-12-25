import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_project/features/app/chat/view_models/chat_map_controller.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatMap extends StatefulWidget {
  const ChatMap({
    super.key,
    required this.scrollController,
    required this.onExpandedChanged,
  });

  final ScrollController scrollController;
  final ValueChanged<bool> onExpandedChanged;

  static const double _mapHeight = 320;

  @override
  State<ChatMap> createState() => _ChatMapState();
}

class _ChatMapState extends State<ChatMap> {
  final controller = Get.find<ChatMapController>();
  GoogleMapController? _nativeController;
  bool _isMapExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;

      final position = widget.scrollController.position;
      if (position.pixels > position.minScrollExtent) {
        widget.scrollController.jumpTo(position.minScrollExtent);
      }
    });
  }

  void _onMapCreated(GoogleMapController mapController) {
    _nativeController = mapController;
    controller.onMapCreated(mapController);
  }

  void _handleMapInteraction() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_isMapExpanded) return;

    setState(() => _isMapExpanded = true);
    widget.onExpandedChanged(true);
  }

  void _handleMapIdle() {
    controller.onCameraIdle();
    if (!_isMapExpanded || !mounted) return;

    setState(() => _isMapExpanded = false);
    widget.onExpandedChanged(false);
  }

  void _handleCurrentLocation() {
    if (_isMapExpanded) setState(() => _isMapExpanded = false);
    widget.onExpandedChanged(false);

    unawaited(controller.moveCameraToCurrentLocation());
  }

  @override
  void dispose() {
    final mapController = _nativeController;
    if (mapController != null) {
      controller.detachMap(mapController);
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final normalMapHeight = (availableHeight - 88).clamp(
          0.0,
          ChatMap._mapHeight,
        );
        final panelTop = _isMapExpanded ? availableHeight : normalMapHeight;
        final mapBottomPadding = (availableHeight - normalMapHeight).clamp(
          0.0,
          availableHeight,
        );

        return Stack(
          children: [
            Positioned.fill(
              child: _MapPane(
                controller: controller,
                onMapCreated: _onMapCreated,
                onMapInteraction: _handleMapInteraction,
                onMapIdle: _handleMapIdle,
                bottomPadding: mapBottomPadding,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: normalMapHeight,
              child: const IgnorePointer(child: _CenterPin()),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                child: CustomScrollView(
                  controller: widget.scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: const [_ChatLocationSheetSlivers()],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              top: (panelTop - 64).clamp(8.0, availableHeight - 56),
              right: 12,
              child: _CurrentLocationButton(onTap: _handleCurrentLocation),
            ),
          ],
        );
      },
    );
  }
}

class _ChatLocationSheetSlivers extends GetView<ChatMapController> {
  const _ChatLocationSheetSlivers();

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        GetBuilder<ChatMapController>(
          id: ChatMapController.selectedLocationTag,
          builder: (mapController) {
            return SliverToBoxAdapter(
              child: _SelectedLocationTile(controller: mapController),
            );
          },
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: AppText(
              text: LocaleKeys.nearbyPlaces,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              enableResponsive: false,
            ),
          ),
        ),
        GetBuilder<ChatMapController>(
          id: ChatMapController.nearbyPlacesTag,
          builder: (mapController) {
            if (mapController.isLoadingNearbyPlaces &&
                mapController.nearbyPlaces.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            final error = mapController.nearbyPlacesError;
            if (error != null && mapController.nearbyPlaces.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: AppText(
                    text: error,
                    textAlign: TextAlign.center,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    enableResponsive: false,
                  ),
                ),
              );
            }

            if (mapController.nearbyPlaces.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: AppText(
                    text: LocaleKeys.noNearbyPlacesFound,
                    textAlign: TextAlign.center,
                    enableResponsive: false,
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final place = mapController.nearbyPlaces[index];
                return Column(
                  children: [
                    ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.location_on_outlined, size: 20),
                      ),
                      title: AppText(
                        text: place.name,
                        maxLine: 1,
                        fontWeight: FontWeight.w600,
                        enableResponsive: false,
                      ),
                      subtitle: AppText(
                        text: place.description,
                        maxLine: 1,
                        enableResponsive: false,
                      ),
                      onTap: () => Navigator.of(context).pop(place.location),
                    ),
                    const Divider(height: 1, indent: 72),
                  ],
                );
              }, childCount: mapController.nearbyPlaces.length),
            );
          },
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }
}

class _MapPane extends StatelessWidget {
  const _MapPane({
    required this.controller,
    required this.onMapCreated,
    required this.onMapInteraction,
    required this.onMapIdle,
    required this.bottomPadding,
  });

  final ChatMapController controller;
  final ValueChanged<GoogleMapController> onMapCreated;
  final VoidCallback onMapInteraction;
  final VoidCallback onMapIdle;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Listener(
          onPointerDown: (_) => onMapInteraction(),
          child: GoogleMap(
            style: mapStyle,
            initialCameraPosition: controller.initialCameraPosition,
            padding: EdgeInsets.only(bottom: bottomPadding),
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            rotateGesturesEnabled: true,
            tiltGesturesEnabled: true,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{
              Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
            },
            onMapCreated: onMapCreated,
            onCameraMoveStarted: controller.onCameraMoveStarted,
            onCameraMove: controller.onCameraMove,
            onCameraIdle: onMapIdle,
          ),
        ),
      ],
    );
  }
}

class _CurrentLocationButton extends StatelessWidget {
  const _CurrentLocationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Go to current location',
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 5,
        shadowColor: Colors.black38,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 52,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: SvgWidget(svg: AssetSVG.currentLocation),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterPin extends GetView<ChatMapController> {
  const _CenterPin();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatMapController>(
      id: ChatMapController.cameraStateTag,
      builder: (mapController) {
        return Center(
          child: Transform.translate(
            offset: const Offset(0, -26),
            child: SizedBox(
              width: 52,
              height: 64,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 170),
                    opacity: mapController.isCameraMoving ? 0.35 : 0.7,
                    child: Container(
                      width: 12,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 1),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: const [
                          BoxShadow(color: Colors.black38, blurRadius: 5),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 170),
                    curve: Curves.easeOutCubic,
                    offset: Offset(0, mapController.isCameraMoving ? -0.16 : 0),
                    child: _AvatarMapPin(imageUrl: mapController.userAvatarUrl),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AvatarMapPin extends StatelessWidget {
  const _AvatarMapPin({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final profileImage = imageUrl;

    return SizedBox(
      width: 52,
      height: 58,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 35,
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 17,
                height: 17,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4)],
                ),
              ),
            ),
          ),
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4)],
            ),
            child: ClipOval(
              child: profileImage != null && profileImage.isNotEmpty
                  ? CustomCachedImage(
                      image: profileImage,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                    )
                  : ColoredBox(
                      color: Theme.of(context).colorScheme.primary,
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedLocationTile extends StatelessWidget {
  const _SelectedLocationTile({required this.controller});

  final ChatMapController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        margin: const .symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: .all(color: AppColors.primary, width: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          minTileHeight: 72,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 0,
          ),

          leading: CircleAvatar(
            radius: 23,
            backgroundColor: AppColors.primary,
            child: Icon(
              controller.isUsingCurrentLocation
                  ? Icons.gps_fixed
                  : Icons.location_on_rounded,
              color: AppColors.white,
            ),
          ),

          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                text: controller.locationTitle,
                maxLine: 1,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                enableResponsive: false,
              ),

              const Gap(6),

              AppText(
                text: controller.locationSubtitle,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
                fontSize: 14,
                maxLine: 2,
                enableResponsive: false,
              ),
            ],
          ),

          trailing: SvgWidget(svg: AssetSVG.chatSend, width: 22, height: 22),

          onTap: controller.selectedChatLocation == null
              ? null
              : () =>
                    Navigator.of(context).pop(controller.selectedChatLocation),
        ),
      ),
    );
  }
}
