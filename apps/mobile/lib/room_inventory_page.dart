import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'figma_scene.dart';

class RoomFilters {
  final String row, query, occupancy, availability;
  const RoomFilters({required this.row,this.query='',this.occupancy='',this.availability=''});
}

Future<RoomFilters?> showRoomFilters(BuildContext context,List<Map<String,dynamic>> rows,RoomFilters current) =>
  showDialog<RoomFilters>(context:context,builder:(_)=>_FilterDialog(rows:rows,current:current));

class _FilterDialog extends StatefulWidget {
  final List<Map<String,dynamic>> rows;
  final RoomFilters current;
  const _FilterDialog({required this.rows,required this.current});
  @override
  State<_FilterDialog> createState()=>_FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  late String row=widget.current.row, occupancy=widget.current.occupancy, availability=widget.current.availability;
  late final TextEditingController query=TextEditingController(text:widget.current.query);
  @override
  void dispose() { query.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context)=>AlertDialog(
    title:const Text('Tìm và lọc phòng'),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      DropdownButtonFormField<String>(value:row,decoration:const InputDecoration(labelText:'Dãy phòng'),
        items:[for(final r in widget.rows) DropdownMenuItem(value:r['code'] as String,child:Text(r['name'] as String))],
        onChanged:(v)=>setState(()=>row=v!)),
      TextField(controller:query,decoration:const InputDecoration(labelText:'Mã phòng')),
      DropdownButtonFormField<String>(value:occupancy,decoration:const InputDecoration(labelText:'Trạng thái thuê'),
        items:const [DropdownMenuItem(value:'',child:Text('Tất cả')),DropdownMenuItem(value:'EMPTY',child:Text('Trống')),
          DropdownMenuItem(value:'RESERVED',child:Text('Đã giữ')),DropdownMenuItem(value:'OCCUPIED',child:Text('Có người'))],
        onChanged:(v)=>setState(()=>occupancy=v!)),
      DropdownButtonFormField<String>(value:availability,decoration:const InputDecoration(labelText:'Khả dụng'),
        items:const [DropdownMenuItem(value:'',child:Text('Tất cả')),DropdownMenuItem(value:'READY',child:Text('Sẵn sàng')),
          DropdownMenuItem(value:'REPAIR',child:Text('Đang sửa')),DropdownMenuItem(value:'INACTIVE',child:Text('Ngừng dùng'))],
        onChanged:(v)=>setState(()=>availability=v!)),
    ])),
    actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Hủy')),
      TextButton(onPressed:()=>Navigator.pop(context,RoomFilters(row:row,query:query.text.trim(),occupancy:occupancy,availability:availability)),child:const Text('Lọc phòng'))],
  );
}

class RoomInventoryPage extends StatefulWidget {
  final http.Client client;
  final List<Map<String,dynamic>> rows;
  final RoomFilters initial;
  final FigmaAssets? assets;
  const RoomInventoryPage({super.key,required this.client,required this.rows,required this.initial,this.assets});
  @override
  State<RoomInventoryPage> createState()=>_RoomInventoryPageState();
}

class _RoomInventoryPageState extends State<RoomInventoryPage> {
  late RoomFilters filters=widget.initial;
  int page=1;
  static const pageSize=8;
  String? selected;
  late Future<Map<String,dynamic>> data=load();
  Future<Map<String,dynamic>> load() async {
    const base=String.fromEnvironment('API_URL',defaultValue:'http://10.0.2.2:8000/api/v1');
    final params=<String,String>{'row':filters.row,'page':'1','page_size':'100',
      if(filters.query.isNotEmpty) 'q':filters.query,
      if(filters.occupancy.isNotEmpty) 'occupancy':filters.occupancy,
      if(filters.availability.isNotEmpty) 'availability':filters.availability};
    Future<Map<String,dynamic>> fetch() async {
      final response=await widget.client.get(Uri.parse('$base/rooms').replace(queryParameters:params)).timeout(const Duration(seconds:10));
      if(response.statusCode!=200) throw Exception('API unavailable');
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String,dynamic>;
    }
    final result=await fetch();
    final all=(result['items'] as List).cast<Map<String,dynamic>>().toList();
    final total=result['total'] as int;
    for(var p=2;all.length<total;p++) {
      params['page']='$p';
      final batch=((await fetch())['items'] as List).cast<Map<String,dynamic>>();
      if(batch.isEmpty) break;
      all.addAll(batch);
    }
    return {'items':all,'total':total};
  }
  void reload({RoomFilters? next,int? nextPage}) {
    setState(() { if(next!=null) filters=next; page=nextPage ?? 1; selected=null; data=load(); });
  }
  Future<void> search() async {
    final next=await showRoomFilters(context,widget.rows,filters);
    if(mounted && next!=null) { reload(next:next); }
  }
  void detail(Map<String,dynamic> room) {
    showDialog<void>(context:context,builder:(_)=>AlertDialog(
      title:Text('Phòng ${room['code']}'),
      content:Text(roomDescription(room)),
      actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Đóng'))],
    ));
  }
  @override
  Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:data,builder:(context,snapshot){
    if(snapshot.connectionState!=ConnectionState.done) return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(snapshot.hasError) { return Scaffold(appBar:AppBar(),body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Chưa kết nối được dữ liệu phòng'),
      TextButton(onPressed:()=>reload(nextPage:page),child:const Text('Thử lại')),
    ]))); }
    final result=snapshot.data!, all=(result['items'] as List).cast<Map<String,dynamic>>();
    final schematic=all.length==100 && filters.query.isEmpty && filters.occupancy.isEmpty && filters.availability.isEmpty;
    final start=(page-1)*4;
    final bottom=schematic ? all.skip(start).take(4).toList() : <Map<String,dynamic>>[];
    final top=schematic ? all.skip(50+start).take(4).toList() : <Map<String,dynamic>>[];
    final rooms=schematic ? [...bottom,...top] : all.skip((page-1)*pageSize).take(pageSize).toList();
    final slots=schematic ? [...List.generate(bottom.length,(i)=>i),...List.generate(top.length,(i)=>i+4)] : null;
    if(rooms.isEmpty) { return Scaffold(appBar:AppBar(),body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Không tìm thấy phòng phù hợp'),
      TextButton(onPressed:search,child:const Text('Tìm và lọc phòng')),
      TextButton(onPressed:()=>reload(next:RoomFilters(row:filters.row)),child:const Text('Xóa bộ lọc')),
    ]))); }
    final current=rooms.where((r)=>r['code']==selected).firstOrNull ?? rooms.first;
    return FigmaRoomScreen(name:'A04',assets:widget.assets,rooms:rooms,overview:all,slotIndices:slots,rowCode:filters.row,selected:current['code'] as String,
      onSelect:(code)=>setState(()=>selected=code),onSearch:search,
      onOverview:(index) { if(index<all.length) { setState(() {page=(schematic ? (index%50)~/4 : index~/pageSize)+1; selected=all[index]['code'] as String;}); } },
      canPrevious:page>1,canNext:page*pageSize<(result['total'] as int),
      onPrevious:()=>setState((){page--; selected=null;}),onNext:()=>setState((){page++; selected=null;}),onDetail:()=>detail(current));
  });
}
