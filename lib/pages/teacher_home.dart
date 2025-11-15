import 'package:flutter/material.dart';
import 'scan_qr_page.dart';

class TeacherHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("منطقة الأستاذ")),
      body: Center(
        child: ElevatedButton(
          child: Text("مسح QR للطالب"),
          onPressed: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => ScanQRPage()));
          },
        ),
      ),
    );
  }
}
