import 'package:flutter/material.dart';
import 'qr_page.dart';

class StudentHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("منطقة الطالب")),
      body: Center(
        child: ElevatedButton(
          child: Text("عرض QR الخاص بي"),
          onPressed: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => QRPage()));
          },
        ),
      ),
    );
  }
}
