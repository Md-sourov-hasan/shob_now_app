import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/features/splash/presentation/screens/splash_screen.dart';

class _FakeAuth extends AuthController {
  @override
  Future<bool> restoreSession() async => false;
}

void main() {
  testWidgets('splash shots', (tester) async {
    await tester.runAsync(() async {
      const dir = 'D:/flutter/sdk/flutter/bin/cache/artifacts/material_fonts';
      Future<ByteData> load(String f) async =>
          ByteData.view(File('$dir/$f').readAsBytesSync().buffer);
      final roboto = FontLoader('Roboto')
        ..addFont(load('roboto-regular.ttf'))
        ..addFont(load('roboto-medium.ttf'))
        ..addFont(load('roboto-bold.ttf'))
        ..addFont(load('roboto-black.ttf'));
      await roboto.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(load('materialicons-regular.otf'));
      await icons.load();
    });

    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    Get.put<AuthController>(_FakeAuth());
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) {
              Sizer.init(context);
              return const SplashScreen();
            },
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/brand/background-removed-cropped.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });
    var elapsed = 0;
    final shots = {500, 1100, 1800, 2600};
    for (var ms = 100; ms <= 2600; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      elapsed = ms;
      final e = tester.takeException();
      if (e != null) fail('Exception at $ms ms: $e');
      if (shots.contains(elapsed)) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final dir = Directory('build/splash_shots')..createSync(recursive: true);
          File('${dir.path}/shot_$elapsed.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });
}
