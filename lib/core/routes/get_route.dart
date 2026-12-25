import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:travel_project/features/app/home/views/screens/list_all_category_screen.dart';
import 'route.dart';

class GetRoute {
  const GetRoute._();

  static final getPages = <GetPage>[
    // GetPage(
    //   name: RouteName.splashScreen,
    //   page: () => SplashScreen(),
    //   transition: .topLevel,
    // ),

    /// * Auth
    GetPage(
      name: RouteName.loginRegisterScreen,
      page: () => LoginRegisterScreen(),
      binding: LoginRegisterBinding(),
    ),
    GetPage(
      name: RouteName.otpScreen,
      page: () => OtpScreen(),
      binding: OtpBinding(),
    ),
    GetPage(
      name: RouteName.registerScreen,
      page: () => RegisterScreen(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: RouteName.forgotPasswordScreen,
      page: () => ForgotPasswordScreen(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: RouteName.otpForgotPasswordScreen,
      page: () => OtpForgotPasswordScreen(),
      binding: OtpForgotPasswordBinding(),
    ),
    GetPage(
      name: RouteName.resetPasswordScreen,
      page: () => ResetPasswordScreen(),
      binding: ResetPasswordBinding(),
    ),

    /// *  Normal Account
    GetPage(
      name: RouteName.baseScreen,
      page: () => BaseScreen(),
      transition: .topLevel,
      bindings: [BaseBinding(), ConversationBinding()],
    ),

    GetPage(
      name: RouteName.searchProvinceScreen,
      page: () => SearchProvinceScreen(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.searchSuggestionScreen,
      page: () => SearchSuggestionScreen(),
      binding: SearchSuggestionBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.islandDetailScreen,
      page: () => IslandDetailScreen(),
      binding: IslandDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    // GetPage(
    //   name: RouteName.accommodationScreen,
    //   page: () => AccommodationScreen(),
    //   binding: AccommodationBinding(),
    // ),
    GetPage(
      name: RouteName.mediaDetailScreen,
      page: () => MediaDetailScreen(),
      binding: MediaDetailBinding(),
    ),

    GetPage(
      name: RouteName.specialAttractionDetailScreen,
      page: () => SpecialAttractionDetailScreen(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.accommodationDetailScreen,
      page: () => AccommodationDetailScreen(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.allSpecialAttractionScreen,
      page: () => AllSpecialAttractionScreen(),
      middlewares: [AuthMiddleWare()],
    ),

    // GetPage(
    //   name: RouteName.rentalScreen,
    //   page: () => RentalScreen(),
    //   binding: RentalBinding(),
    // ),

    // GetPage(
    //   name: RouteName.attractionScreen,
    //   page: () => AttractionScreen(),
    //   binding: AttractionBinding(),
    // ),
    GetPage(
      name: RouteName.listReviewScreen,
      page: () => ListReviewScreen(),
      middlewares: [AuthMiddleWare()],
    ),

    // GetPage(name: RouteName.allHotelScreen, page: () => AllHotelScreen()),

    // GetPage(name: RouteName.allMomentScreen, page: () => AllMomentScreen()),
    GetPage(
      name: RouteName.allMomentInPlaceScreen,
      page: () => AllMomentInPlaceScreen(),
      binding: AllMomentInPlaceBinding(),
      transition: .noTransition,
      transitionDuration: .zero,
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      page: () => const InstagramBackSwipe(child: NonBusinessScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.nonBusinessScreen,
      binding: NonBusinessBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.mapSearchScreen,
      transition: Transition.fadeIn,
      transitionDuration: Duration(milliseconds: 300),
      page: () => MapSearchScreen(),
      binding: MapSearchBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      page: () => const InstagramBackSwipe(child: CategoryDetailScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.categoryDetailScreen,
      bindings: [CategoryBinding(), SearchProvinceBinding()],
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.editCategoryScreen,
      page: () => EditCategoryScreen(),
      binding: EditCategoryBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    // GetPage(name: RouteName.listBannerScreen, page: () => ListBannerScreen()),
    GetPage(
      name: RouteName.bannerDetailScreen,
      page: () => BannerDetailScreen(),
      binding: BannerDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    // ======== Same
    GetPage(
      page: () => const InstagramBackSwipe(child: ViewPostMomentScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewPostMomentScreen,
      binding: ViewPostMomentBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    // GetPage(
    //   name: RouteName.noTransitionViewPostMomentScreen,
    //   page: () => ViewPostMomentScreen(),
    //   transition: .noTransition,
    //   binding: ViewPostMomentBinding(),
    //   middlewares: [AuthMiddleWare()],
    // ),
    // ========

    //  Moment
    // ======== Same
    GetPage(
      page: () => const InstagramBackSwipe(child: ViewVideoMomentScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewVideoMomentScreen,
      binding: ViewVideoMomentBinding(),
      middlewares: [AuthMiddleWare()],
      transitionDuration: .zero,
    ),

    GetPage(
      page: () => const InstagramBackSwipe(child: ViewVideoMomentScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.noTransitionViewVideoMomentScreen,
      binding: ViewVideoMomentBinding(),
      transition: .noTransition,
      middlewares: [AuthMiddleWare()],
    ),

    // ========
    GetPage(
      name: RouteName.postMomentScreen,
      page: () => PostMomentScreen(),
      binding: PostMomentBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.postAsPostMomentDetailScreen,
      page: () => PostAsPostMomentDetailScreen(),
      binding: PostAsPostMomentDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.editAsPostMomentDetailScreen,
      page: () => EditAsPostMomentDetailScreen(),
      binding: EditAsPostMomentDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.editAsVideoMomentDetailScreen,
      page: () => EditAsVideoMomentDetailScreen(),
      binding: EditAsVideoMomentDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    GetPage(
      name: RouteName.postAsVideoMomentDetailScreen,
      page: () => PostAsVideoMomentDetailScreen(),
      binding: PostAsVideoMomentDetailBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.mentionPlaceScreen,
      page: () => MentionPlaceScreen(),
      binding: MentionPlaceBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.viewPickedVideoScreen,
      page: () => ViewPickedVideoScreen(),
      binding: ViewPickedVideoBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.videoTrimmingScreen,
      page: () => VideoTrimmingScreen(),
      binding: VideoTrimmigBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.videoCoverPickerScreen,
      page: () => VideoCoverPickerScreen(),
      binding: VideoCoverPickerBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.settingScreen,
      page: () => SettingScreen(),
      binding: SettingBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.followScreen,
      page: () => FollowScreen(),
      binding: FollowBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.userInfoScreen,
      page: () => UserInfoScreen(),
      binding: UserInfoBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.termConditionScreen,
      page: () => TermConditionScreen(),
    ),

    GetPage(
      name: RouteName.addChangePasswordScreen,
      page: () => AddChangePasswordScreen(),
      binding: AddChangePasswordBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.addChangeEmailPhoneScreen,
      page: () => AddChangeEmailPhoneScreen(),
      binding: AddChangeEmailPhoneBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.confirmOtpScreen,
      page: () => ConfirmOtpScreen(),
      binding: ConfirmOtpBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.confirmPhoneOrEmailScreen,
      page: () => ConfirmPhoneOrEmailScreen(),
      binding: ConfirmPhoneOrEmailBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.settingResetPasswordScreen,
      page: () => SettingResetPasswordScreen(),
      binding: SettingResetPasswordBinding(),
    ),

    GetPage(
      page: () => const InstagramBackSwipe(child: ViewProfileScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewProfileScreen,
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      page: () =>
          const InstagramBackSwipe(child: AccountScreen(isWithBack: true)),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.accountScreen,
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.reviewScreen,
      page: () => ReviewScreen(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.listNearbyPlaceScreen,
      page: () => ListNearbyPlaceScreen(),
      transition: .noTransition,
      transitionDuration: .zero,
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      name: RouteName.listPlaceScreen,
      page: () => ListPlaceScreen(),
      binding: ListPlaceBinding(),
      middlewares: [AuthMiddleWare()],
    ),

    GetPage(
      page: () => InstagramBackSwipe(child: const ListMomentScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.listMomentScreen,
      binding: ListMomentBinding(),
      middlewares: [AuthMiddleWare()],
    ),
    // Chat
    GetPage(
      name: RouteName.chatScreen,
      page: () => ChatScreen(),
      binding: ChatBinding(),
    ),

    //  Explore
    GetPage(
      page: () =>
          InstagramBackSwipe(child: const ViewAllTrendingPlacesScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllTrendingPlacesScreen,
      binding: TrendingPlacesBinding(),
    ),
    GetPage(
      page: () =>
          InstagramBackSwipe(child: const ViewAllHighlightPlacesScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllHighlightPlacesScreen,
    ),

    GetPage(
      page: () =>
          InstagramBackSwipe(child: const ViewAllPromotionOfferPlacesScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllPromotionOfferPlacesScreen,
    ),

    GetPage(
      page: () =>
          InstagramBackSwipe(child: const ViewAllSummerVocationPlacesScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllSummerVocationPlacesScreen,
    ),

    GetPage(
      page: () =>
          InstagramBackSwipe(child: const ViewAllPeopleReviewPlacesScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllPeopleReviewPlacesScreen,
      binding: PeopleReviewBinding(),
    ),

    GetPage(
      page: () => InstagramBackSwipe(child: ViewAllEventsScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.viewAllEventsScreen,
    ),

    GetPage(
      page: () => InstagramBackSwipe(child: const EventDetailScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.eventDetailScreen,
    ),

    GetPage(
      page: () => const InstagramBackSwipe(child: ListAllCategoryScreen()),
      customTransition: InstagramTransition(),
      popGesture: false,
      name: RouteName.listAllCategoryScreen,
    ),

    /// *  Business Account
  ];
}

class InstagramTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) => CupertinoPageTransition(
        primaryRouteAnimation: animation,
        secondaryRouteAnimation: secondaryAnimation,
        linearTransition: Navigator.of(context).userGestureInProgress,
        child: child!,
      ),
    );
  }
}

class InstagramBackSwipe extends StatefulWidget {
  final Widget child;
  const InstagramBackSwipe({super.key, required this.child});

  @override
  State<InstagramBackSwipe> createState() => _InstagramBackSwipeState();
}

class _InstagramBackSwipeState extends State<InstagramBackSwipe> {
  _BackDrag? _drag;
  bool _viaOverscroll = false;

  double get _width => context.size?.width ?? MediaQuery.of(context).size.width;

  _BackDrag? _begin() {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    if (route == null ||
        !navigator.canPop() ||
        navigator.userGestureInProgress ||
        !route.isCurrent ||
        route.animation?.status != AnimationStatus.completed) {
      return null;
    }
    // ignore: invalid_use_of_protected_member
    final controller = route.controller;
    if (controller == null) return null;
    return _BackDrag(navigator, controller);
  }

  // Non-scrollable areas and vertical lists: normal drag recognizer.
  void _onStart(DragStartDetails d) => _drag = _begin();
  void _onUpdate(DragUpdateDetails d) =>
      _drag?.update((d.primaryDelta ?? 0) / _width);
  void _onEnd(DragEndDetails d) {
    _drag?.end(d.velocity.pixelsPerSecond.dx / _width);
    _drag = null;
  }

  void _onCancel() {
    _drag?.end(0);
    _drag = null;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.horizontal) return false;

    if (n is OverscrollNotification &&
        n.overscroll < 0 &&
        n.dragDetails != null) {
      if (_drag == null) {
        _drag = _begin();
        _viaOverscroll = _drag != null;
      }
      if (_viaOverscroll) _drag?.update(-n.overscroll / _width);
    } else if (n is ScrollEndNotification && _viaOverscroll) {
      final vx = n.dragDetails?.velocity.pixelsPerSecond.dx ?? 0;
      _drag?.end(vx / _width);
      _drag = null;
      _viaOverscroll = false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: {
        HorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              HorizontalDragGestureRecognizer
            >(
              () => HorizontalDragGestureRecognizer(debugOwner: this),
              (r) => r
                ..onStart = _onStart
                ..onUpdate = _onUpdate
                ..onEnd = _onEnd
                ..onCancel = _onCancel,
            ),
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      ),
    );
  }
}

/// Same idea as Flutter's internal CupertinoBackGestureController.
class _BackDrag {
  final NavigatorState navigator;
  final AnimationController controller;

  _BackDrag(this.navigator, this.controller) {
    navigator.didStartUserGesture();
  }

  void update(double delta) {
    controller.value -= delta; // dragging right lowers the value
  }

  void end(double velocity) {
    // velocity is in "screen widths per second", positive = rightward
    final close = velocity.abs() > 1.0 ? velocity > 0 : controller.value < 0.5;

    if (close) {
      navigator.pop();
      if (controller.isAnimating) {
        controller.animateBack(
          0.0,
          duration: Duration(
            milliseconds: (controller.value * 350).round().clamp(1, 350),
          ),
          curve: Curves.easeOutCubic,
        );
      }
    } else {
      controller.animateTo(
        1.0,
        duration: Duration(
          milliseconds: ((1 - controller.value) * 350).round().clamp(1, 350),
        ),
        curve: Curves.easeOutCubic,
      );
    }

    if (controller.isAnimating) {
      late AnimationStatusListener listener;
      listener = (status) {
        navigator.didStopUserGesture();
        controller.removeStatusListener(listener);
      };
      controller.addStatusListener(listener);
    } else {
      navigator.didStopUserGesture();
    }
  }
}
