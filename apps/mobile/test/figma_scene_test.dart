import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/figma_scene.dart';

void main() {
  setUpAll(() async {
    final fonts=FontLoader('BeVietnamPro');
    for(final name in ['Regular','SemiBold','Bold']) {
      fonts.addFont(rootBundle.load('assets/fonts/BeVietnamPro-$name.ttf'));
    }
    await fonts.load();
  });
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
  testWidgets('Render A04 with demo inventory and selection', (tester) async {
    tester.view.physicalSize = const Size(393,852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final assets = await tester.runAsync(FigmaAssets.load);
    final rooms = List.generate(100,(i)=><String,dynamic>{
      'code':'A${(i+1).toString().padLeft(3,'0')}',
      'occupancy':i%7==0?'EMPTY':i%9==0?'RESERVED':'OCCUPIED',
      'availability':i%13==0?'REPAIR':'READY',
    });
    String? selected;
    final boundary=GlobalKey();
    await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner:false,home:RepaintBoundary(key:boundary,
      child:FigmaRoomScreen(name:'A04',assets:assets,rooms:rooms.take(8).toList(),overview:rooms,
        rowCode:'A',selected:'A002',onSelect:(code)=>selected=code,onSearch:() {}))));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(56,341));
    expect(selected,'A001');
    final output=Platform.environment['FIGMA_SCREENSHOT_DIR'];
    if(output!=null) {
      await tester.runAsync(() async {
        final render=boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image=await render.toImage(pixelRatio:1);
        final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
        await Directory(output).create(recursive:true);
        await File('$output/A04-inventory.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
  });

}
