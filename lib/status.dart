import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';


class Status extends StatefulWidget {
  @override
  _StatusState createState() => _StatusState();
}

class _StatusState extends State<Status> {
  bool isOnline = false;
  bool isArmed = false;

  final String ip = "192.168.1.4";

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    checkConnection();

    _timer = Timer.periodic(Duration(seconds: 5), (timer) {
      checkConnection();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> checkConnection() async {
    try {
      final response = await http
          .get(Uri.parse("http://$ip/"))
          .timeout(Duration(seconds: 2));

      if (!mounted) return;

      setState(() {
        isOnline = response.statusCode == 200;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isOnline = false;
      });
    }
  }

  Future<void> armSystem() async {
    try {
      await http.get(Uri.parse("http://$ip/ON"));

      if (!mounted) return;

      setState(() {
        isArmed = true;
      });
    } catch (e) {}
  }

  Future<void> disarmSystem() async {
    try {
      await http.get(Uri.parse("http://$ip/OFF"));

      if (!mounted) return;

      setState(() {
        isArmed = false;
      });
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          _buildSystemStatus(),
          SizedBox(height: 20),
          _buildConnectionCard(),
          SizedBox(height: 20),
          _buildLastEventCard(),
          SizedBox(height: 20),
          _buildArmDisarmButtons(),
        ],
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.shield,
              size: 40,
              color: isArmed ? Colors.green : Colors.red,
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("System Status",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  isArmed ? "Armed" : "Disarmed",
                  style: TextStyle(
                    fontSize: 18,
                    color: isArmed ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.wifi,
              size: 40,
              color: isOnline ? Colors.blue : Colors.grey,
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Connection",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  isOnline ? "Online" : "Offline",
                  style: TextStyle(
                    fontSize: 18,
                    color: isOnline ? Colors.blue : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastEventCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.notifications, size: 40, color: Colors.orange),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Last Event",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  isArmed ? "System is armed" : "System is disarmed",
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArmDisarmButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: armSystem,
          child: Text("ARM", style: TextStyle(fontSize: 18)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: disarmSystem,
          child: Text("DISARM", style: TextStyle(fontSize: 18)),
        ),
      ],
    );
  }
}
