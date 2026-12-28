import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/main.dart';

void main() {
  testWidgets('Shows rental home', (tester) async {
    await tester.pumpWidget(const RentalApp());
    expect(find.text('Nhà trọ gia đình'), findsOneWidget);
  });
}
