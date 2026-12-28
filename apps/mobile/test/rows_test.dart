import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rental_mobile/main.dart';

void main() {
  testWidgets('Loads rows from inventory API', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/rows'));
      return http.Response('[{"code":"A","name":"Dãy A","room_count":100}]', 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [inventoryClientProvider.overrideWithValue(client)],
      child: const RentalApp(),
    ));
    await tester.tap(find.text('Tìm phòng trọ'));
    await tester.pumpAndSettle();
    expect(find.text('Dãy A'), findsOneWidget);
    expect(find.text('100 phòng'), findsOneWidget);
    client.close();
  });

  testWidgets('Retries after an API error', (tester) async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return requests == 1
          ? http.Response('', 503)
          : http.Response('[{"code":"B","name":"Dãy B","room_count":100}]', 200,
              headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [inventoryClientProvider.overrideWithValue(client)],
      child: const RentalApp(),
    ));
    await tester.tap(find.text('Tìm phòng trọ'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa kết nối được hệ thống'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Dãy B'), findsOneWidget);
    client.close();
  });
}
