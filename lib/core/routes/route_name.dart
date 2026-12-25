//  Project's Modules
const _features = '/features';
const _auth = '$_features/auth';
const _place = '$_features/place';
const _moment = '$_features/moment';
const _user = '$_features/user';
const _area = '$_features/area';
const _search = '$_features/search';
const _category = '$_features/category';
const _review = '$_features/review';
const _base = '$_features/app/base';
const _account = '$_features/app/account';
const _home = '$_features/app/home';
const _map = '$_features/app/map';
const _chat = '$_features/app/chat';
const _explore = '$_features/app/explore';

abstract final class RouteName {
  static const splashScreen = '/';

  // base
  static const baseScreen = '$_base/base_screen';

  // auth
  static const loginRegisterScreen = '$_auth/login_register_screen';
  static const otpScreen = '$_auth/otp_screen';
  static const registerScreen = '$_auth/register_screen';
  static const forgotPasswordScreen = '$_auth/forgot_password_screen';
  static const otpForgotPasswordScreen = '$_auth/otp_forgot_password_screen';
  static const recoverOldAccountScreen = '$_auth/recover_old_account_screen';
  static const resetPasswordScreen = '$_auth/reset_password_screen';

  // place
  static const accommodationScreen = '$_place/accommodation_screen';
  static const mediaDetailScreen = '$_place/media_detail_screen';
  static const specialAttractionDetailScreen =
      '$_place/special_attraction_detail_screen';
  static const accommodationDetailScreen =
      '$_place/accommodation_detail_screen';
  static const allSpecialAttractionScreen =
      '$_place/all_special_attraction_screen';
  static const rentalScreen = '$_place/rental_screen';
  static const attractionScreen = '$_place/attraction_screen';
  static const allHotelScreen = '$_place/all_hotel_screen';
  static const allMomentScreen = '$_place/all_moment_screen';
  static const nonBusinessScreen = '$_place/non_business_screen';
  static const allMomentInPlaceScreen = '$_place/all_moment_in_place_screen';
  static const listNearbyPlaceScreen = '$_place/list_nearby_place_screen';

  //  review
  static const reviewScreen = '$_review/review_screen';
  static const listReviewScreen = '$_review/list_review_screen';

  //  home
  // static const listBannerScreen = '$_home/list_banner_screen';
  static const bannerDetailScreen = '$_home/banner_detail_screen';
  static const searchProvinceScreen = '$_home/search_province_screen';
  static const listPlaceScreen = '$_home/list_place_screen';
  static const listMomentScreen = '$_home/list_moment_screen';
  static const listAllCategoryScreen = '$_home/list_all_category_screen';

  //  explore
  static const viewAllTrendingPlacesScreen =
      '$_explore/view_all_trending_places_screen';
  static const viewAllHighlightPlacesScreen =
      '$_explore/view_all_highlight_places_screen';
  static const viewAllPromotionOfferPlacesScreen =
      '$_explore/view_all_promotion_offer_places_screen';
  static const viewAllSummerVocationPlacesScreen =
      '$_explore/view_all_summer_vocation_places_screen';
  static const viewAllPeopleReviewPlacesScreen =
      '$_explore/view_all_people_review_places_screen';
  static const viewAllEventsScreen = '$_explore/view_all_events_screen';

  //  event
  static const eventDetailScreen = '$_explore/event_detail_screen';

  //  area
  static const islandDetailScreen = '$_area/island_detail_screen';

  //  search
  static const searchSuggestionScreen = '$_search/search_suggestion_screen';

  //  category
  static const categoryDetailScreen = '$_category/category_detail_screen';
  static const editCategoryScreen = '$_category/edit_category_screen';

  //  view moment
  static const viewVideoMomentScreen =
      '$_moment/view_moment/view_video_moment_screen';
  static const noTransitionViewVideoMomentScreen =
      '$_moment/view_moment/no_transition_view_video_moment_screen';
  static const viewPostMomentScreen =
      '$_moment/view_moment/view_post_moment_screen';
  // static const noTransitionViewPostMomentScreen =
  //     '$_moment/view_moment/no_transition_view_post_moment_screen';

  //  manage moment
  static const postMomentScreen = '$_moment/manage_moment/post_moment_screen';
  static const postAsPostMomentDetailScreen =
      '$_moment/manage_moment/post_as_post_moment_detail_screen';
  static const editAsPostMomentDetailScreen =
      '$_moment/manage_moment/edit_as_post_moment_detail_screen';
  static const editAsVideoMomentDetailScreen =
      '$_moment/manage_moment/edit_as_video_moment_detail_screen';
  static const postAsVideoMomentDetailScreen =
      '$_moment/manage_moment/post_as_video_moment_detail_screen';
  static const viewPickedVideoScreen =
      '$_moment/manage_moment/view_picked_video_screen';
  static const videoTrimmingScreen =
      '$_moment/manage_moment/video_trimming_screen';
  static const videoCoverPickerScreen =
      '$_moment/manage_moment/video_cover_picker_screen';
  static const mentionPlaceScreen =
      '$_moment/manage_moment/mention_place_screen';

  //  account
  static const accountScreen = '$_account/account_screen';
  static const settingScreen = '$_account/setting_screen';
  static const userInfoScreen = '$_account/user_info_screen';
  static const termConditionScreen = '$_account/term_condition_screen';
  static const addChangePasswordScreen = '$_account/add_change_password_screen';
  static const addChangeEmailPhoneScreen =
      '$_account/add_change_email_phone_screen';
  static const confirmOtpScreen = '$_account/confirm_otp_screen';
  static const confirmPhoneOrEmailScreen =
      '$_account/confirm_phone_or_email_screen';
  static const settingResetPasswordScreen =
      '$_account/setting_reset_password_screen';

  //  user
  static const viewProfileScreen = '$_user/view_profile_screen';
  static const followScreen = '$_user/follow_screen';

  //  map
  static const mapSearchScreen = '$_map/map_search_screen';

  // chat
  static const chatScreen = '$_chat/chat_screen';
}
