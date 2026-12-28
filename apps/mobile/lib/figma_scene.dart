import 'dart:convert';
import 'dart:math' as math;
import 'dart:io' show gzip;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FigmaAssets {
  final Map<String, dynamic> scenes;
  final Map<String, ui.Image> images;
  FigmaAssets(this.scenes, this.images);
  static Future<FigmaAssets>? _cached;
  static Future<FigmaAssets> load() => _cached ??= _load();
  static Future<FigmaAssets> _load() async {
    final compressed = await rootBundle.load('assets/figma/scenes.json.gz');
    final scenes = jsonDecode(utf8.decode(gzip.decode(compressed.buffer.asUint8List()))) as Map<String, dynamic>;
    final images = <String, ui.Image>{};
    for (final scene in scenes.values) {
      for (final item in scene['items'] as List) {
        final asset = item['asset'] as String?;
        if (asset == null || images.containsKey(asset)) continue;
        final bytes = await rootBundle.load('assets/figma/$asset');
        final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
        images[asset] = (await codec.getNextFrame()).image;
        codec.dispose();
      }
    }
    return FigmaAssets(scenes, images);
  }
}

Float64List _matrix(dynamic raw) {
  final m = (raw as List).map((e) => (e as num).toDouble()).toList();
  return Float64List.fromList([m[0],m[1],0,0,m[2],m[3],0,0,0,0,1,0,m[4],m[5],0,1]);
}
Color _color(dynamic raw) {
  final c = raw as List;
  return Color.fromRGBO((c[0] as num).toInt(), (c[1] as num).toInt(), (c[2] as num).toInt(), (c[3] as num).toDouble().clamp(0.0, 1.0));
}
double _number(dynamic n) => (n as num?)?.toDouble() ?? 0;
Path _box(dynamic box) {
  final w = _number(box['w']), h = _number(box['h']), r = _number(box['r']);
  return Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0,0,w,h), Radius.circular(r)));
}
Path _path(dynamic raw) {
  final path = Path();
  for (final entry in raw as List) {
    final v = (entry as List).map((e) => (e as num).toDouble()).toList();
    switch (v[0].toInt()) {
      case 0: path.close(); break;
      case 1: path.moveTo(v[1],v[2]); break;
      case 2: path.lineTo(v[1],v[2]); break;
      case 3: path.quadraticBezierTo(v[1],v[2],v[3],v[4]); break;
      case 4: path.cubicTo(v[1],v[2],v[3],v[4],v[5],v[6]); break;
    }
  }
  return path;
}

String inventoryRowOccupancy(Map<String, dynamic> row) {
  final counts = row['occupancy_counts'] as Map?;
  if (counts == null || row['room_count'] == null) return 'Chưa có số liệu';
  return "${counts['OCCUPIED']}/${row['room_count']} phòng có người";
}

