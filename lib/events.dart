import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'services/db_helper.dart';

class Events extends StatefulWidget {
  @override
  _EventsState createState() => _EventsState();
}

class _EventsState extends State<Events> {
  List<Map<String, dynamic>> events = [];
  final String ip = "192.168.1.4";
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    loadEventsFromDB();
    // مراقبة الـ ESP كل 5 ثوانٍ لجلب أي أحداث جديدة وقعت
    _timer = Timer.periodic(Duration(seconds: 5), (timer) => checkForNewEvents());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // فحص الـ ESP إذا كان لديه حدث جديد لم يتم تسجيله
  Future<void> checkForNewEvents() async {
    try {
      final response = await http.get(Uri.parse("http://$ip/NEW_EVENT")).timeout(Duration(seconds: 2));

      if (response.statusCode == 200) {
        String data = response.body.trim();

        // الـ ESP يرسل NONE إذا لم يقع حدث جديد
        if (data != "NONE" && data.isNotEmpty) {
          // الـ ESP يرسل: "اسم الحدث,اللون,الوقت"
          // مثال: "Motion Detected,red,10:30 PM"
          List<String> parts = data.split(',');
          if (parts.length >= 3) {
            await DBHelper.insertEvent(parts[0], parts[1], parts[2]);
            loadEventsFromDB(); // تحديث الواجهة بعد الحفظ
          }
        }
      }
    } catch (e) {
      debugPrint("Connection error in Events: $e");
    }
  }

  Future<void> loadEventsFromDB() async {
    final db = await DBHelper.database;
    final data = await db.query("events", orderBy: "id DESC");

    if (!mounted) return;
    setState(() {
      events = data;
    });
  }

  Color parseColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case "red": return Colors.red;
      case "orange": return Colors.orange;
      case "green": return Colors.green;
      case "blue": return Colors.blue;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("System Events"),
        actions: [
          // زر لمسح السجل إذا أردت
          IconButton(icon: Icon(Icons.delete_sweep), onPressed: () async {
            final db = await DBHelper.database;
            await db.delete("events");
            loadEventsFromDB();
          })
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadEventsFromDB,
        child: events.isEmpty
            ? Center(child: Text("No events recorded yet."))
            : ListView.builder(
          itemCount: events.length,
          itemBuilder: (context, index) {
            final e = events[index];
            return ListTile(
              leading: Icon(Icons.event_note, color: parseColor(e["color"] ?? "green")),
              title: Text("${e["event"]}"),
              subtitle: Text("Time: ${e["time"]}"),
            );
          },
        ),
      ),
    );
  }
}