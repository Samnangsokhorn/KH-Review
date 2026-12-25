import 'dart:math';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

enum PlaceCategory {
  accommodation('Accommodation', Icons.hotel, Colors.purple),
  attraction('Attraction', Icons.attractions, Colors.green),
  eatery('Eatery', Icons.restaurant, Colors.amber),
  coffeeBakery('Coffee & Bakery', Icons.local_cafe, Color(0xFF8D6E63)),

  evStation('EV Station', Icons.ev_station, Color(0xFF00ACC1)),
  mall('Mall', Icons.shop_2, Colors.pinkAccent),
  rental('Rental', Icons.car_rental_rounded, Color.fromARGB(255, 185, 74, 66)),
  eatRelax(
    'Eat & Relax',
    Icons.airline_seat_recline_extra,
    Colors.deepOrangeAccent,
  );

  const PlaceCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  String get hex =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

class MlPlaceModel {
  const MlPlaceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.lat,
    required this.lng,
    this.imageUrl,
    this.address = '',
    this.description = '',
    this.hours,
    this.phone,
    this.rating,
  });
  final String id, name, address, description;
  final String? hours, phone;
  final double? rating;
  final PlaceCategory category;
  final double lat, lng;
  final String? imageUrl;
  LatLng get latLng => LatLng(lat, lng);
}

/// 200 sample places across Cambodia. Deterministic (seeded), so ids and
/// positions are identical on every run.
final List<MlPlaceModel> samplePlaces = List.unmodifiable(_buildSamplePlaces());

class _Area {
  const _Area(this.name, this.lat, this.lng, this.spread, this.weight);
  final String name;
  final double lat, lng;
  final double spread; // degrees (~0.01 = 1.1 km)
  final int weight; // relative share of generated places
}

class _Spec {
  const _Spec(
    this.count,
    this.prefixes,
    this.suffixes,
    this.hours,
    this.description,
  );
  final int count;
  final List<String> prefixes, suffixes;
  final String hours, description;
}

const _areas = <_Area>[
  _Area('Phnom Penh', 11.5564, 104.9282, 0.035, 6),
  _Area('Siem Reap', 13.3633, 103.8564, 0.025, 3),
  _Area('Sihanoukville', 10.6094, 103.5290, 0.020, 2),
  _Area('Battambang', 13.0957, 103.2022, 0.015, 1),
  _Area('Kampot', 10.6104, 104.1815, 0.012, 1),
  _Area('Kep', 10.4829, 104.3167, 0.010, 1),
  _Area('Kampong Cham', 11.9934, 105.4635, 0.012, 1),
  _Area('Kratie', 12.4881, 106.0188, 0.010, 1),
  _Area('Banlung', 13.7394, 106.9873, 0.010, 1),
  _Area('Koh Kong', 11.6153, 102.9846, 0.010, 1),
  _Area('Sen Monorom', 12.4558, 107.1881, 0.010, 1),
  _Area('Kampong Thom', 12.7111, 104.8887, 0.010, 1),
  _Area('Takeo', 10.9908, 104.7850, 0.010, 1),
  _Area('Poipet', 13.6586, 102.5628, 0.010, 1),
];

