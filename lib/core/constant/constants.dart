import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/enum/enum_gender.dart';
import 'package:travel_project/core/theme/app_colors.dart';

const placeCoverAspectRatio = 4 / 3;

const defaultAuthMargin = EdgeInsets.symmetric(horizontal: 25, vertical: 20);

const removingCachedDuration = Duration(days: 10);

const defaultCusorColor = AppColors.whiteDarker;

const defaultRadius = 45.0;

const bottomSheetRadius = BorderRadius.only(
  topLeft: .circular(15),
  topRight: .circular(15),
);

List<EnumGender> genders = [.male, .female, .preferNoToSay];

final List<String> testVideoUrls = [
  'https://assets.mixkit.co/videos/39767/39767-720.mp4',
  'https://assets.mixkit.co/videos/34487/34487-720.mp4',
  'https://assets.mixkit.co/videos/34404/34404-720.mp4',
  'https://assets.mixkit.co/videos/52082/52082-720.mp4',
  'https://assets.mixkit.co/videos/48600/48600-720.mp4',
  'https://assets.mixkit.co/videos/42313/42313-720.mp4',
  'https://assets.mixkit.co/videos/43392/43392-720.mp4',
  'https://assets.mixkit.co/videos/43648/43648-720.mp4',
  'https://assets.mixkit.co/videos/49911/49911-720.mp4',
  'https://assets.mixkit.co/videos/40068/40068-720.mp4',
  'https://assets.mixkit.co/videos/43785/43785-720.mp4',
  'https://assets.mixkit.co/videos/40159/40159-720.mp4',
];

const otpExpireDuration = Duration(seconds: 120); // 2 minutes

const defaultLabelLightness = 40;

const defaultIconLightness = 58;

const mapStyle =
    '''
[
    {
        "featureType": "poi.attraction",
        "elementType": "labels.text",
        "stylers": [
            {
                "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.attraction",
        "elementType": "labels.icon",
        "stylers": [
            {
                "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.business",
        "elementType": "geometry",
        "stylers": [
            {
                "lightness": "15"
            }
        ]
    },
    {
        "featureType": "poi.business",
        "elementType": "labels.text",
        "stylers": [
            {
              "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.business",
        "elementType": "labels.icon",
        "stylers": [
            {
                 "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.government",
        "elementType": "labels.text",
        "stylers": [
            {
                 "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.government",
        "elementType": "labels.icon",
        "stylers": [
            {
                "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.medical",
        "elementType": "labels.text",
        "stylers": [
            {
                 "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.medical",
        "elementType": "labels.icon",
        "stylers": [
            {
                 "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.park",
        "elementType": "labels.text",
        "stylers": [
            {
                 "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.park",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.place_of_worship",
        "elementType": "labels.text",
        "stylers": [
            {
                  "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.place_of_worship",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.school",
        "elementType": "labels.text",
        "stylers": [
            {
                  "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.school",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "poi.sports_complex",
        "elementType": "labels.text",
        "stylers": [
            {
               "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "poi.sports_complex",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "road.highway",
        "elementType": "labels.text",
        "stylers": [
            {
               "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "road.highway",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "road.arterial",
        "elementType": "labels.text",
        "stylers": [
            {
                "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "road.arterial",
        "elementType": "labels.icon",
        "stylers": [
            {
              "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "transit.line",
        "elementType": "labels.text",
        "stylers": [
            {
                "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "transit.line",
        "elementType": "labels.icon",
        "stylers": [
            {
                "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.airport",
        "elementType": "labels.text",
        "stylers": [
            {
               "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.airport",
        "elementType": "labels.icon",
        "stylers": [
            {
               "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.bus",
        "elementType": "labels.text",
        "stylers": [
            {
                 "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.bus",
        "elementType": "labels.icon",
        "stylers": [
            {
                "lightness": "$defaultIconLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.rail",
        "elementType": "labels.text",
        "stylers": [
            {
                "lightness": "$defaultLabelLightness"
            }
        ]
    },
    {
        "featureType": "transit.station.rail",
        "elementType": "labels.icon",
        "stylers": [
            {
                "lightness": "$defaultIconLightness"
            }
        ]
    }
]
''';
