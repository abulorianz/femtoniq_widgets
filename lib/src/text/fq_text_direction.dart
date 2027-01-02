import 'package:material_ui/material_ui.dart';

/// The direction of typed [text], by its first letter: Arabic and Hebrew script
/// read right to left, other letters left to right. `null` while there is no
/// letter, so the field follows the app's language.
TextDirection? fqTextDirection(String text) {
  final letter = _letter.firstMatch(text)?.group(0);
  if (letter == null) return null;
  return _rightToLeft.hasMatch(letter) ? TextDirection.rtl : TextDirection.ltr;
}

final RegExp _letter = RegExp(r'\p{L}', unicode: true);

// Hebrew and Arabic blocks, with their presentation forms.
final RegExp _rightToLeft = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');