const _specs = <PlaceCategory, _Spec>{
  PlaceCategory.accommodation: _Spec(
    40,
    [
      'Golden',
      'Riverside',
      'Lotus',
      'Angkor',
      'Mekong',
      'Sala',
      'Royal',
      'Jade',
    ],
    ['Hotel', 'Guesthouse', 'Boutique Hotel', 'Residence', 'Hostel', 'Suites'],
    'Open 24 hours',
    'Comfortable stay with air-conditioned rooms, Wi-Fi and breakfast.',
  ),
  PlaceCategory.attraction: _Spec(
    15,
    [
      'Wat',
      'Heritage',
      'Old Town',
      'Phnom',
      'Sunset',
      'Bassac',
      'Silver',
      'Khmer',
    ],
    ['Pagoda', 'Museum', 'Park', 'Gallery', 'Garden', 'Viewpoint', 'Memorial'],
    '8:00 AM - 5:00 PM',
    'Popular sightseeing spot with local history and culture.',
  ),
  PlaceCategory.eatery: _Spec(
    45,
    [
      'Num Pang',
      'Khmer',
      'Amok',
      'Lok Lak',
      'Kuy Teav',
      'Bayon',
      'Street',
      'Mama',
    ],
    [
      'Kitchen',
      'Restaurant',
      'House',
      'Corner',
      'Noodle Shop',
      'BBQ',
      'Bistro',
    ],
    '10:00 AM - 10:00 PM',
    'Authentic Cambodian dishes and international favourites.',
  ),
  PlaceCategory.coffeeBakery: _Spec(
    35,
    ['Brown', 'Morning', 'Bean', 'Sugar', 'Little', 'Roast', 'Cloud', 'Palm'],
    ['Coffee', 'Cafe', 'Bakery', 'Roasters', 'Patisserie', 'Coffee House'],
    '7:00 AM - 9:00 PM',
    'Specialty coffee, fresh pastries and a cosy place to work.',
  ),
  PlaceCategory.evStation: _Spec(
    20,
    ['Volt', 'Green', 'Eco', 'Power', 'Spark', 'Charge', 'Fast', 'Bright'],
    ['EV Charge', 'Charging Hub', 'Supercharger', 'Power Station', 'Plug'],
    'Open 24 hours',
    'Fast DC charging, CCS2 and Type 2 connectors.',
  ),
  PlaceCategory.mall: _Spec(
    8,
    [
      'City',
      'Grand',
      'Central',
      'Plaza',
      'Sorya',
      'Exchange',
      'Olympia',
      'Parkway',
    ],
    ['Mall', 'Shopping Center', 'Plaza', 'Square'],
    '9:00 AM - 9:00 PM',
    'Shopping, dining, cinema and entertainment under one roof.',
  ),
  PlaceCategory.rental: _Spec(
    15,
    ['Easy', 'Speedy', 'Tuk', 'Happy', 'Go', 'Khmer', 'City', 'Rider'],
    ['Bike Rental', 'Car Rental', 'Scooter Hire', 'Motorbike Rental', 'Cycles'],
    '7:00 AM - 7:00 PM',
    'Daily and weekly rentals with helmets and insurance options.',
  ),
  PlaceCategory.eatRelax: _Spec(
    10,
    ['Sky', 'Chill', 'Zen', 'Rooftop', 'Lotus', 'River', 'Calm', 'Sunset'],
    ['Lounge', 'Spa & Eatery', 'Massage & Bites', 'Garden Cafe', 'Bar & Grill'],
    '11:00 AM - 11:00 PM',
    'Relax with good food, drinks and a laid-back atmosphere.',
  ),
};

List<MlPlaceModel> _buildSamplePlaces() {
  final rnd = Random(42);
  final out = <MlPlaceModel>[..._landmarks];

  // Weighted pool: bigger weight => more places in that area.
  final pool = [
    for (final a in _areas)
      for (var k = 0; k < a.weight; k++) a,
  ];

  String pick(List<String> l) => l[rnd.nextInt(l.length)];

  for (final entry in _specs.entries) {
    final cat = entry.key;
    final spec = entry.value;
    for (var i = 0; i < spec.count; i++) {
      final area = pool[rnd.nextInt(pool.length)];
      final lat = area.lat + (rnd.nextDouble() - 0.5) * 2 * area.spread;
      final lng = area.lng + (rnd.nextDouble() - 0.5) * 2 * area.spread;
      final id = '${cat.name}_${i + 1}';
      final hasRating = rnd.nextDouble() > 0.1;
      final hasImage = rnd.nextDouble() > 0.15;
      final hasPhone = rnd.nextDouble() > 0.2;

      out.add(
        MlPlaceModel(
          id: id,
          name: '${pick(spec.prefixes)} ${pick(spec.suffixes)}',
          category: cat,
          lat: lat,
          lng: lng,
          // null on purpose for some: lets you test the no-photo fallback
          imageUrl: hasImage ? 'https://picsum.photos/seed/$id/400/300' : null,
          address:
              '#${1 + rnd.nextInt(300)}, St ${1 + rnd.nextInt(400)}, ${area.name}, Cambodia',
          description: spec.description,
          hours: spec.hours,
          phone: hasPhone
              ? '+855 ${12 + rnd.nextInt(88)} ${100 + rnd.nextInt(900)} ${100 + rnd.nextInt(900)}'
              : null,
          rating: hasRating
              ? ((3.5 + rnd.nextDouble() * 1.5) * 10).round() / 10
              : null,
        ),
      );
    }
  }
  return out;
}