class FigmaPainter extends CustomPainter {
  final Map<String, dynamic> scene;
  final Map<String, ui.Image> images;
  final List<Map<String, dynamic>>? rows;
  final String? name;
  FigmaPainter(this.scene, this.images, {this.rows, this.name});
  @override
  void paint(Canvas canvas, Size size) {
    final liveRow = name == 'A03' ? rows?.where((r) => r['code'] == 'A').firstOrNull : null;
    for (final item in scene['items'] as List) {
      if (liveRow != null && (item['text'] == 'Dãy A thiếu' || item['text'] == '18 trong 98 phòng')) continue;
      canvas.save();
      for (final clip in item['clips'] as List) {
        canvas.clipPath(_box(clip).transform(_matrix(clip['m'])));
      }
      canvas.transform(_matrix(item['m']));
      final opacity = _number(item['opacity']);
      if (opacity < 1) {
        canvas.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: opacity.clamp(0.0,1.0)));
      }
      final paint = Paint()..isAntiAlias = true;
      Path? shape;
      switch (item['type']) {
        case 'path':
          shape = _path(item['d']);
          if (item['rule'] == 'ODD') shape.fillType = PathFillType.evenOdd;
          break;
        case 'rect': shape = _box(item); break;
        case 'image':
          final image = images[item['asset']];
          if (image != null) {
            final dest = Rect.fromLTWH(0,0,_number(item['w']),_number(item['h']));
            final sourceSize = Size(image.width.toDouble(),image.height.toDouble());
            final fit = applyBoxFit(item['mode'] == 'FIT' ? BoxFit.contain : BoxFit.cover, sourceSize, dest.size);
            final src = Alignment.center.inscribe(fit.source, Offset.zero & sourceSize);
            final target = Alignment.center.inscribe(fit.destination, dest);
            canvas.clipPath(_box(item));
            canvas.drawImageRect(image,src,target,paint);
          }
          break;
        case 'text':
          final painter = TextPainter(text: TextSpan(text:item['text'] as String?,
            style: TextStyle(fontFamily:item['font'] as String?, fontSize:_number(item['fontSize']),
              color:_color(item['color']), fontWeight: _number(item['weight']) >= 700 ? FontWeight.bold : FontWeight.normal)),
            textDirection: TextDirection.ltr)..layout(maxWidth:_number(item['w']));
          painter.paint(canvas,Offset.zero);
          break;
      }
      if (shape != null) {
        final shadow = item['shadow'];
        if (shadow != null) {
          canvas.save();
          canvas.translate(_number(shadow['x']),_number(shadow['y']));
          canvas.drawPath(shape, Paint()..color = _color(shadow['color'])..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, math.max(0.01,_number(shadow['blur']) / 2)));
          canvas.restore();
        }
        paint.color = _color(item['color']);
        canvas.drawPath(shape,paint);
      }
      if (opacity < 1) canvas.restore();
      canvas.restore();
    }
    if (liveRow != null) {
      void drawLabel(String text, double x, Color color, FontWeight weight, {bool right = false}) {
        final painter = TextPainter(
          text: TextSpan(text:text, style:TextStyle(fontSize:18, color:color, fontWeight:weight)),
          textDirection: TextDirection.ltr, textAlign:right ? TextAlign.right : TextAlign.left,
        )..layout(maxWidth:180);
        final baseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        painter.paint(canvas, Offset(x,575.615 - baseline));
      }
      drawLabel('Dãy A',32,const Color(0xff4e545c),FontWeight.normal);
      drawLabel(inventoryRowOccupancy(liveRow),181,const Color(0xff17191c),FontWeight.w600, right:true);
    }
  }
  @override
  bool shouldRepaint(covariant FigmaPainter oldDelegate) => oldDelegate.scene != scene || oldDelegate.images != images || oldDelegate.rows != rows || oldDelegate.name != name;
}

class FigmaRoomScreen extends StatelessWidget {
  final String name;
  final FigmaAssets? assets;
  final List<Map<String, dynamic>>? rows;
  const FigmaRoomScreen({super.key, required this.name, this.assets, this.rows});

  String _rowLabel(String code) {
    final row = rows?.where((r) => r['code'] == code).firstOrNull;
    final counts = row?['occupancy_counts'] as Map?;
    return counts == null ? 'Dãy $code' : 'Dãy $code, ${row!['room_count']} phòng, '
      '${counts['OCCUPIED']} có người, ${counts['EMPTY']} phòng trống';
  }

  Widget buildScene(BuildContext context, FigmaAssets loaded) {
    final scene = loaded.scenes[name] as Map<String, dynamic>;
    return Center(child: FittedBox(fit: BoxFit.contain, child: SizedBox(
      width:_number(scene['width']), height:_number(scene['height']),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter:FigmaPainter(scene,loaded.images, rows:rows, name:name))),
        if (name == 'A03' && (rows == null || rows!.any((row) => row['code'] == 'A')))
          Positioned(left:32,top:596,width:329,height:58,child:Semantics(
            button:true, label:'Mở dãy A', child:GestureDetector(
              behavior:HitTestBehavior.opaque,
              onTap:() => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => FigmaRoomScreen(name:'A04', rows:rows))),
            ),
          )),
        for (final hit in scene['hits'] as List)
          if (name == 'A03' && hit['value'] == 'A' && (rows == null || rows!.any((row) => row['code'] == hit['value'])))
            _HitTarget(hit:hit, label:_rowLabel(hit['value']), onTap:() => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FigmaRoomScreen(name:'A04', rows:rows))))
          else if (name == 'A04' && hit['value'] == 'back')
            _HitTarget(hit:hit, onTap:() => Navigator.of(context).maybePop()),
      ]),
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffe8e9ed),
    body: assets != null ? buildScene(context, assets!) : FutureBuilder<FigmaAssets>(
      future: FigmaAssets.load(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Không mở được tài sản thiết kế.'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return buildScene(context, snapshot.data!);
      },
    ),
  );
}

class _HitTarget extends StatelessWidget {
  final dynamic hit;
  final VoidCallback onTap;
  final String? label;
  const _HitTarget({required this.hit, required this.onTap, this.label});
  @override
  Widget build(BuildContext context) {
    final m = (hit['m'] as List).map((e) => (e as num).toDouble()).toList();
    return Positioned(left:m[4],top:m[5],width:_number(hit['w']),height:_number(hit['h']),
      child: Semantics(button:true,label:label ?? hit['label'] as String,
        child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:onTap)));
  }
}
