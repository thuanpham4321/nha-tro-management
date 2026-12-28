import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() => runApp(const ProviderScope(child: RentalApp()));

class RentalApp extends StatelessWidget {
  const RentalApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Nhà trọ gia đình',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffc8ed52))),
    home: const HomePage(),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nhà trọ gia đình')),
    body: const Padding(padding: EdgeInsets.all(24), child: Text('Nền tảng ứng dụng', style: TextStyle(fontSize: 20))),
  );
}
