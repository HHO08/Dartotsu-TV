import 'dart:io';

import 'package:flutter/services.dart';

/// This fork is built specifically for Android TV (see README-TV.md).
///
/// [kTvEdition] is a compile-time constant on purpose: the whole point of
/// this build is TV-first behaviour, so there is no runtime/data toggle
/// that could split the codebase into two half-tested apps. Code that must
/// behave differently here (e.g. the self-updater, which would happily
/// replace this edition with an upstream phone build) keys off this flag.
const bool kTvEdition = true;

const _channel = MethodChannel('dartotsu/tv');

bool? _isTvCache;

/// True when the app is running on an Android TV device.
///
/// Asked from native via the UiModeManager configuration
/// (`Configuration.UI_MODE_TYPE_TV`), which is what certified Android TV
/// boxes report. Cheap sideload boxes that report a normal UI mode simply
/// get the non-TV memory defaults — every other TV behaviour in this
/// edition (landscape, leanback launcher, D-pad navigation) does not
/// depend on this probe, so a false negative is harmless.
Future<bool> detectTv() async {
  final cached = _isTvCache;
  if (cached != null) return cached;
  var result = false;
  if (Platform.isAndroid) {
    try {
      result = await _channel.invokeMethod<bool>('isTv') ?? false;
    } catch (_) {
      result = false;
    }
  }
  return _isTvCache = result;
}
