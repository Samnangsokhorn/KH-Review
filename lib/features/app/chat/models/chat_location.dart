class ChatLocation {
  const ChatLocation({
    required this.latitude,
    required this.longitude,
    required this.title,
    this.address,
    this.googlePlaceId,
  });

  final double latitude;
  final double longitude;
  final String title;
  final String? address;
  final String? googlePlaceId;

  factory ChatLocation.fromJson(Map<String, dynamic> json) {
    return ChatLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      title: json['title'] as String? ?? 'Location',
      address: json['address'] as String?,
      googlePlaceId: json['googlePlaceId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'title': title,
    'address': address,
    'googlePlaceId': googlePlaceId,
  };
}
