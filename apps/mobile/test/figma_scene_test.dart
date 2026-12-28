import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/figma_scene.dart';

void main() {
  for (final name in ['A03','A04']) {
    testWidgets('Render Figma $name', (tester) async {
      tester.view.physicalSize = const Size(393,852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final assets = await tester.runAsync(FigmaAssets.load);
      expect(assets, isNotNull);
      final boundary = GlobalKey();
      await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner:false, home: RepaintBoundary(key:boundary, child:FigmaRoomScreen(name:name, assets:assets))));
      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsWidgets);
      final output = Platform.environment['FIGMA_SCREENSHOT_DIR'];
      if (output != null) {
        await tester.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio:1);
          final bytes = await image.toByteData(format:ui.ImageByteFormat.png);
          await Directory(output).create(recursive:true);
          await File('$output/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
