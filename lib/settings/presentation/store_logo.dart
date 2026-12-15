import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../../persistence/app_database.dart';

Uint8List normalizeStoreLogo(Uint8List bytes) {
  if (bytes.length < 8) throw const FormatException('Incomplete image');
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null || info.width * info.height > 20000000) {
    throw const FormatException('Unsupported image size or format');
  }
  final decoded = decoder?.decodeFrame(0);
  if (decoded == null) throw const FormatException('Invalid image');
  final image = img.bakeOrientation(decoded);
  final longest = image.width > image.height ? image.width : image.height;
  for (var edge = longest < 256 ? longest : 256; edge >= 1; edge ~/= 2) {
    final resized = image.width >= image.height
        ? img.copyResize(
            image,
            width: edge,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: edge,
            interpolation: img.Interpolation.average,
          );
    final png = img.encodePng(resized);
    if (png.length <= 128 * 1024) return png;
  }
  throw const FormatException('Logo cannot be compressed');
}

class StoreLogo extends StatelessWidget {
  const StoreLogo({super.key, required this.store, this.size = 32});
  final Store store;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = store.name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final fallback = Center(child: Text(initials, maxLines: 1));
    final logo = store.logo;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: const Color(0xFFE9EFF4),
            child: logo == null
                ? fallback
                : Image.memory(
                    logo,
                    fit: BoxFit.contain,
                    cacheWidth: logo.isEmpty ? null : pixels,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
