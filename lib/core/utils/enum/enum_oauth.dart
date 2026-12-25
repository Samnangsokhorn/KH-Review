enum EnumOAuth { google, apple }

extension MyOAuth on EnumOAuth {
  String get value {
    switch (this) {
      case .apple:
        return 'apple';
      case .google:
        return 'google';
    }
  }

  bool get isAppleSignIn => this == .apple;

  bool get isGoogleSignIn => this == .google;
}
