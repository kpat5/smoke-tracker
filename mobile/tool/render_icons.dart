/// Draws every app icon: an unimpressed puff of smoke on orange. Nothing in it
/// may look like a cigarette, because of the stores' tobacco rules.
/// Run it from `mobile/` after a change: `flutter test tool/render_icons.dart`
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_colors.dart';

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
        puffHeight: 0.54,
      );
      // Themed icons are one colour, so the white is cut out instead.
      await _png(
        '$res/drawable-xxxhdpi/ic_launcher_monochrome.png',
        432,
        background: null,
        white: false,
        puffHeight: 0.54,
      );
      // For the Play Console, which rounds the corners itself. The App Store
      // takes its icon from the iOS build.
      Directory('store').createSync();
      await _png('store/google-play-icon.png', 512);

      const web = 'web/icons/Icon';
      await _png('web/favicon.png', 32, corner: 0.2, puffHeight: 0.94);
      for (final size in [192, 512]) {
        await _png('$web-$size.png', size, corner: 0.2);
        await _png('$web-maskable-$size.png', size, puffHeight: 0.7);
      }
      await _ico('windows/runner/resources/app_icon.ico', [16, 32, 48, 256]);

      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final file in Directory(ios).listSync().whereType<File>()) {
        final name = RegExp(r'-([\d.]+)x[\d.]+@(\d)x\.png$');
        final match = name.firstMatch(file.path);
        if (match == null) continue;
        final size = double.parse(match[1]!) * int.parse(match[2]!);
        await _png(file.path, size.round(), opaque: true);
      }
      const mac = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
        await _png('$mac/app_icon_$size.png', size, corner: 0.22, margin: 0.1);
      }
    });
  });
}

/// Shares are of the icon's size, and [puffHeight] of what [margin] leaves.
Future<ui.Image> _draw(
  int size, {
  Color? background = AppColors.accent,
  double puffHeight = 0.84,
  double corner = 0,
  double margin = 0,
  bool white = true,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(size.toDouble());
  final tile = const Rect.fromLTWH(0, 0, 1, 1).deflate(margin);
  if (background != null) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(corner * tile.width)),
      Paint()..color = background,
    );
  }
  canvas.translate(0.5, 0.5);
  canvas.scale(tile.width * puffHeight / _puff.height);
  canvas.translate(-_puff.center.dx, -_puff.center.dy);
  // On its own layer, so cutting out the white leaves the background alone.
  canvas.saveLayer(_puff, Paint());
  _drawPuff(
    canvas,
    white
        ? (Paint()..color = AppColors.card)
        : (Paint()..blendMode = BlendMode.clear),
  );
  canvas.restore();
  return recorder.endRecording().toImage(size, size);
}

/// The space the puff is drawn in.
const _puff = Rect.fromLTRB(68, 50, 458, 492);

final _ink = Paint()..color = AppColors.textPrimary;

Paint _line(double width) =>
    Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

void _drawPuff(Canvas canvas, Paint white) {
  const outline = 24;
  // The smoke is circles run together: a cloud, and the curl it rose from.
  final smoke = <(Offset, double)>[
    (const Offset(146, 262), 66),
    (const Offset(196, 168), 78),
    (const Offset(306, 150), 88),
    (const Offset(376, 250), 70),
    (const Offset(310, 300), 76),
    (const Offset(212, 306), 72),
    (const Offset(256, 230), 100),
    for (var k = 0.0; k <= 1; k += 1 / 120)
      (
        Offset(256 + 60 * math.sin(k * math.pi * 1.7), 330 + 134 * k),
        62 - 46 * math.pow(k, 0.8).toDouble(),
      ),
  ];
  for (final (at, radius) in smoke) {
    canvas.drawCircle(at, radius + outline / 2, _ink);
  }
  for (final (at, radius) in smoke) {
    canvas.drawCircle(at, radius - outline / 2, white);
  }
  _drawEye(canvas, const Offset(218, 226), 14);
  _drawEye(canvas, const Offset(304, 226), -14);
  canvas.drawLine(const Offset(236, 310), const Offset(290, 302), _line(16));
}

/// An eye on the white of the puff, looking sideways from under a lid that
/// slopes by [slant] either side of the middle.
void _drawEye(Canvas canvas, Offset at, double slant) {
  final shape = Rect.fromCenter(center: Offset.zero, width: 66, height: 80);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.save();
  canvas.clipPath(Path()..addOval(shape));
  canvas.drawCircle(const Offset(8, 6.5), 18, _ink);
  canvas.drawPath(
    Path()..addPolygon([
      const Offset(-66, -80),
      const Offset(66, -80),
      Offset(66, -14 + slant),
      Offset(-66, -14 - slant),
    ], true),
    _ink,
  );
  canvas.restore();
  canvas.drawOval(shape, _line(9));
  canvas.restore();
}

Future<void> _png(
  String path,
  int size, {
  Color? background = AppColors.accent,
  double puffHeight = 0.84,
  double corner = 0,
  double margin = 0,
  bool white = true,
  bool opaque = false,
}) async {
  final image = await _draw(
    size,
    background: background,
    puffHeight: puffHeight,
    corner: corner,
    margin: margin,
    white: white,
  );
  File(
    path,
  ).writeAsBytesSync(opaque ? await _rgbPng(image) : await _encode(image));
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
