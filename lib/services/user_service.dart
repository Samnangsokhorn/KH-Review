import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/user/view_models/repository/user_repository.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/core/utils/helper.dart';

// user service uses to manage user's resources to make sure that every loaded user
// might changes (state) effect every screens in the whole app. so that we need a single ton class.
// even logging in user will also be stored in this instance.
class UserService {
  UserService._internal();

  static final UserService _instance = UserService._internal();

  static UserService get instance => _instance;

  final _userRepo = UserRepository();

  UserModel? _myUserModel;
  UserModel? get myUserModel => _myUserModel;

  bool _showFillDobGender = false;
  bool get showFillDobGender => _showFillDobGender;

  set setMyUserModel(UserModel user) {
    _myUserModel = user;
  }

  set setShowFillDobGender(bool value) {
    _showFillDobGender = value;
  }

  Future<void> getMyInfo() async {
    if (AuthenticationService.instance.isAuthenticated) {
      try {
        final res = await _userRepo.getMyInfo();
        res.handle(
          onSuccess: (data) {
            Map<String, dynamic>? user = data['data']?['user'];
            if (user != null) {
              setShowFillDobGender =
                  user['gender'] == null || user['dob'] == null;
              setMyUserModel = UserModel.fromMap(user);
              if (myUserModel != null) setUser(myUserModel!);
            }
          },
        );
      } catch (_) {
      } finally {}
    }
  }

  final Map<String, UserModel> _cachedUser = {};

  UserModel getUser(String userID) {
    return _cachedUser[userID] ?? UserModel();
  }

  void setUser(UserModel userModel) {
    final userID = checkNull(userModel.sId);
    if (userID.isEmpty) return;
    _cachedUser[userID] = userModel;
  }

  void removeUser(String userID) {
    if (userID.isEmpty || userID == myUserModel?.sId) return;
    _cachedUser.remove(userID);
  }

  void clear() {
    _myUserModel = null;
    _cachedUser.clear();
  }
}
