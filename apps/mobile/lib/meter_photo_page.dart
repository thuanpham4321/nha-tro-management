import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class MeterPhotoPage extends StatefulWidget {
  const MeterPhotoPage({super.key});
  @override
  State<MeterPhotoPage> createState() => _MeterPhotoPageState();
}

class _MeterPhotoPageState extends State<MeterPhotoPage> {
  final room = TextEditingController(text: 'A012');
  final period = TextEditingController();
  final reading = TextEditingController();
  String kind = 'ELECTRIC';
  XFile? photo;
  String message = '';
  bool busy = false;
  DateTime? capturedAt;

  @override
  void dispose() {
    room.dispose();
    period.dispose();
    reading.dispose();
    super.dispose();
  }

  Future<void> pick(ImageSource source) async {
    try {
      final selected = await ImagePicker().pickImage(source: source);
      if (!mounted || selected == null) {
        return;
      }
      setState(() {
        photo = selected;
        capturedAt = DateTime.now().toUtc();
        message = '';
      });
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Không mở được ảnh. Vui lòng thử lại.');
      }
    }
  }

  Future<void> upload() async {
    final selected = photo;
    if (selected == null || room.text.isEmpty || period.text.isEmpty || reading.text.isEmpty) {
      setState(() => message = 'Nhập mã phòng, kỳ và chỉ số trước khi gửi.');
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final bytes = await selected.readAsBytes();
      final name = selected.name.toLowerCase();
      final type = selected.mimeType ?? (name.endsWith('.png') ? 'image/png' : 'image/jpeg');
      const base = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000/api/v1');
      final response = await http.post(Uri.parse('$base/demo/meter-photos'),
        headers: {'content-type':'application/json'},
        body: jsonEncode({'room_code':room.text.trim().toUpperCase(), 'period':period.text,
          'kind':kind, 'reading':reading.text, 'captured_at':capturedAt!.toIso8601String(),
          'content_type':type, 'image_base64':base64Encode(bytes)})).timeout(const Duration(seconds: 30));
      if (response.statusCode != 201) {
        throw Exception('Upload failed');
      }
      if (mounted) {
        setState(() {
          message = 'Đã lưu ảnh.';
          photo = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Chưa gửi được ảnh. Kiểm tra thông tin và thử lại.');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ảnh công tơ')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: room, decoration: const InputDecoration(labelText:'Mã phòng')),
      TextField(controller: period, decoration: const InputDecoration(labelText:'Kỳ YYYY-MM')),
      TextField(controller: reading, keyboardType: const TextInputType.numberWithOptions(decimal:true),
        decoration: const InputDecoration(labelText:'Chỉ số')),
      DropdownButton<String>(value:kind, items:const [
        DropdownMenuItem(value:'ELECTRIC', child:Text('Điện')),
        DropdownMenuItem(value:'WATER', child:Text('Nước')),
      ], onChanged: (value) {
        if (value != null) {
          setState(() => kind = value);
        }
      }),
      ElevatedButton(onPressed:busy ? null : () => pick(ImageSource.camera), child:const Text('Chụp ảnh')),
      ElevatedButton(onPressed:busy ? null : () => pick(ImageSource.gallery), child:const Text('Chọn ảnh')),
      if (photo != null) Text('Đã chọn ảnh ' + photo!.name),
      ElevatedButton(onPressed:busy ? null : upload, child:const Text('Gửi ảnh')),
      if (message.isNotEmpty) Text(message),
    ]),
  );
}
