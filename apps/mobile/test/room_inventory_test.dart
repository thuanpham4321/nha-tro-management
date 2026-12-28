import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rental_mobile/room_inventory_page.dart';
import 'package:rental_mobile/figma_scene.dart';

void main() {
  test('Room status distinguishes occupancy and availability', () {
    expect(roomStatus({'occupancy':'OCCUPIED','availability':'REPAIR'}),'Đang sửa');
    expect(roomStatus({'occupancy':'RESERVED','availability':'READY'}),'Đã giữ');
    expect(roomStatus({'occupancy':'EMPTY','availability':'READY'}),'Trống');
    expect(roomStatus({'occupancy':'EMPTY','availability':'INACTIVE'}),'Ngừng dùng');
    expect(roomDescription({'occupancy':'OCCUPIED','availability':'REPAIR'}),'Có người · Đang sửa');
  });

  testWidgets('Query forwards row, code and both filters; empty state can reset', (tester) async {
    final requests=<Uri>[];
    final client=MockClient((request) async {
      requests.add(request.url);
      return http.Response('{"items":[],"total":0}',200);
    });
    await tester.pumpWidget(MaterialApp(home:RoomInventoryPage(client:client,
      rows:[{'code':'B','name':'Dãy B'}],
      initial:const RoomFilters(row:'B',query:'B002',occupancy:'EMPTY',availability:'READY'))));
    await tester.pump();
    await tester.pump();
    expect(requests.first.queryParameters,containsPair('row','B'));
    expect(requests.first.queryParameters,containsPair('q','B002'));
    expect(requests.first.queryParameters,containsPair('occupancy','EMPTY'));
    expect(requests.first.queryParameters,containsPair('availability','READY'));
    expect(find.text('Không tìm thấy phòng phù hợp'),findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pump();
    await tester.pump();
    expect(requests.last.queryParameters.containsKey('q'),isFalse);
    expect(requests.last.queryParameters.containsKey('occupancy'),isFalse);
    client.close();
  });

  testWidgets('Filter dialog returns the selected row and query', (tester) async {
    RoomFilters? result;
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(body:TextButton(
      onPressed:() async {
        result=await showRoomFilters(context,[{'code':'A','name':'Dãy A'},{'code':'B','name':'Dãy B'}],const RoomFilters(row:'A'));
      },child:const Text('Mở bộ lọc'))))));
    await tester.tap(find.text('Mở bộ lọc'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'A012');
    await tester.tap(find.text('Lọc phòng'));
    await tester.pumpAndSettle();
    expect(result?.row,'A');
    expect(result?.query,'A012');
  });
  testWidgets('Room selection, paging and detail use the API response', (tester) async {
    final semantics=tester.ensureSemantics();
    try {
      final assets=await tester.runAsync(FigmaAssets.load);
      expect(assets,isNotNull);
      final rooms=List.generate(10,(i)=><String,dynamic>{
        'id':i+1,'code':'A${(i+1).toString().padLeft(3,'0')}','row':'A',
        'occupancy':i==8?'RESERVED':'OCCUPIED','availability':'READY',
      });
      final client=MockClient((request) async => http.Response(jsonEncode({'items':rooms,'total':rooms.length}),200));
      await tester.pumpWidget(MaterialApp(home:RoomInventoryPage(client:client,
        rows:[{'code':'A','name':'Dãy A'}],assets:assets,initial:const RoomFilters(row:'A'))));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('A001,')),findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Phòng sau'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(RegExp('A009,')));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Xem phòng'));
      await tester.pumpAndSettle();
      expect(find.text('Phòng A009'),findsOneWidget);
      expect(find.text('Đã giữ · Sẵn sàng'),findsOneWidget);
      client.close();
    } finally {
      semantics.dispose();
    }
  });

}
