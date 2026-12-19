import 'dart:math';

import 'package:flutter/widgets.dart';

/// Luften under sista raden i ett blad eller en sida: 32 dp, men alltid
/// 16 dp ovanför telefonens navigeringsfält. De tre knapparna är 48 dp höga
/// och dolde halva sista raden när luften var fast (darkan, 2026-12-19).
double bottomRoom(BuildContext context) =>
    max(32, MediaQuery.paddingOf(context).bottom + 16);
