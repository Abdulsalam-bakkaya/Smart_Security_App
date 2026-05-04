import 'package:flutter/material.dart';
import 'package:security_system/events.dart';
import 'package:security_system/siren.dart';
import 'package:security_system/status.dart';
import 'package:security_system/troubles.dart';
import 'package:security_system/zones.dart';
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          leading: Icon(Icons.menu),
          title: Text('نظام امان الذكي IoT'),
          actions: [
            IconButton(
              onPressed: () {
                print('aaa');
              },
              icon: Icon(Icons.help_outline),
            )
          ],
          backgroundColor: Color.fromRGBO(233, 222, 111, .2),
          centerTitle: true,
          bottom: TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: 10),
            tabs: [
              Tab(text: "Status"),
              Tab(text: "Zones"),
              Tab(text: "Siren"),
              Tab(text: "Troubles"),
              Tab(text: "Event"),

            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(child: Status()),
            Center(child: Zones()),
            Center(child: Siren()),
            Center(child: Troubles()),
            Center(child: Events()),

          ],
        ),
      ),
    );
  }
}
