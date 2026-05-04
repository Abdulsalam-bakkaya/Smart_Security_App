import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

class Zones extends StatefulWidget {
  @override
  _ZonesState createState() => _ZonesState();
}

class _ZonesState extends State<Zones> with AutomaticKeepAliveClientMixin {
  final String ip = "192.168.1.4";
  Timer? _timer;

  // القائمة تحتوي على الحالة الابتدائية
  List<Map<String, dynamic>> sensors = [
    {"name": "Main Door", "status": false},
    {"name": "Motion Sensor", "status": false},
    {"name": "Fire Sensor", "status": false},
  ];

  // الحفاظ على حالة التابة عند التنقل
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    fetchSensorStatus();
    // محاولة جلب البيانات كل 3 ثوانٍ
    _timer = Timer.periodic(Duration(seconds: 5), (timer) => fetchSensorStatus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchSensorStatus() async {
    try {
      final response = await http
          .get(Uri.parse("http://$ip/ZONES"))
          .timeout(Duration(seconds: 2));

      if (response.statusCode == 200) {
        String data = response.body.trim();

        List<String> states = data.split(',');

        if (!mounted) return;

        setState(() {
          // التحديث يتم فقط في حالة نجاح الاتصال ووصول البيانات
          if (states.length >= 3) {

            sensors[0]["status"] = states[0].contains(":1");
            sensors[1]["status"] = states[1].contains(":1");
            sensors[2]["status"] = states[2].contains(":1");
          }
        });
        debugPrint("Data updated: $data");
      }
    } catch (e) {
      // في حالة فشل الاتصال (غلق الـ WiFi)، لا نغير قيمة sensors[index]["status"]
      // وبذلك تظل الشاشة تعرض آخر حالة تم تسجيلها بنجاح قبل الانقطاع.
      debugPrint("Connection lost. Displaying last cached status.");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // ضروري لعمل AutomaticKeepAliveClientMixin

    return ListView.builder(
      itemCount: sensors.length,
      itemBuilder: (context, index) {
        final sensor = sensors[index];
        return ListTile(
          title: Text(sensor["name"]),
          subtitle: Text(sensor["status"] ? "Secure" : "Open/Alert"),
          trailing: Icon(
            Icons.circle,
            // اللون يتغير بناءً على الحالة المخزنة
            color: sensor["status"] ? Colors.green : Colors.red,
          ),
        );
      },
    );
  }
}