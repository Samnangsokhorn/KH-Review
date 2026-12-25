import 'package:flutter/material.dart';

/// One state for the whole map screen.
///  explore / placeDetail / savePlace : normal browsing (bottom sheet)
///  direction : route preview panel (Drive / Motorbike / Transit / Walk)
///  live      : turn-by-turn guidance is running
enum MapMode { explore, placeDetail, savePlace, direction, live }

/// The 3 marker looks, chosen by zoom level (selected place is always [photo]).
///  dot   : small colored circle
///  icon  : round pin with only the category icon
///  photo : photo pin with category badge
enum MarkerState { dot, icon, photo }

class StyleDef {
  const StyleDef(this.url, this.buildingSource);
  final String url;
  final String? buildingSource; // source id that holds the "building" layer
}

class MapStyleOption {
  const MapStyleOption(this.name, this.light, this.dark);
  final String name;
  final StyleDef light, dark;
}

const satelliteStyle = '''
{
  "version": 8,
  "sources": {
    "satellite": {
      "type": "raster",
      "tiles": ["https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}"],
      "tileSize": 256,
      "maxzoom": 19,
      "attribution": "Esri, Maxar, Earthstar Geographics"
    }
  },
  "layers": [
    { "id": "satellite", "type": "raster", "source": "satellite" }
  ]
}
''';

const _satellite = StyleDef(satelliteStyle, null);

const _darkMatter = StyleDef(
  'https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json',
  'carto',
);

const mapStyles = <MapStyleOption>[
  MapStyleOption(
    'Default',
    StyleDef('https://tiles.openfreemap.org/styles/positron', 'openmaptiles'),
    _darkMatter,
  ),
  MapStyleOption('Satellite', _satellite, _satellite),
  MapStyleOption(
    'Standard',
    StyleDef('https://tiles.openfreemap.org/styles/liberty', 'openmaptiles'),
    _darkMatter,
  ),
];

/// No free global traffic tiles exist: plug in your provider (TomTom, HERE...).
const kTrafficTileUrl =
    'https://api.tomtom.com/traffic/map/4/tile/flow/relative0/{z}/{x}/{y}.png?key=YOUR_KEY';

/// Simple time-based tween used to animate a marker's icon scale.
class MyTween {
  MyTween(this.from, this.to, this.ms, this.curve);
  final double from, to;
  final int ms;
  final Curve curve;
  final sw = Stopwatch()..start();
}
