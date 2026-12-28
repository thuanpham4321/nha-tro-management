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
  final Map<String, dynamic> tiles;
  FigmaAssets(this.scenes, this.images, [this.tiles = const {}]);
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
    final tiles = jsonDecode(await rootBundle.loadString('assets/figma/room-tiles.json')) as Map<String, dynamic>;
    return FigmaAssets(scenes, images, tiles);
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

String roomDescription(Map<String,dynamic> room) {
  final occupancy=switch(room['occupancy']) {'EMPTY'=>'Trống','RESERVED'=>'Đã giữ','OCCUPIED'=>'Có người',_=>'Chưa rõ'};
  final availability=switch(room['availability']) {'READY'=>'Sẵn sàng','REPAIR'=>'Đang sửa','INACTIVE'=>'Ngừng dùng',_=>'Chưa rõ'};
  return '$occupancy · $availability';
}

String roomStatus(Map<String,dynamic> room) {
  if (room['availability']=='REPAIR') return 'Đang sửa';
  if (room['availability']=='INACTIVE') return 'Ngừng dùng';
  return switch(room['occupancy']) {'EMPTY'=>'Trống','RESERVED'=>'Đã giữ',_=>'Có người'};
}

class FigmaPainter extends CustomPainter {
  final Map<String, dynamic> scene;
  final Map<String, ui.Image> images;
  final List<Map<String, dynamic>>? rows;
  final String? name;
  final Map<String, dynamic>? tiles;
  final List<Map<String, dynamic>>? rooms;
  final String? selected;
  final String? rowCode;
  final List<Map<String,dynamic>>? overview;
  final List<int>? slotIndices;
  FigmaPainter(this.scene, this.images, {this.rows, this.name, this.tiles, this.rooms, this.selected, this.rowCode, this.overview, this.slotIndices});
  @override
  void paint(Canvas canvas, Size size) {
    final liveRow = name == 'A03' ? rows?.where((r) => r['code'] == 'A').firstOrNull : null;
    final slots = (tiles?['slots'] as List?) ?? const [];
    final removed = <int>{for (final slot in slots) ...((slot['indices'] as List).cast<int>()),
      ...((tiles?['overviewIndices'] as List?)?.cast<int>() ?? const <int>[])};
    final items = scene['items'] as List;
    final dynamicTiles = rooms != null && tiles != null;
    for (var i=0; i<items.length; i++) {
      final item = items[i];
      if (dynamicTiles && removed.contains(i)) continue;
      if (liveRow != null && (item['text'] == 'Dãy A thiếu' || item['text'] == '18 trong 98 phòng')) continue;
      if (dynamicTiles && _replaceText(canvas,item,slots)) continue;
      _paintItem(canvas,item);
    }
    if (dynamicTiles) {
      final cells=(tiles!['overviewCells'] as List?)?.cast<int>() ?? const <int>[];
      for (var i=0; i<cells.length && i<(overview?.length ?? 0); i++) {
        final item=items[cells[i]];
        _paintItem(canvas,item,overrideColor:overview![i]['code']==selected ? const Color(0xffc4f135) : const Color(0xffc9cdd3));
      }
      for (var i=0; i<slots.length && i<rooms!.length; i++) {
        final slot=slots[slotIndices?[i] ?? i], room=rooms![i];
        final kind=room['code']==selected ? 'selected' : room['occupancy']=='EMPTY' && room['availability']=='READY' ? 'empty' : 'neutral';
        final template=slots.firstWhere((s)=>s['code']==tiles!['templates'][kind]);
        canvas.save();
        canvas.translate(_number(slot['x'])-_number(template['x']),_number(slot['y'])-_number(template['y']));
        for (final index in template['indices'] as List) {
          final item=items[index as int];
          if (item['text']==null) _paintItem(canvas,item);
        }
        canvas.restore();
        final label=template['codeLabel'];
        _label(canvas,room['code'] as String,_number(slot['x'])+_number(label['x']),_number(slot['y'])+_number(label['y']),
          _number(label['size']),_color(label['color']),FontWeight.w600);
        final status=tiles!['statusLabel'];
        _label(canvas,roomStatus(room),_number(slot['x'])+_number(slot['w'])/2,_number(slot['y'])+_number(status['y']),
          _number(status['size']),const Color(0xff343a40),FontWeight.w600,center:true);
      }
    }
    if (liveRow != null) {
      void drawLabel(String text, double x, Color color, FontWeight weight, {bool right = false}) {
        final painter = TextPainter(
          text: TextSpan(text:text, style:TextStyle(fontFamily:'BeVietnamPro',fontSize:18, color:color, fontWeight:weight)),
          textDirection: TextDirection.ltr, textAlign:right ? TextAlign.right : TextAlign.left,
        )..layout(maxWidth:180);
        final baseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        painter.paint(canvas, Offset(x,575.615 - baseline));
      }
      drawLabel('Dãy A thiếu',32,const Color(0xff4e545c),FontWeight.normal);
      drawLabel('Chưa có dữ liệu',181,const Color(0xff17191c),FontWeight.w600, right:true);
    }
  }
  void _label(Canvas canvas,String text,double x,double baseline,double size,Color color,FontWeight weight,{bool center=false}) {
    final painter=TextPainter(text:TextSpan(text:text,style:TextStyle(fontFamily:'BeVietnamPro',fontSize:size,color:color,fontWeight:weight)),
      textDirection:TextDirection.ltr)..layout();
    painter.paint(canvas,Offset(center ? x-painter.width/2 : x,baseline-painter.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  }

  bool _replaceText(Canvas canvas,dynamic item,List slots) {
    final text=item['text'] as String?;
    if (text==null) return false;
    final selectedRoom=rooms!.where((r)=>r['code']==selected).firstOrNull;
    final replacements=<String,String>{
      'Dãy A':'Dãy ${rowCode ?? ''}',
      'Nguyễn Văn An':'Chưa có hồ sơ thuê',
      'Còn thiếu 2.280.000 đ':selectedRoom==null ? 'Chưa chọn phòng' : roomDescription(selectedRoom),
      'Mở phòng A012':selectedRoom==null ? 'Chưa chọn phòng' : 'Mở phòng ${selectedRoom['code']}',
    };
    final badge=text=='A012' && _number(item['m'][5])>500;
    final value=badge ? (selected ?? '—') : replacements[text];
    if (value==null) return false;
    // Each outlined glyph carries the same source text. Paint once at the first glyph.
    final first=(scene['items'] as List).firstWhere((i)=>i['text']==text && (!badge || _number(i['m'][5])>500));
    if (identical(first,item)) {
      final m=item['m'] as List;
      _label(canvas,value,_number(m[4]),_number(m[5]),_number(m[0]).abs(),_color(item['color']),FontWeight.w600);
    }
    return true;
  }

  @override
  bool shouldRepaint(covariant FigmaPainter oldDelegate) => oldDelegate.scene != scene || oldDelegate.images != images || oldDelegate.rows != rows || oldDelegate.name != name || oldDelegate.rooms != rooms || oldDelegate.selected != selected || oldDelegate.rowCode != rowCode || oldDelegate.overview != overview || oldDelegate.slotIndices != slotIndices;
  void _paintItem(Canvas canvas,dynamic item,{Color? overrideColor}) {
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
        paint.color = overrideColor ?? _color(item['color']);
        canvas.drawPath(shape,paint);
      }
      if (opacity < 1) canvas.restore();
      canvas.restore();
  }
}

class FigmaRoomScreen extends StatelessWidget {
  final String name;
  final FigmaAssets? assets;
  final List<Map<String, dynamic>>? rows;
  final List<Map<String,dynamic>>? rooms, overview;
  final List<int>? slotIndices;
  final String? selected, rowCode;
  final ValueChanged<String>? onOpenRow, onSelect;
  final ValueChanged<int>? onOverview;
  final VoidCallback? onSearch, onPrevious, onNext, onDetail;
  final bool canPrevious, canNext;
  const FigmaRoomScreen({super.key, required this.name, this.assets, this.rows, this.rooms, this.overview, this.slotIndices, this.selected, this.rowCode, this.onOpenRow, this.onSelect,
    this.onSearch, this.onOverview, this.onPrevious, this.onNext, this.onDetail, this.canPrevious=false, this.canNext=false});

