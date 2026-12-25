import 'dart:convert';

class RecentChatFile {
  final String id;
  final String name;
  final String? localPath;
  final String? remoteUrl;
  final String? mimeType;
  final int size;
  final DateTime lastUsedAt;
  RecentChatFile({
    required this.id,
    required this.name,
    this.localPath,
    this.remoteUrl,
    this.mimeType,
    required this.size,
    required this.lastUsedAt,
  });

  RecentChatFile copyWith({
    String? id,
    String? name,
    String? localPath,
    String? remoteUrl,
    String? mimeType,
    int? size,
    DateTime? lastUsedAt,
  }) {
    return RecentChatFile(
      id: id ?? this.id,
      name: name ?? this.name,
      localPath: localPath ?? this.localPath,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'localPath': localPath,
      'remoteUrl': remoteUrl,
      'mimeType': mimeType,
      'size': size,
      'lastUsedAt': lastUsedAt.millisecondsSinceEpoch,
    };
  }

  factory RecentChatFile.fromMap(Map<String, dynamic> map) {
    return RecentChatFile(
      id: map['id'] as String,
      name: map['name'] as String,
      localPath: map['localPath'] != null ? map['localPath'] as String : null,
      remoteUrl: map['remoteUrl'] != null ? map['remoteUrl'] as String : null,
      mimeType: map['mimeType'] != null ? map['mimeType'] as String : null,
      size: map['size'] as int,
      lastUsedAt: DateTime.fromMillisecondsSinceEpoch(map['lastUsedAt'] as int),
    );
  }

  String toJson() => json.encode(toMap());

  factory RecentChatFile.fromJson(String source) =>
      RecentChatFile.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'RecentChatFile(id: $id, name: $name, localPath: $localPath, remoteUrl: $remoteUrl, mimeType: $mimeType, size: $size, lastUsedAt: $lastUsedAt)';
  }

  @override
  bool operator ==(covariant RecentChatFile other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.localPath == localPath &&
        other.remoteUrl == remoteUrl &&
        other.mimeType == mimeType &&
        other.size == size &&
        other.lastUsedAt == lastUsedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        localPath.hashCode ^
        remoteUrl.hashCode ^
        mimeType.hashCode ^
        size.hashCode ^
        lastUsedAt.hashCode;
  }
}
