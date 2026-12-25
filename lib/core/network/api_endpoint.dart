import 'package:travel_project/core/env/app_env.dart';

abstract final class ApiEndPoint {
  const ApiEndPoint._();

  static final baseUrl = AppEnv.baseUrl;

  static final baseMediaUrl = AppEnv.baseMediaUrl;

  //  Auth
  static const login =
      '/app/auth/login'; //  login by username, phone, or email with password
  //  register new user
  static const registerWithEmail = '/app/auth/register_email';
  static const verifyEmailOTP = '/app/auth/verify_register_email';
  static const registerWithPhone = '/app/auth/register_phone';
  static const verifyPhoneOTP = '/app/auth/verify_register_phone';
  // suggest usernames which available to use
  static const usernameSuggestion = '/app/auth/check_username';
  static const setUserInfo = '/app/auth/user_info';
  // social (google, apple)
  static const oAuthSignIn = '/app/auth/oauth';
  static const oAuthSetUserInfo = '/app/auth/oauth_username';
  static const refreshToken = '/app/token/refresh';

  //  forget password
  static const forgetPasswordByPhone = '/app/auth/forget_phone';
  static const forgetPasswordVerifyPhoneOTP = '/app/auth/forget_verify_phone';
  static const forgetPasswordSetNewPassword = '/app/auth/forget_set_password';
  static const forgetPasswordByEmail = '/app/auth/forget_email';
  static const forgetPasswordVerifyEmailOTP = '/app/auth/forget_verify_email';
  //  fill lack info in home screen  (Dialog pop up)
  static const lackDobGender = '/app/auth/less_info/user_info';
  //  fill lack info in account screen  (Bottom Sheet pop up)
  static const lackUsernamePassword = '/app/auth/less_info/user_auth';

  //  Setting
  //  add or change phone
  static const requestPhoneOTP2AddOrChangePhone =
      '/app/auth/account/change-phone';
  static const verifyPhoneOTP2AddOrChangePhone =
      '/app/auth/account/verify-change-phone';
  //  add or change email
  static const requestEmailOTP2AddOrChangeEmail =
      '/app/auth/account/change-email';
  static const verifyEmailOTP2AddOrChangeEmail =
      '/app/auth/account/verify-change-email';
  // add and change password
  static const addPassword = '/app/auth/account/set-password';
  static const changePassword = '/app/auth/account/change-password';
  //  reset password by phone
  static const requestPhoneOTP2ResetPassword =
      '/app/auth/account/reset-password/request';
  static const verifyPhoneOTP2ResetPassword =
      '/app/auth/account/reset-password/verify';
  //  reset password by email
  static const requestEmailOTP2ResetPassword =
      '/app/auth/account/reset-password/request-email';
  static const verifyEmailOTP2ResetPassword =
      '/app/auth/account/reset-password/verify-email';
  static const resetPasswordAfterVerifyingOTP =
      '/app/auth/account/reset-password/set';
  //  link or unlink with social (google, apple)
  static const toggleLinkSocial = '/app/auth/account/social-provider';

  // Home Screen
  static const getProvinces = '/app/screen/province';
  static const getEventBackground = '/app/screen/theme/event/active';
  static const getCategories = '/app/screen/home/dashboard';
  static const getCurrentProvince = '/app/screen/home/current-location';
  static const getPlaces = '/app/screen/home/places';
  static const getAreas = '/app/screen/home/areas';
  static const getMoments = '/app/screen/home/feeds';

  // user
  static const getMyInfo = '/app/profile/me';
  static const userInfo = '/app/profile/users';
  static const getFollowing = '/app/profile/users/followings';
  static const getFollowers = '/app/profile/users/followers';
  static const uploadUserProfile = '/app/profile/users/image';
  static const follow = '/app/profile/users/follow';
  static const unFollow = '/app/profile/users/unfollow';
  static const removeFollow = '/app/profile/users/remove-follower';
  static const toggleSavePlace = '/app/profile/users/places/save';
  static const getPlaceReviewByUserID = '/app/profile/users/review-list';
  static const getMomentByUserID = '/app/profile/users/moment-list';
  static const getSavedPlaceInUserProfile = '/app/profile/users/saved-places';

  //  Places
  static const searchPlace = '/app/screen/places/search';
  static const getPlaceDetail = '/app/screen/places/profile';
  static const getMomentsInPlaceDetail = '/app/screen/places/profile/moments';
  static const getNearbyPlaces = '/app/screen/places/nearby';
  static const placeReviews = '/app/screen/places/reviews';
  static const helpfulReview = '/app/screen/places/reviews/helpful';
  static const viewReviews = '/app/screen/places/reviews/view';
  static const launchToExternalMapCount = '/app/screen/places/direction';
  static const viewPlaceDetailCount = '/app/screen/places/click';

  //  Moments
  static const moment = '/app/screen/moments';
  static const momentDetail = '/app/screen/moments/detail';
  static const getPlacesToMention = '/app/screen/moments/mention-places';
  static const getHashTagsToMention = '/app/screen/hashtags/suggestions';
  static const getUsersToMention = '/app/screen/moments/users';
  static const interaction = '/app/screen/moments/interaction';
  static const getRepostUserByMomentID = '/app/screen/moments/reposts/users';
  static const commentOrReply = '/app/screen/moments/comments';
  static const commentReaction = '/app/screen/moments/comments/reaction';
  static const commentTogglePin = '/app/screen/moments/comments/pin';
  static const increaseMomentViewCount = '/app/screen/moments/view';
  static const togglePinMoment = '/app/screen/moments/pin';

  //  Category
  static const getCategoryDetail = '/app/screen/category/landing';
  static const getPlaceInCategory = '/app/screen/category/places';
  static const reorderCategory = '/app/screen/category/reorder';

  // Banner
  static const getBanners = '/app/screen/banner';

  // Area
  static const getAreaDetail = '/app/screen/area/detail';
  static const getMomentInArea = '/app/screen/area/moments';
  static const getPlacesInArea = '/app/screen/area/places';

  // App Setting
  static const getAppSetting = '/app/settings';

  // Explore
  static const getTrendingPlaces = '/app/screen/places/trending';
  static const getTrendingCategories = '/app/screen/places/trending/categories';
  static const getPeopleReviews = '/app/screen/reviews/useful';
}