  String _rowLabel(String code) {
    final row = rows?.where((r) => r['code'] == code).firstOrNull;
    final counts = row?['occupancy_counts'] as Map?;
    return counts == null ? 'Dãy $code' : 'Dãy $code, ${inventoryRowOccupancy(row!)}, '
      '${counts['EMPTY']} phòng trống';
  }

  Widget buildScene(BuildContext context, FigmaAssets loaded) {
    final scene = loaded.scenes[name] as Map<String, dynamic>;
    return Center(child: FittedBox(fit: BoxFit.contain, child: SizedBox(
      width:_number(scene['width']), height:_number(scene['height']),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter:FigmaPainter(scene,loaded.images, rows:rows, name:name,
          tiles:loaded.tiles[name] as Map<String,dynamic>?, rooms:rooms, selected:selected, rowCode:rowCode, overview:overview, slotIndices:slotIndices))),
        if (name == 'A03' && onSearch != null)
          Positioned(left:202,top:684,width:175,height:58,child:Semantics(button:true,label:'Tìm phòng',
            child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:onSearch))),
        if (name == 'A04' && rooms != null) ...[
          Positioned(left:150,top:50,width:80,height:52,child:TextButton(
            style:TextButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xff17191c),
              shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),
            onPressed:onSearch,child:const Text('Lọc',style:TextStyle(fontFamily:'BeVietnamPro',fontSize:18,fontWeight:FontWeight.w600)))),
          Positioned(left:16,top:415,width:175,height:58,child:Semantics(button:true,label:'Phòng trước',
            child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:canPrevious ? onPrevious : null))),
          Positioned(left:202,top:415,width:175,height:58,child:Semantics(button:true,label:'Phòng sau',
            child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:canNext ? onNext : null))),
          Positioned(left:16,top:486,width:361,height:39,child:GestureDetector(
            behavior:HitTestBehavior.opaque,
            onTapUp:(event) {
              final p=event.localPosition;
              final index=(p.dx/361*50).floor().clamp(0,49)+(p.dy<19.5 ? 50 : 0);
              onOverview?.call(index);
            },
            onHorizontalDragEnd:(event) { if(event.primaryVelocity!=null) {
              if(event.primaryVelocity!<0 && canNext) onNext?.call();
              if(event.primaryVelocity!>0 && canPrevious) onPrevious?.call();
            }},
          )),
          Positioned(left:32,top:623,width:329,height:58,child:Semantics(button:true,label:'Xem phòng',
            child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:onDetail))),
          for (var i=0;i<rooms!.length && i<((loaded.tiles[name]['slots'] as List).length);i++)
            _RoomHit(slot:(loaded.tiles[name]['slots'] as List)[slotIndices?[i] ?? i],room:rooms![i],onTap:onSelect),
        ],
        if (name == 'A03' && (rows == null || rows!.any((row) => row['code'] == 'A')))
          Positioned(left:32,top:596,width:329,height:58,child:Semantics(
            button:true, label:'Mở dãy A', child:GestureDetector(
              behavior:HitTestBehavior.opaque,
              onTap:() {
                if(onOpenRow!=null) { onOpenRow!('A'); return; }
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => FigmaRoomScreen(name:'A04', rows:rows)));
              },
            ),
          )),
        for (final hit in scene['hits'] as List)
          if (name == 'A03' && ((onOpenRow != null && rows!.any((row) => row['code'] == hit['value'])) || (onOpenRow == null && hit['value'] == 'A' && (rows == null || rows!.any((row) => row['code'] == hit['value'])))))
            _HitTarget(hit:hit, label:_rowLabel(hit['value']), onTap:() {
              if (onOpenRow != null) { onOpenRow!(hit['value'] as String); return; }
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => FigmaRoomScreen(name:'A04', rows:rows)));
            })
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

class _RoomHit extends StatelessWidget {
  final dynamic slot;
  final Map<String,dynamic> room;
  final ValueChanged<String>? onTap;
  const _RoomHit({required this.slot,required this.room,this.onTap});
  @override
  Widget build(BuildContext context) => Positioned(
    left:_number(slot['x']),top:_number(slot['y']),width:_number(slot['w']),height:_number(slot['h']),
    child:Semantics(button:true,label:"${room['code']}, ${roomDescription(room)}",
      child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:()=>onTap?.call(room['code'] as String))),
  );
}
