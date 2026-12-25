import 'package:travel_project/core/asset/asset_svg.dart';

enum EnumAspectRatio { s1x1, s3x4, s4x3 }

extension MyAspectRatio on EnumAspectRatio {
  double get v {
    switch (this) {
      case .s1x1:
        return 1 / 1;
      case .s3x4:
        return 3 / 4;
      case .s4x3:
        return 4 / 3;
    }
  }

  String get str {
    switch (this) {
      case .s1x1:
        return '1/1';
      case .s3x4:
        return '3/4';
      case .s4x3:
        return '4/3';
    }
  }

  String get icon {
    switch (this) {
      case .s1x1:
        return AssetSVG.aspectRatio11;
      case .s3x4:
        return AssetSVG.aspectRatio34;
      case .s4x3:
        return AssetSVG.aspectRatio43;
    }
  }
}
