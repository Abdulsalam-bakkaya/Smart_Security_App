import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

class Troubles extends StatefulWidget {
  @override
  _TroublesState createState() => _TroublesState();
}

class _TroublesState extends State<Troubles> {
  final String ip = "192.168.1.4";
  Timer? _timer;

  // قائمة فارغة لاستقبال النصوص من الجهاز
  List<String> activeTroubles = [];

  @override
  void initState() {
    super.initState();
    checkTroubles();
    _timer = Timer.periodic(Duration(seconds: 5), (timer) => checkTroubles());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> checkTroubles() async {
    try {
      final response = await http
          .get(Uri.parse("http://$ip/TROUBLES"))
          .timeout(Duration(seconds: 2));

      if (response.statusCode == 200) {
        String data = response.body.trim();

        if (!mounted) return;

        setState(() {
          if (data.isEmpty || data == "NONE") {
            activeTroubles = []; // لا توجد مشاكل
          } else {
            // نفترض أن الـ ESP يرسل المشاكل مفصولة بفاصلة
            // مثال: "Low Battery,Sensor Error,No AC"
            activeTroubles = data.split(',');
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching troubles: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (activeTroubles.isEmpty) {
      return Center(child: Text("No troubles detected", style: TextStyle(color: Colors.green)));
    }

    return ListView.builder(
      itemCount: activeTroubles.length,
      itemBuilder: (context, index) {
        final troubleText = activeTroubles[index];
        return ListTile(
          leading: Icon(
            Icons.warning,
            color: Colors.red,
          ),
          title: Text(troubleText),
        );
      },
    );
  }
}