import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

class Siren extends StatefulWidget {
  @override
  _SirenState createState() => _SirenState();
}

class _SirenState extends State<Siren> {
  final String ip = "192.168.1.4";
  Timer? _timer;


  final List<Map<String, dynamic>> sensors = [
    {"name": "Siren", "status": false},
  ];

  @override
  void initState() {
    super.initState();
    fetchSirenStatus();
    // جلب الحالة كل 3 ثوانٍ
    _timer = Timer.periodic(Duration(seconds: 3), (timer) => fetchSirenStatus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchSirenStatus() async {
    try {
      final response = await http
          .get(Uri.parse("http://$ip/SIREN_STAT"))
          .timeout(Duration(seconds: 2));

      if (response.statusCode == 200) {
        // الـ ESP يرسل "1" للتشغيل أو "0" للإيقاف
        String data = response.body.trim();

        if (!mounted) return;

        setState(() {
          sensors[0]["status"] = (data == "1");
        });
      }
    } catch (e) {
      debugPrint("Error fetching siren: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: sensors.length,
      itemBuilder: (context, index) {
        final sensor = sensors[index];
        return ListTile(
          title: Text(sensor["name"]),
          trailing: Icon(
            Icons.circle,
            color: sensor["status"] ? Colors.green : Colors.red,
          ),
        );
      },
    );
  }
}