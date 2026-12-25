import 'package:get/get.dart';
import 'package:travel_project/features/auth/models/oauth_user.dart';
import '../account.dart';

class SettingController extends GetxController {
  final accountRepo = AccountRepository();

  UserModel? get userModel => UserService.instance.myUserModel;

  Future<void> linkAccountWithGoogle() async {
    OAuthUser? user;
    try {
      DialogLoader.show();
      user = await FirebaseAuthRepository.linkWithGoogle();
    } catch (e) {
      DialogLoader.hide();
      AppToast.show(e.toString(), type: .error);
    } finally {
      if (user != null) {
        try {
          final res = await accountRepo.toggleLinkSocial(
            provider: 'google',
            isLinked: true,
            user: user,
          );

          res.handle(
            onSuccess: (data) {
              AppToast.show('Your account has been linked to Google.');
              final u = data['user'] as Map<String, dynamic>?;
              if (u != null) {
                UserService.instance.setMyUserModel = UserModel.fromMap(u);
              }
            },
            onFailed: (statusCode, data) {
              switch (statusCode) {
                case 409:
                  AppToast.show(
                    'This Google account is already being used by another account.',
                  );
                  break;
              }
            },
          );
        } catch (_) {
        } finally {
          DialogLoader.hide();
          update();
        }
      } else {
        DialogLoader.hide();
      }
    }
  }

  Future<void> linkAccountWithApple() async {
    OAuthUser? user;
    try {
      DialogLoader.show();
      user = await FirebaseAuthRepository.linkWithApple();
    } catch (e) {
      DialogLoader.hide();
      AppToast.show(e.toString(), type: .error);
    } finally {
      if (user != null) {
        try {
          final res = await accountRepo.toggleLinkSocial(
            provider: 'apple',
            isLinked: true,
            user: user,
          );
          res.handle(
            onSuccess: (data) {
              AppToast.show('Your account has been linked to Apple.');
              final u = data['user'] as Map<String, dynamic>?;
              if (u != null) {
                UserService.instance.setMyUserModel = UserModel.fromMap(u);
              }
            },
            onFailed: (statusCode, data) {
              switch (statusCode) {
                case 409:
                  AppToast.show(
                    'This Apple account is already being used by another account.',
                  );
                  break;
              }
            },
          );
        } catch (_) {
        } finally {
          DialogLoader.hide();
          update();
        }
      } else {
        DialogLoader.hide();
      }
    }
  }

  Future<void> unLinkGoogle() async {
    final google = userModel?.google;

    try {
      DialogLoader.show();

      final res = await accountRepo.toggleLinkSocial(
        provider: 'google',
        isLinked: false,
        user: OAuthUser(
          provider: .google,
          idToken: checkNull(google?.id),
          email: google?.email,
        ),
      );
      res.handle(
        onSuccess: (data) {
          AppToast.show('Your account has been unlinked from Google');
          final u = data['user'] as Map<String, dynamic>?;
          if (u != null) {
            UserService.instance.setMyUserModel = UserModel.fromMap(u);
          }
        },
      );
    } finally {
      DialogLoader.hide();
      update();
    }
  }

  Future<void> unLinkApple() async {
    final apple = userModel?.apple;

    try {
      DialogLoader.show();
      final res = await accountRepo.toggleLinkSocial(
        provider: 'apple',
        isLinked: false,
        user: OAuthUser(
          provider: .apple,
          idToken: checkNull(apple?.id),
          email: apple?.email,
        ),
      );

      res.handle(
        onSuccess: (data) {
          AppToast.show('Your account has been unlinked from Apple');
          final u = data['user'] as Map<String, dynamic>?;
          if (u != null) {
            UserService.instance.setMyUserModel = UserModel.fromMap(u);
          }
        },
      );
    } finally {
      DialogLoader.hide();
      update();
    }
  }
}
