import 'package:flutter/material.dart';

enum EnumPlaceCategory {
  attraction,
  accommodation,
  eatery,
  mall,
  rental,
  coffeeBakery,
  eatRelax,
}

extension MyPlaceCategory on EnumPlaceCategory {
  Color get color {
    switch (this) {
      case .attraction:
        return Colors.green;
      case .accommodation:
        return Colors.purple;
      case .eatery:
        return Colors.amber;
      case .rental:
        return const Color.fromARGB(255, 185, 74, 66);
      case .eatRelax:
        return const Color.fromARGB(255, 111, 178, 114);
      case .mall:
        return Colors.pinkAccent;
      case .coffeeBakery:
        return Colors.black;
    }
  }
}
