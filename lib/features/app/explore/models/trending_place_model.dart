import '../../../place/models/place_model.dart';

class TrendingPlaceModel {
  int? rank;
  double? score;
  PlaceModel? place;

  TrendingPlaceModel({this.rank, this.score, this.place});

  factory TrendingPlaceModel.fromMap(Map<String, dynamic> map) {
    return TrendingPlaceModel(
      rank: map['rank'] != null ? int.parse(map['rank'].toString()) : null,
      score: map['score'] != null
          ? double.parse(map['score'].toString())
          : null,
      place: map['place'] != null ? PlaceModel.fromMap(map['place']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {'rank': rank, 'score': score, 'place': place?.toMap()};
  }

  TrendingPlaceModel copyWith({int? rank, double? score, PlaceModel? place}) {
    return TrendingPlaceModel(
      rank: rank ?? this.rank,
      score: score ?? this.score,
      place: place ?? this.place,
    );
  }
}
