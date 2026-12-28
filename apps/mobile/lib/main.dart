import 'dart:convert';
import 'meter_photo_page.dart';
import 'figma_scene.dart';
import 'room_inventory_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final inventoryClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

void main() => runApp(const ProviderScope(child: RentalApp()));

class RentalApp extends StatelessWidget {
  const RentalApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Nhà trọ gia đình',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xffe8e9ed),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffc8ed52))),
    home: const HomePage(),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    const weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];
    final dateLabel = '${weekdays[today.weekday - 1]}, ${today.day}/${today.month}/${today.year}';
    final actions = <(IconData, String)>[
      (Icons.storefront_outlined, 'Ghi nợ tiền quán'),
      (Icons.account_balance_wallet_outlined, 'Thu tiền trọ'),
      (Icons.bolt_outlined, 'Ghi điện nước'),
      (Icons.search, 'Tìm phòng trọ'),
      (Icons.person_add_alt, 'Nhận khách mới'),
      (Icons.format_list_bulleted, 'Xem sổ ghi chép'),
    ];
    return Scaffold(
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Nhà trọ gia đình', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(dateLabel, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          Expanded(child: ListView(children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xff191b20), borderRadius: BorderRadius.circular(16)),
              child: const Text('Chưa có dữ liệu thu tiền', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisExtent: 96 * MediaQuery.textScalerOf(context).scale(16) / 16, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: actions.length,
              itemBuilder: (context, index) {
                final action = actions[index];
                final available = index == 3;
                return Material(
                  color: available ? const Color(0xffc8ed52) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: available ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RowsPage())) : index == 2 ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MeterPhotoPage())) : null,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(action.$1),
                      const SizedBox(height: 6),
                      Text(action.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text('Ghi chép gần đây', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Chưa có ghi chép', style: TextStyle(fontSize: 18))),
            const Text('Các chức năng khác đang được phát triển.', style: TextStyle(fontSize: 15)),
          ])),
        ]),
      )),
      bottomNavigationBar: SafeArea(child: Row(children: [
        const Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.home_outlined), Text('Trang chủ'),
        ])),
        Expanded(child: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RowsPage())),
          child: const Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.meeting_room_outlined), Text('Phòng trọ'),
          ]),
        )),
        const Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.history, color: Colors.grey), Text('Lịch sử'),
        ])),
        const Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.person_outline, color: Colors.grey), Text('Tài khoản'),
        ])),
      ])),
    );
  }
}

class RowsPage extends ConsumerStatefulWidget {
  const RowsPage({super.key});
  @override
  ConsumerState<RowsPage> createState() => _RowsPageState();
}

class _RowsPageState extends ConsumerState<RowsPage> {
  late Future<List<dynamic>> rows = loadRows();
  Future<List<dynamic>> loadRows() async {
    const base = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000/api/v1');
    final response = await ref.read(inventoryClientProvider).get(Uri.parse('$base/rows')).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('API unavailable');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Phòng trọ')),
    body: FutureBuilder<List<dynamic>>(
      future: rows,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Chưa kết nối được hệ thống'),
          TextButton(onPressed: () {
            final nextRows = loadRows();
            setState(() {
              rows = nextRows;
            });
          }, child: const Text('Thử lại')),
        ]));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Text('Chưa có dãy phòng'));
        }
        final rowList=items.cast<Map<String,dynamic>>();
        void open(RoomFilters filters) {
          Navigator.of(context).push(MaterialPageRoute(builder:(_)=>RoomInventoryPage(
            client:ref.read(inventoryClientProvider),rows:rowList,initial:filters)));
        }
        return FigmaRoomScreen(name:'A03',rows:rowList,
          onOpenRow:(code)=>open(RoomFilters(row:code)),
          onSearch:() async {
            final filters=await showRoomFilters(context,rowList,RoomFilters(row:rowList.first['code'] as String));
            if(context.mounted && filters!=null) open(filters);
          });
      },
    ),
  );
}