/// 12 hand-placed landmarks (coordinates are approximate).
const _landmarks = <MlPlaceModel>[
  MlPlaceModel(
    id: 'landmark_angkor_wat',
    name: 'Angkor Wat',
    category: PlaceCategory.attraction,
    lat: 13.4125,
    lng: 103.8670,
    imageUrl: 'https://picsum.photos/seed/angkor_wat/400/300',
    address: 'Angkor Archaeological Park, Siem Reap',
    description: 'The largest religious monument in the world.',
    hours: '5:00 AM - 5:30 PM',
    rating: 4.9,
  ),
  MlPlaceModel(
    id: 'landmark_bayon',
    name: 'Bayon Temple',
    category: PlaceCategory.attraction,
    lat: 13.4412,
    lng: 103.8590,
    imageUrl: 'https://picsum.photos/seed/bayon/400/300',
    address: 'Angkor Thom, Siem Reap',
    description: 'Famous for its enormous smiling stone faces.',
    hours: '7:30 AM - 5:30 PM',
    rating: 4.8,
  ),
  MlPlaceModel(
    id: 'landmark_ta_prohm',
    name: 'Ta Prohm',
    category: PlaceCategory.attraction,
    lat: 13.4350,
    lng: 103.8890,
    imageUrl: 'https://picsum.photos/seed/ta_prohm/400/300',
    address: 'Angkor Archaeological Park, Siem Reap',
    description: 'Jungle temple wrapped in giant tree roots.',
    hours: '7:30 AM - 5:30 PM',
    rating: 4.8,
  ),
  MlPlaceModel(
    id: 'landmark_royal_palace',
    name: 'Royal Palace',
    category: PlaceCategory.attraction,
    lat: 11.5649,
    lng: 104.9312,
    imageUrl: 'https://picsum.photos/seed/royal_palace/400/300',
    address: 'Samdech Sothearos Blvd, Phnom Penh',
    description: 'Official residence of the King of Cambodia.',
    hours: '8:00 AM - 5:00 PM',
    rating: 4.6,
  ),
  MlPlaceModel(
    id: 'landmark_wat_phnom',
    name: 'Wat Phnom',
    category: PlaceCategory.attraction,
    lat: 11.5761,
    lng: 104.9230,
    imageUrl: 'https://picsum.photos/seed/wat_phnom/400/300',
    address: 'Norodom Blvd & St 96, Phnom Penh',
    description: 'The city\'s namesake hilltop temple.',
    hours: '7:00 AM - 6:00 PM',
    rating: 4.4,
  ),
  MlPlaceModel(
    id: 'landmark_national_museum',
    name: 'National Museum of Cambodia',
    category: PlaceCategory.attraction,
    lat: 11.5636,
    lng: 104.9291,
    imageUrl: 'https://picsum.photos/seed/national_museum/400/300',
    address: 'St 13, Phnom Penh',
    description: 'Largest collection of Khmer art and artefacts.',
    hours: '8:00 AM - 5:00 PM',
    rating: 4.5,
  ),
  MlPlaceModel(
    id: 'landmark_independence',
    name: 'Independence Monument',
    category: PlaceCategory.attraction,
    lat: 11.5568,
    lng: 104.9285,
    imageUrl: 'https://picsum.photos/seed/independence/400/300',
    address: 'Norodom Blvd & Sihanouk Blvd, Phnom Penh',
    description: 'Iconic monument celebrating independence from France.',
    hours: 'Open 24 hours',
    rating: 4.5,
  ),
  MlPlaceModel(
    id: 'landmark_russian_market',
    name: 'Russian Market (Toul Tom Poung)',
    category: PlaceCategory.attraction,
    lat: 11.5427,
    lng: 104.9142,
    imageUrl: 'https://picsum.photos/seed/russian_market/400/300',
    address: 'St 163, Phnom Penh',
    description: 'Souvenirs, antiques, clothing and street food.',
    hours: '7:00 AM - 5:00 PM',
    rating: 4.3,
  ),
  MlPlaceModel(
    id: 'landmark_kep_crab_market',
    name: 'Kep Crab Market',
    category: PlaceCategory.attraction,
    lat: 10.4830,
    lng: 104.3170,
    imageUrl: 'https://picsum.photos/seed/kep_crab_market/400/300',
    address: 'Kep Seaside, Kep',
    description: 'Seaside market famous for fresh crab with Kampot pepper.',
    hours: '6:00 AM - 8:00 PM',
    rating: 4.5,
  ),
  MlPlaceModel(
    id: 'landmark_kampi_dolphins',
    name: 'Kampi Irrawaddy Dolphin Pool',
    category: PlaceCategory.attraction,
    lat: 12.4650,
    lng: 106.0680,
    imageUrl: 'https://picsum.photos/seed/kampi_dolphins/400/300',
    address: 'Mekong River, Kratie',
    description: 'Boat trips to spot rare Irrawaddy dolphins.',
    hours: '6:00 AM - 5:00 PM',
    rating: 4.4,
  ),
  MlPlaceModel(
    id: 'landmark_yeak_laom',
    name: 'Yeak Laom Lake',
    category: PlaceCategory.attraction,
    lat: 13.7330,
    lng: 107.0040,
    imageUrl: 'https://picsum.photos/seed/yeak_laom/400/300',
    address: 'Banlung, Ratanakiri',
    description: 'Perfectly round volcanic crater lake for swimming.',
    hours: '7:00 AM - 6:00 PM',
    rating: 4.6,
  ),
  MlPlaceModel(
    id: 'landmark_aeon_mall',
    name: 'AEON Mall Phnom Penh',
    category: PlaceCategory.mall,
    lat: 11.5476,
    lng: 104.8888,
    imageUrl: 'https://picsum.photos/seed/aeon_mall/400/300',
    address: 'Samdech Sothearos Blvd, Phnom Penh',
    description: 'Large shopping mall with cinema and food court.',
    hours: '9:00 AM - 9:00 PM',
    rating: 4.4,
  ),
];
