class ImageModel {
  String? original;
  String? large;
  String? medium;
  String? small;

  ImageModel({this.original, this.large, this.medium, this.small});

  factory ImageModel.fromMap(Map<String, dynamic> map) {
    return ImageModel(
      original: map['original'],
      large: map['large'],
      medium: map['medium'],
      small: map['small'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'original': original,
      'large': large,
      'medium': medium,
      'small': small,
    };
  }
}
