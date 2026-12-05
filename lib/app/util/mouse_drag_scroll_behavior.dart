import 'dart:ui';

import 'package:flutter/material.dart';

/// Позволяет прокручивать списки мышью и трекпадом в вебе.
class MouseDragScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}
