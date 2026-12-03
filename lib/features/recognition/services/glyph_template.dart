import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/shape_templates.dart';
import 'mask.dart';
import 'stroke_normalizer.dart';

/// Renders a letter or digit with the same heavy font used by the on-screen
/// guide, then reads the alpha channel into a mask. The result is cached, so
/// each character is rendered once per session.
Future<Mask> renderGlyphMask(
  String character, {
  int size = kGridSize,
  FontWeight weight = FontWeight.w900,
  String? fontFamily,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final painter = TextPainter(
    text: TextSpan(
      text: character,
      style: TextStyle(
        fontSize: size * 0.82,
        fontWeight: weight,
        fontFamily: fontFamily,
        color: const Color(0xFFFFFFFF),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  painter.paint(
    canvas,
    Offset((size - painter.width) / 2, (size - painter.height) / 2),
  );

  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final mask = emptyMask(size);
  if (data != null) {
    final bytes = data.buffer.asUint8List();
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final alpha = bytes[(y * size + x) * 4 + 3];
        if (alpha > 40) mask[y][x] = true;
      }
    }
  }
  image.dispose();
  return mask;
}

/// Keeps rendered glyphs and geometric shapes for the lifetime of the app.
class TraceTemplateCache {
  final Map<String, Mask> _glyphs = {};
  final Map<TraceShape, Mask> _shapes = {};

  Future<Mask> glyph(String character) async {
    final cached = _glyphs[character];
    if (cached != null) return cached;
    final mask = normalizeMask(await renderGlyphMask(character));
    _glyphs[character] = mask;
    return mask;
  }

  Mask shape(TraceShape shape) =>
      _shapes.putIfAbsent(shape, () => shapeMask(shape));
}
