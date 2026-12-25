import 'package:flutter/material.dart';

// This class will be used only for app size
class AppSize {
  AppSize._();

  static late BuildContext _context;

  static bool _initialized = false;

  static void init(BuildContext context) {
    if (_initialized) return;
    _context = context;
    _initialized = true;
  }

  static double get _h => MediaQuery.of(_context).size.height;

  static double get _w => MediaQuery.of(_context).size.width;

  static double get appHeight => _w < _h ? _h : _w;

  static double get appWidth => _w < _h ? _w : _h;

  static double get st => MediaQuery.of(_context).padding.top;

  static double get sb => MediaQuery.of(_context).padding.bottom;

  static bool get isIPadTablet => appWidth >= 650;

  static Size get size => MediaQuery.sizeOf(_context);

  static double get shortestSide => size.shortestSide;

  // used for detect is landscape or portrait
  static bool get isTablet => shortestSide >= 600;
  static bool get isLargeTablet => shortestSide >= 1000;
}
