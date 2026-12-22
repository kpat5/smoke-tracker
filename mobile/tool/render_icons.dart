/// Redraws every app icon from [DragLogoPainter]. Run it from `mobile/` after
/// changing the logo: `flutter test tool/render_icons.dart`
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/widgets/drag_logo.dart';

void main() {
  testWidgets('render the app icons', (tester) async {
    await tester.runAsync(() async {
      const res = 'android/app/src/main/res';
      const densities = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      };
      for (final MapEntry(key: density, value: size) in densities.entries) {
        await _png('$res/mipmap-$density/ic_launcher.png', size, corner: 0.2);
      }
      // Android crops this to the phone's icon shape, so it needs wide margins.
      await _png(
        '$res/drawable-xxxhdpi/ic_launcher_foreground.png',
        432,
        background: null,
        logoWidth: 0.54,
      );

      const web = 'web/icons/Icon';
      await _png('web/favicon.png', 32, corner: 0.2, logoWidth: 0.92);
      for (final size in [192, 512]) {
        await _png('$web-$size.png', size, corner: 0.2);
        await _png('$web-maskable-$size.png', size, logoWidth: 0.64);
      }
      await _ico('windows/runner/resources/app_icon.ico', [16, 32, 48, 256]);

      // No smoke for Apple: see castSmokes.
      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final file in Directory(ios).listSync().whereType<File>()) {
        final name = RegExp(r'-([\d.]+)x[\d.]+@(\d)x\.png$');
        final match = name.firstMatch(file.path);
        if (match == null) continue;
        final size = double.parse(match[1]!) * int.parse(match[2]!);
        await _png(file.path, size.round(), smokes: false, opaque: true);
      }
      const mac = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
        await _png(
          '$mac/app_icon_$size.png',
          size,
          smokes: false,
          corner: 0.22,
          margin: 0.1,
        );
      }
    });
  });
}

/// Shares are of the icon's width, and [logoWidth] of what [margin] leaves.
Future<ui.Image> _draw(
  int size, {
  Color? background = AppColors.accent,
  double logoWidth = 0.8,
  double corner = 0,
  double margin = 0,
  bool smokes = true,
}) {
  const logo = DragLogoPainter.bounds;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(size.toDouble());
  final tile = const Rect.fromLTWH(0, 0, 1, 1).deflate(margin);
  if (background != null) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(corner * tile.width)),
      Paint()..color = background,
    );
  }
  final width = tile.width * logoWidth;
  final scale = width / logo.width;
  // Without smoke, only the letters need centring.
  final middle = smokes ? logo.center.dy : DragLogoPainter.letterMiddle;
  canvas.translate(0.5 - width / 2, 0.5 - (middle - logo.top) * scale);
  DragLogoPainter(
    drift: const AlwaysStoppedAnimation(0),
    smokes: smokes,
  ).paint(canvas, logo.size * scale);
  return recorder.endRecording().toImage(size, size);
}

Future<void> _png(
  String path,
  int size, {
  Color? background = AppColors.accent,
  double logoWidth = 0.8,
  double corner = 0,
  double margin = 0,
  bool smokes = true,
  bool opaque = false,
}) async {
  final image = await _draw(
    size,
    background: background,
    logoWidth: logoWidth,
    corner: corner,
    margin: margin,
    smokes: smokes,
  );
  File(path).writeAsBytesSync(
    opaque ? await _rgbPng(image) : await _encode(image),
  );
}

Future<Uint8List> _encode(ui.Image image) async =>
    (await image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();

/// A PNG with no alpha channel. The App Store rejects icons that have one, and
/// Flutter's own encoder always writes it.
Future<Uint8List> _rgbPng(ui.Image image) async {
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final rows = BytesBuilder();
  for (var i = 0; i < rgba.length; i += 4) {
    if (i % (image.width * 4) == 0) rows.addByte(0);
    rows.add([rgba[i], rgba[i + 1], rgba[i + 2]]);
  }
  final png = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    var crc = 0xFFFFFFFF;
    for (final byte in body) {
      crc ^= byte;
      for (var bit = 0; bit < 8; bit++) {
        crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    png
      ..add(_uint32(data.length))
      ..add(body)
      ..add(_uint32(crc ^ 0xFFFFFFFF));
  }

  chunk('IHDR', [
    ..._uint32(image.width),
    ..._uint32(image.height),
    ...[8, 2, 0, 0, 0],
  ]);
  chunk('IDAT', zlib.encode(rows.takeBytes()));
  chunk('IEND', []);
  return png.takeBytes();
}

/// A Windows icon holding one PNG for each of [sizes].
Future<void> _ico(String path, List<int> sizes) async {
  final images = [
    for (final size in sizes) await _encode(await _draw(size, corner: 0.2)),
  ];
  final ico = BytesBuilder()..add([0, 0, 1, 0, sizes.length, 0]);
  var offset = 6 + 16 * sizes.length;
  for (final (i, size) in sizes.indexed) {
    // A size of 256 is written as 0.
    ico
      ..add([size % 256, size % 256, 0, 0, 1, 0, 32, 0])
      ..add(_uint32(images[i].length, Endian.little))
      ..add(_uint32(offset, Endian.little));
    offset += images[i].length;
  }
  images.forEach(ico.add);
  File(path).writeAsBytesSync(ico.takeBytes());
}

Uint8List _uint32(int value, [Endian endian = Endian.big]) =>
    (ByteData(4)..setUint32(0, value, endian)).buffer.asUint8List();
