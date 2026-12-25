import 'package:travel_project/features/province/models/single_media_model.dart';

class EventBackgroundModel {
  String? id;
  String? name;
  WallpaperModel? wallpaper;

  EventBackgroundModel({this.id, this.name, this.wallpaper});

  factory EventBackgroundModel.fromMap(Map<String, dynamic> map) {
    return EventBackgroundModel(
      id: map['_id'],
      name: map['name'],
      wallpaper: map['wallpaper'] != null
          ? WallpaperModel.fromMap(map['wallpaper'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {'_id': id, 'name': name, 'wallpaper': wallpaper?.toMap()};
  }

  EventBackgroundModel copyWith({
    String? id,
    String? name,
    WallpaperModel? wallpaper,
  }) {
    return EventBackgroundModel(
      id: id ?? this.id,
      name: name ?? this.name,
      wallpaper: wallpaper ?? this.wallpaper,
    );
  }
}

class WallpaperModel {
  SingleMediaModel? light;
  SingleMediaModel? dark;

  WallpaperModel({this.light, this.dark});

  factory WallpaperModel.fromMap(Map<String, dynamic> map) {
    return WallpaperModel(
      light: map['light'] != null
          ? SingleMediaModel.fromJson(map['light'])
          : null,
      dark: map['dark'] != null ? SingleMediaModel.fromJson(map['dark']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {'light': light?.toJson(), 'dark': dark?.toJson()};
  }
}
