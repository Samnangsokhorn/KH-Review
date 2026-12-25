import 'package:get/get.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import '../account.dart';

class UserInfoController extends GetxController {
  late String tag;

  late TextEditingController usernameCtl;
  late TextEditingController bioCtl;
  late TextEditingController nicknameCtl;
  late TextEditingController dobCtl;
  late Rx<TextEditingController> genderCtl;
  late Rx<TextEditingController> provinceCtl;

  ProvinceModel? selectedProvince;

  RxInt bioLetterCount = 250.obs;
  int maxBioLetterCount = 250;

  final storageService = Get.find<StorageService>();
  final accountRepository = AccountRepository();

  late UsernameSuggestionController usernameSuggestionCtl;

  bool get isChanged {
    return usernameCtl.text != UserService.instance.myUserModel?.userName ||
        bioCtl.text != UserService.instance.myUserModel?.bio ||
        nicknameCtl.text != UserService.instance.myUserModel?.nickname ||
        dobCtl.text !=
            DateUtil.formatMDY(UserService.instance.myUserModel?.dob) ||
        genderCtl.value.text != UserService.instance.myUserModel?.gender ||
        provinceCtl.value.text != provinceByLocale;
  }

  bool get isRequiredFieldNotEmpty {
    return usernameCtl.text.isNotEmpty && nicknameCtl.text.isNotEmpty;
  }

  bool get isValidUsernameToChange {
    return usernameSuggestionCtl.listUserNameSuggestion.isEmpty;
  }

  String get provinceByLocale => checkNull(
    AppTranslationController.find.isENG
        ? UserService.instance.myUserModel?.addressDetailModel?.provinceEn
        : UserService.instance.myUserModel?.addressDetailModel?.provinceKh,
  );

  RxBool showUsernameHelper = false.obs;
  RxBool showNicknameHelper = false.obs;

  final usernameFocusNode = FocusNode();
  final bioFocusNode = FocusNode();
  final nicknameFocusNode = FocusNode();

  late DebounceUtil usernameDebouncer;
  RxString validateUsername = ''.obs;

  @override
  void onInit() {
    tag = TagUtil.create(
      'my-account-${AuthenticationService.instance.currentSessionTag}',
    );
    usernameCtl = TextEditingController(
      text: UserService.instance.myUserModel?.userName,
    );
    usernameSuggestionCtl =
        Get.put(
          tag: TagUtil.create('update-profile'),
          UsernameSuggestionController(usernameController: usernameCtl),
        )..addListener(() {
          update();
        });

    usernameDebouncer = DebounceUtil(
      controller: usernameCtl,
      onActive: () {
        validateUsername.value = ValidatorUtil.username(usernameCtl.text) ?? '';
        update();
        if (usernameCtl.text.length >= 3) {
          usernameSuggestionCtl.refreshUsernameSuggestion();
        } else {
          usernameSuggestionCtl.resetSuggestionState();
        }
      },
    );

    usernameFocusNode.addListener(() {
      if (showUsernameHelper.value) return;
      if (usernameFocusNode.hasFocus) {
        showUsernameHelper(true);
      }
    });

    bioCtl = TextEditingController(text: UserService.instance.myUserModel?.bio);

    nicknameCtl =
        TextEditingController(text: UserService.instance.myUserModel?.nickname)
          ..addListener(() {
            update();
          });
    nicknameFocusNode.addListener(() {
      if (showNicknameHelper.value) return;
      if (nicknameFocusNode.hasFocus) {
        showNicknameHelper(true);
      }
    });

    dobCtl =
        TextEditingController(
          text: DateUtil.formatMDY(UserService.instance.myUserModel?.dob),
        )..addListener(() {
          update();
        });
    genderCtl = TextEditingController(
      text: UserService.instance.myUserModel?.gender,
    ).obs;
    genderCtl.value.addListener(() {
      update();
    });
    provinceCtl = TextEditingController(text: provinceByLocale).obs;
    provinceCtl.value.addListener(() {
      update();
    });
    bioLetterCount.value = maxBioLetterCount - bioCtl.text.length;
    bioCtl.addListener(_countBioLetter);
    super.onInit();
  }

  @override
  void onClose() {
    bioCtl.removeListener(_countBioLetter);
    usernameCtl.dispose();
    bioCtl.dispose();
    nicknameCtl.dispose();
    genderCtl.value.dispose();
    dobCtl.dispose();
    provinceCtl.value.dispose();
    usernameFocusNode.dispose();
    nicknameFocusNode.dispose();
    bioFocusNode.dispose();
    usernameDebouncer.dispose();
    super.onClose();
  }

  void _countBioLetter() {
    bioLetterCount(maxBioLetterCount - bioCtl.text.length);
    update();
  }

  Future<void> updateUserInfo() async {
    try {
      DialogLoader.show();
      final res = await accountRepository.updateUserProfile(
        userID: checkNull(UserService.instance.myUserModel?.sId),
        username: usernameCtl.text,
        nickname: nicknameCtl.value.text,
        bio: bioCtl.text,
        gender: genderCtl.value.text,
        provinceID: selectedProvince?.provinceId,
        dob: dobCtl.text,
      );

      res.handle(
        onSuccess: (data) {
          final user = data['data'] as Map<String, dynamic>?;
          if (user != null) {
            final userModel = UserModel.fromMap(user);
            UserService.instance.setMyUserModel = userModel;
            routeBack();
            Future.delayed(Duration(milliseconds: 300), () {
              AppToast.show('You\'ve updated your profile.');
            });
          }
        },
      );
    } finally {
      DialogLoader.hide();
    }
  }
}
